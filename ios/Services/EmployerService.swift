//
//  EmployerService.swift
//  Stajyeri
//
//  İşveren Paneli — şirket profili, ilan yönetimi ve başvuru listesi.
//

import Foundation

final class EmployerService {

    private let client = SupabaseClient.shared

    // MARK: - select'ler (API_CONTRACT.md §3.5)

    private static let companySelect = "id,profile_id,company_name,tax_number,industrial_zone," +
        "city,district,has_master_trainer,website,company_logo_url,created_at"

    private static let jobSelect = "id,company_id,title,description,field_name,program_type," +
        "city,district,has_shuttle,has_lunch,quota,wage_info,is_active,created_at"

    private static let applicationSelect = "id,status,phone,message,created_at,responded_at," +
        "student_id,job_posts!inner(id,title,field_name,program_type,city,district)," +
        "student_profiles!inner(field_name,education_level,profiles(full_name,phone))"

    // MARK: - Profil (rol)

    func fetchProfile(userId: String) async throws -> EmployerProfile? {
        let query = [
            URLQueryItem(name: "id", value: "eq.\(userId)"),
            URLQueryItem(name: "select", value: "id,user_type,full_name,phone"),
            URLQueryItem(name: "limit", value: "1")
        ]
        return try await client.fetch([EmployerProfile].self, .table("profiles", query: query)).first
    }

    // MARK: - Şirket

    func fetchCompany(profileId: String) async throws -> EmployerCompany? {
        let query = [
            URLQueryItem(name: "profile_id", value: "eq.\(profileId)"),
            URLQueryItem(name: "select", value: Self.companySelect),
            URLQueryItem(name: "order", value: "created_at.desc"),
            URLQueryItem(name: "limit", value: "1")
        ]
        return try await client.fetch([EmployerCompany].self, .table("company_details", query: query)).first
    }

    func createCompany(_ request: EmployerCompanyCreateRequest) async throws -> EmployerCompany {
        let created = try await client.fetch(
            [EmployerCompany].self,
            .table("company_details", method: .post, body: request, preferRepresentation: true)
        )
        guard let company = created.first else {
            throw AppError.unknown(ErrorTexts.general)
        }
        return company
    }

    func updateCompany(id: String, request: EmployerCompanyUpdateRequest) async throws -> EmployerCompany {
        let query = [URLQueryItem(name: "id", value: "eq.\(id)")]
        let updated = try await client.fetch(
            [EmployerCompany].self,
            .table("company_details", method: .patch, query: query, body: request, preferRepresentation: true)
        )
        guard let company = updated.first else {
            throw AppError.unknown(ErrorTexts.general)
        }
        return company
    }

    // MARK: - İlanlar

    func fetchJobs(companyId: String) async throws -> [EmployerJob] {
        let query = [
            URLQueryItem(name: "company_id", value: "eq.\(companyId)"),
            URLQueryItem(name: "select", value: Self.jobSelect),
            URLQueryItem(name: "order", value: "created_at.desc")
        ]
        return try await client.fetch([EmployerJob].self, .table("job_posts", query: query))
    }

    func createJob(_ request: EmployerJobCreateRequest) async throws -> EmployerJob {
        let created = try await client.fetch(
            [EmployerJob].self,
            .table("job_posts", method: .post, body: request, preferRepresentation: true)
        )
        guard let job = created.first else {
            throw AppError.unknown(ErrorTexts.general)
        }
        return job
    }

    func updateJob(id: String, request: EmployerJobUpdateRequest) async throws -> EmployerJob {
        let query = [URLQueryItem(name: "id", value: "eq.\(id)")]
        let updated = try await client.fetch(
            [EmployerJob].self,
            .table("job_posts", method: .patch, query: query, body: request, preferRepresentation: true)
        )
        guard let job = updated.first else {
            throw AppError.unknown(ErrorTexts.general)
        }
        return job
    }

    func deleteJob(id: String) async throws {
        let query = [URLQueryItem(name: "id", value: "eq.\(id)")]
        _ = try await client.perform(
            .table("job_posts", method: .delete, query: query, preferRepresentation: true)
        )
    }

    // MARK: - Başvurular

    /// Gömülü filtre: `job_posts.company_id` → yalnızca kendi ilanlarına başvurular.
    func fetchApplications(companyId: String) async throws -> [EmployerApplication] {
        let query = [
            URLQueryItem(name: "job_posts.company_id", value: "eq.\(companyId)"),
            URLQueryItem(name: "select", value: Self.applicationSelect),
            URLQueryItem(name: "order", value: "created_at.desc")
        ]
        return try await client.fetch([EmployerApplication].self, .table("applications", query: query))
    }

    /**
     * Başvuru durumunu günceller ve **doğrular**.
     *
     * Canlı DB'de `applications` UPDATE politikası bulunmadığı için PATCH
     * hata vermez; 0 satır döner. Bu yüzden işlem sonrası satır yeniden
     * okunur ve durum değişmemişse hata üretilir — kullanıcıya "güncellendi"
     * yalanı gösterilmez.
     */
    func updateApplicationStatus(id: String, status: String) async throws {
        struct StatusRequest: Encodable {
            let status: String
        }
        let query = [URLQueryItem(name: "id", value: "eq.\(id)")]
        _ = try await client.perform(
            .table("applications", method: .patch, query: query,
                   body: StatusRequest(status: status), preferRepresentation: true)
        )

        let verifyQuery = [
            URLQueryItem(name: "id", value: "eq.\(id)"),
            URLQueryItem(name: "select", value: "id,status"),
            URLQueryItem(name: "limit", value: "1")
        ]
        let current = try await client.fetch(
            [EmployerApplication].self,
            .table("applications", query: verifyQuery)
        ).first

        guard current?.status == status else {
            throw AppError.unknown(ErrorTexts.employerStatusForbidden)
        }
    }
}

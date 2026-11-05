//
//  FavoriteService.swift
//  Stajyeri
//
//  Favoriler + iş uyarısı (job_alerts). API_CONTRACT.md §4.3, §4.6.
//  ⚠️ RLS notu (§8): favorites ve job_alerts SELECT politikaları açık olabilir.
//     Bu servis HER zaman `student_id=eq.<kendi id>` filtresi kullanır;
//     başka öğrencilerin verisi asla okunmaz/süzülmez.
//

import Foundation

final class FavoriteService {

    private let client = SupabaseClient.shared

    // MARK: - Favoriler

    /// GET /rest/v1/favorites?student_id=eq.<kendi id>&select=job_id
    func fetchFavoriteJobIds(studentId: String) async throws -> [String] {
        let query = [
            URLQueryItem(name: "student_id", value: "eq.\(studentId)"),
            URLQueryItem(name: "select", value: "job_id")
        ]
        let favorites = try await client.fetch([Favorite].self, .table("favorites", query: query))
        return favorites.compactMap { $0.jobId }
    }

    /// Favori ilanların tam listesi (§4.6).
    func fetchFavoriteJobs(studentId: String) async throws -> [JobPost] {
        let ids = try await fetchFavoriteJobIds(studentId: studentId)
        guard !ids.isEmpty else { return [] }

        let query = [
            URLQueryItem(name: "id", value: "in.(\(ids.joined(separator: ",")))"),
            URLQueryItem(name: "is_active", value: "eq.true"),
            URLQueryItem(name: "select", value: JobService.listSelect),
            URLQueryItem(name: "order", value: "created_at.desc")
        ]
        return try await client.fetch([JobPost].self, .table("job_posts", query: query))
    }

    /// POST /rest/v1/favorites
    func addFavorite(studentId: String, jobId: String) async throws {
        let body = FavoriteCreateRequest(jobId: jobId, studentId: studentId)
        _ = try await client.perform(
            APIEndpoint.table("favorites", method: .post, body: body, preferRepresentation: true)
        )
    }

    /// DELETE /rest/v1/favorites?student_id=eq.<id>&job_id=eq.<id>
    func removeFavorite(studentId: String, jobId: String) async throws {
        let query = [
            URLQueryItem(name: "student_id", value: "eq.\(studentId)"),
            URLQueryItem(name: "job_id", value: "eq.\(jobId)")
        ]
        _ = try await client.perform(APIEndpoint.table("favorites", method: .delete, query: query))
    }

    // MARK: - İş uyarısı (job_alerts)

    /// GET /rest/v1/job_alerts?student_id=eq.<kendi id>&limit=1
    func fetchAlert(studentId: String) async throws -> JobAlert? {
        let query = [
            URLQueryItem(name: "student_id", value: "eq.\(studentId)"),
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "limit", value: "1")
        ]
        let alerts = try await client.fetch([JobAlert].self, .table("job_alerts", query: query))
        return alerts.first
    }

    /// Oturumdaki öğrencinin iş uyarısını kaydeder (JobAlertToggle çağırır).
    /// student_id = SessionManager.shared.studentProfileId.
    /// 23505 (duplicate) gelirse PATCH /rest/v1/job_alerts?student_id=eq.<id> ile güncellenir.
    @MainActor
    @discardableResult
    func saveAlert(fieldName: String?, city: String?) async throws -> JobAlert? {
        guard let studentId = SessionManager.shared.studentProfileId else {
            throw AppError.notLoggedIn
        }
        return try await saveAlert(studentId: studentId, fieldName: fieldName, city: city)
    }

    /// Uyarıyı kaydeder (PK = student_id → upsert mantığı).
    /// 1) POST (insert) dener; 23505 gelirse 2) PATCH ile günceller.
    /// Alan ve şehir boşsa kayıt silinir (uyarı kapatılır).
    @discardableResult
    func saveAlert(studentId: String, fieldName: String?, city: String?) async throws -> JobAlert? {
        let field = (fieldName?.isEmpty ?? true) ? nil : fieldName
        let selectedCity = (city?.isEmpty ?? true) ? nil : city

        guard field != nil || selectedCity != nil else {
            try await deleteAlert(studentId: studentId)
            return nil
        }

        // 1) Insert dene
        do {
            let body = JobAlertCreateRequest(studentId: studentId,
                                             fieldName: field,
                                             city: selectedCity)
            let created = try await client.fetch([JobAlert].self,
                                                 APIEndpoint.table("job_alerts",
                                                                   method: .post,
                                                                   body: body,
                                                                   preferRepresentation: true))
            return created.first
        } catch let error as AppError {
            // 2) 23505 → kayıt zaten var → PATCH (API_CONTRACT.md §2 job_alerts)
            guard error.sqlState == "23505" else { throw error }
            let body = JobAlertUpdateRequest(fieldName: field, city: selectedCity)
            let query = [URLQueryItem(name: "student_id", value: "eq.\(studentId)")]
            let updated = try await client.fetch([JobAlert].self,
                                                 APIEndpoint.table("job_alerts",
                                                                   method: .patch,
                                                                   query: query,
                                                                   body: body,
                                                                   preferRepresentation: true))
            return updated.first
        }
    }

    /// DELETE /rest/v1/job_alerts?student_id=eq.<kendi id>
    func deleteAlert(studentId: String) async throws {
        let query = [URLQueryItem(name: "student_id", value: "eq.\(studentId)")]
        _ = try await client.perform(APIEndpoint.table("job_alerts", method: .delete, query: query))
    }
}
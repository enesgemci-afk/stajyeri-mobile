//
//  ApplicationService.swift
//  Stajyeri
//
//  Başvuru akışı — API_CONTRACT.md §4.4'teki sıra birebir uygulanır:
//    1) student_profiles oluştur → 2) yaş/veli kontrolü →
//    3) applications insert (kvkk_consented_at dahil, geriye uyumlu retry) →
//    4) notify_employer_new_application (hata yutulur) →
//    5) 18 yaş altı guardian_consents insert + paylaşılabilir link.
//
//  ⚠️ applications.student_id → student_profiles.id (profiles.id DEĞİL).
//  ⚠️ status: "pending" | "approved" | "rejected" ("fulfilled" YOKTUR).
//  ⚠️ RLS notu (§8): sorgular her zaman kendi student_id'siyle filtrelenir.
//

import Foundation

/// Başvuru sonucu.
struct ApplyResult {
    let applicationId: String?
    /// 18 yaş altı başvurularda paylaşılacak veli onay bağlantısı.
    let guardianConsentURL: URL?
    let guardianToken: String?
}

final class ApplicationService {

    private let client = SupabaseClient.shared
    private let authService = AuthService()

    // MARK: - Başvuru gönder

    func submitApplication(jobId: String,
                           profileId: String,
                           fieldName: String?,
                           educationLevel: String?,
                           schoolName: String?,
                           fullName: String?,
                           phone: String,
                           message: String,
                           birthYear: Int,
                           kvkkConsented: Bool,
                           guardianName: String?,
                           guardianPhone: String?,
                           guardianRelation: String?) async throws -> ApplyResult {

        // KVKK açık rızası zorunlu (API_CONTRACT.md §5, §6)
        guard kvkkConsented else {
            throw AppError.unknown(ErrorTexts.kvkk)
        }

        // 18 yaş altı veli kontrolü (API_CONTRACT.md §4.4 adım 2)
        let needsGuardian = AppConstants.requiresGuardian(birthYear: birthYear)
        if needsGuardian {
            let name = (guardianName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else {
                throw AppError.unknown(ErrorTexts.guardianRequired)
            }
            let digits = (guardianPhone ?? "").filter { $0.isNumber }
            guard digits.count >= 10 else {
                throw AppError.unknown(ErrorTexts.guardianPhone)
            }
        }

        // 1) student_profiles yoksa oluştur
        let studentProfile = try await authService.ensureStudentProfile(
            profileId: profileId,
            fieldName: fieldName,
            educationLevel: educationLevel,
            schoolName: schoolName
        )
        let studentId = studentProfile.id
        guard !studentId.isEmpty else {
            throw AppError.unknown(ErrorTexts.general)
        }

        // 3) applications kaydı
        let applicationId = try await insertApplication(
            jobId: jobId,
            studentId: studentId,
            phone: phone,
            message: message,
            birthYear: birthYear,
            guardianStatus: needsGuardian ? "pending" : "not_required"
        )

        // 4) İşverene bildirim (hata yutulur — §4.4 adım 4)
        try? await client.perform(.rpc("notify_employer_new_application",
                                       body: NotifyEmployerArgs(pJobId: jobId)))

        // 5) 18 yaş altı veli onayı
        var guardianURL: URL?
        var guardianToken: String?
        if needsGuardian {
            let token = UUID().uuidString.lowercased()
            let result = try await insertGuardianConsent(
                applicationId: applicationId ?? "",
                studentId: studentId,
                guardianName: guardianName ?? "",
                guardianPhone: guardianPhone,
                relation: guardianRelation,
                birthYear: birthYear,
                token: token
            )
            guardianToken = result
            guardianURL = AppConstants.guardianConsentURL(token: result)
        }

        return ApplyResult(applicationId: applicationId,
                           guardianConsentURL: guardianURL,
                           guardianToken: guardianToken)
    }

    // MARK: - applications insert (geriye uyumlu)

    private func insertApplication(jobId: String,
                                   studentId: String,
                                   phone: String,
                                   message: String,
                                   birthYear: Int,
                                   guardianStatus: String) async throws -> String? {
        let fullBody = ApplicationCreateRequest(
            jobId: jobId,
            studentId: studentId,
            status: "pending",
            phone: phone,
            message: message,
            birthYear: birthYear,
            guardianStatus: guardianStatus,
            kvkkConsentedAt: Date()
        )

        do {
            return try await postApplication(fullBody)
        } catch let error as AppError {
            // 23505 → aynı ilana tekrar başvuru (§5)
            if error.sqlState == "23505" {
                throw AppError.unknown(ErrorTexts.alreadyApplied)
            }

            // Eski sütun yoksa (kvkk_consented_at / birth_year / guardian_status)
            // bu alanlar olmadan yeniden dene (geriye uyum — §4.4 adım 3).
            if isMissingColumnError(error) {
                let legacyBody = ApplicationLegacyCreateRequest(jobId: jobId,
                                                                studentId: studentId,
                                                                status: "pending",
                                                                phone: phone,
                                                                message: message)
                do {
                    return try await postApplication(legacyBody)
                } catch let legacyError as AppError {
                    if legacyError.sqlState == "23505" {
                        throw AppError.unknown(ErrorTexts.alreadyApplied)
                    }
                    throw AppError.unknown(legacyError.localizedDescription)
                }
            }

            throw AppError.unknown(error.localizedDescription)
        }
    }

    private func postApplication(_ body: any Encodable) async throws -> String? {
        let endpoint = APIEndpoint.table("applications",
                                         method: .post,
                                         body: body,
                                         preferRepresentation: true)
        let created = try await client.fetch([Application].self, endpoint)
        return created.first?.id
    }

    // MARK: - guardian_consents insert (§4.4 adım 5)

    /// Veli muvafakati kaydı oluşturur ve dönen consent_token'ı verir.
    /// - application_id ve consent_token UNIQUE'tir.
    /// - Eski şemada status/consent_text_version yoksa geriye uyumlu denenir.
    private func insertGuardianConsent(applicationId: String,
                                       studentId: String,
                                       guardianName: String,
                                       guardianPhone: String?,
                                       relation: String?,
                                       birthYear: Int,
                                       token: String) async throws -> String {
        let fullBody = GuardianConsentCreateRequest(
            applicationId: applicationId,
            studentId: studentId,
            guardianName: guardianName,
            guardianPhone: guardianPhone,
            relation: relation,
            studentBirthYear: birthYear,
            consentToken: token,
            provider: "link",
            status: "pending",
            consentTextVersion: AppConstants.consentTextVersion
        )

        do {
            _ = try await client.perform(
                APIEndpoint.table("guardian_consents", method: .post, body: fullBody, preferRepresentation: true)
            )
            return token
        } catch let error as AppError {
            // 23505 → bu başvuru için kayıt zaten var → mevcut token'ı kullan
            if error.sqlState == "23505" {
                if let existing = try? await fetchGuardianToken(applicationId: applicationId) {
                    return existing
                }
                throw AppError.unknown("Veli onay kaydı zaten mevcut. Lütfen Başvurularım sayfasından kontrol edin.")
            }

            // Yeni kolonlar (status / consent_text_version) yoksa sadeleştirilmiş gövdeyle dene
            if isMissingColumnError(error) {
                let legacyBody = GuardianConsentLegacyCreateRequest(
                    applicationId: applicationId,
                    studentId: studentId,
                    guardianName: guardianName,
                    guardianPhone: guardianPhone,
                    relation: relation,
                    studentBirthYear: birthYear,
                    consentToken: token,
                    provider: "link"
                )
                do {
                    _ = try await client.perform(
                        APIEndpoint.table("guardian_consents", method: .post, body: legacyBody, preferRepresentation: true)
                    )
                    return token
                } catch {
                    throw AppError.unknown("Başvurunuz alındı ancak veli onay kaydı oluşturulamadı. Lütfen Başvurularım sayfasından kontrol edin.")
                }
            }

            throw AppError.unknown("Başvurunuz alındı ancak veli onay kaydı oluşturulamadı. Lütfen Başvurularım sayfasından kontrol edin.")
        }
    }

    /// application_id'ye ait mevcut consent_token'ı okur (yalnızca kendi kaydı).
    private func fetchGuardianToken(applicationId: String) async throws -> String? {
        let query = [
            URLQueryItem(name: "application_id", value: "eq.\(applicationId)"),
            URLQueryItem(name: "select", value: "consent_token"),
            URLQueryItem(name: "limit", value: "1")
        ]
        let list = try await client.fetch([GuardianConsent].self, .table("guardian_consents", query: query))
        return list.first?.consentToken
    }

    /// PostgREST "PGRST204 / Could not find the 'x' column" hatasını tanır.
    private func isMissingColumnError(_ error: AppError) -> Bool {
        if error.sqlState == "PGRST204" {
            return true
        }
        guard case let .server(_, message, _) = error else {
            return false
        }
        let lower = message.lowercased(with: Locale(identifier: "tr_TR"))
        return lower.contains("could not find the")
            || lower.contains("kvkk_consented_at")
            || lower.contains("birth_year")
            || lower.contains("guardian_status")
            || lower.contains("consent_text_version")
            || lower.contains("column")
            || lower.contains("schema cache")
    }

    // MARK: - Başvurularım (§4.5)

    /// Yalnızca kendi başvuruları (RLS §8 — öğrenci kendi verisiyle filtreler).
    func fetchApplications(studentId: String) async throws -> [Application] {
        let query = [
            URLQueryItem(name: "student_id", value: "eq.\(studentId)"),
            URLQueryItem(name: "order", value: "created_at.desc"),
            URLQueryItem(name: "select", value: "*,job_posts(id,title,field_name,program_type,city,district,created_at,company_details(id,company_name))")
        ]
        return try await client.fetch([Application].self, .table("applications", query: query))
    }
}

/// RPC argümanı → JSON: { "p_job_id": "..." }
private struct NotifyEmployerArgs: Encodable {
    let pJobId: String
}
//
//  AuthService.swift
//  Stajyeri
//
//  GoTrue kimlik doğrulama + profiles / student_profiles işlemleri.
//  API_CONTRACT.md §1 ve §4.4.
//

import Foundation

final class AuthService {

    private let client = SupabaseClient.shared

    // MARK: - Giriş / Kayıt / Çıkış

    /// POST /auth/v1/token?grant_type=password
    func signIn(email: String, password: String) async throws -> AuthSession {
        let endpoint = APIEndpoint.auth("token",
                                        query: [URLQueryItem(name: "grant_type", value: "password")],
                                        body: PasswordGrantRequest(email: email, password: password))
        do {
            let session = try await client.fetch(AuthSession.self, endpoint)
            store(session)
            return session
        } catch {
            throw mapAuthError(error)
        }
    }

    /// POST /auth/v1/signup → POST /rest/v1/profiles (upsert)
    /// API_CONTRACT.md §1: kayıt sonrası profil tamamlama.
    /// Okul adı verilmişse `student_profiles` kaydı da oluşturulur (§2).
    func signUp(fullName: String, email: String, password: String, schoolName: String? = nil) async throws -> AuthSession {
        let request = SignUpRequest(email: email,
                                    password: password,
                                    data: SignUpMetadata(fullName: fullName))
        let response: SignUpResponse
        do {
            response = try await client.fetch(SignUpResponse.self, .auth("signup", body: request))
        } catch {
            throw mapAuthError(error)
        }

        // GoTrue, e-posta doğrulaması açıksa oturum döndürmeyebilir.
        var session: AuthSession?
        if let accessToken = response.accessToken, let refreshToken = response.refreshToken {
            let created = AuthSession(accessToken: accessToken,
                                      refreshToken: refreshToken,
                                      expiresIn: response.expiresIn,
                                      tokenType: response.tokenType,
                                      user: response.user)
            store(created)
            session = created
        }

        let userId = response.user?.id ?? response.id ?? ""

        // Profil tamamlama (upsert). Hata olsa bile kayıt başarılı sayılır;
        // profil eksikse sonraki oturumda Profile ekranından tamamlanabilir.
        if !userId.isEmpty {
            do {
                _ = try await upsertProfile(id: userId, fullName: fullName)
            } catch {
                // Oturum yoksa (e-posta doğrulaması) giriş yapıp yeniden dene.
                if session == nil, let fresh = try? await signIn(email: email, password: password),
                   let freshId = fresh.user?.id {
                    _ = try? await upsertProfile(id: freshId, fullName: fullName)
                    return fresh
                }
            }

            // Kayıt formunda okul adı girildiyse student_profiles kaydı da aç.
            if let schoolName, !schoolName.trimmingCharacters(in: .whitespaces).isEmpty {
                _ = try? await ensureStudentProfile(profileId: userId,
                                                    fieldName: nil,
                                                    educationLevel: nil,
                                                    schoolName: schoolName)
            }
        }

        if let session {
            return session
        }
        // Oturum dönmeyen durumlarda kullanıcı giriş ekranına yönlendirilir.
        throw AppError.unknown("Hesabınız oluşturuldu. Lütfen e-posta adresinizi doğrulayın ve giriş yapın.")
    }

    /// POST /auth/v1/recover
    func recoverPassword(email: String) async throws {
        let body = RecoverRequest(email: email, redirectTo: AppConstants.webBase)
        do {
            try await client.perform(.auth("recover", body: body))
        } catch {
            throw mapAuthError(error)
        }
    }

    /// POST /auth/v1/logout
    func signOut() async {
        let token = KeychainStore.shared.get(.accessToken)
        if token != nil {
            try? await client.perform(APIEndpoint(path: "/auth/v1/logout", method: .post))
        }
        KeychainStore.shared.clearSession()
    }

    /// POST /auth/v1/token?grant_type=refresh_token
    func refreshSession(refreshToken: String) async throws -> AuthSession {
        let endpoint = APIEndpoint.auth("token",
                                        query: [URLQueryItem(name: "grant_type", value: "refresh_token")],
                                        body: RefreshGrantRequest(refreshToken: refreshToken))
        let session = try await client.fetch(AuthSession.self, endpoint)
        store(session)
        return session
    }

    /// GET /auth/v1/user — oturumun geçerliliğini doğrular.
    func currentUser() async throws -> AuthUser {
        try await client.fetch(AuthUser.self,
                               APIEndpoint(path: "/auth/v1/user", method: .get, authorized: true))
    }

    // MARK: - profiles

    /// GET /rest/v1/profiles?profile_id=eq.<uid>
    func fetchProfile(userId: String) async throws -> Profile? {
        let query = [
            URLQueryItem(name: "id", value: "eq.\(userId)"),
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "limit", value: "1")
        ]
        let profiles = try await client.fetch([Profile].self, .table("profiles", query: query))
        return profiles.first
    }

    /// POST /rest/v1/profiles (upsert)
    @discardableResult
    func upsertProfile(id: String, fullName: String) async throws -> Profile {
        let body = ProfileUpsertRequest(id: id, fullName: fullName, userType: "student")
        let endpoint = APIEndpoint.table("profiles",
                                         method: .post,
                                         query: [URLQueryItem(name: "on_conflict", value: "id")],
                                         body: body,
                                         preferRepresentation: true)
        let result = try await client.fetch([Profile].self, endpoint)
        if let first = result.first {
            return first
        }
        return Profile(id: id, fullName: fullName, userType: "student")
    }

    /// PATCH /rest/v1/profiles?id=eq.<id>
    func updateProfile(userId: String, fullName: String?, phone: String?) async throws {
        let body = ProfileUpdateRequest(fullName: fullName, phone: phone)
        let endpoint = APIEndpoint.table("profiles",
                                         method: .patch,
                                         query: [URLQueryItem(name: "id", value: "eq.\(userId)")],
                                         body: body,
                                         preferRepresentation: true)
        _ = try await client.perform(endpoint)
    }

    // MARK: - student_profiles

    /// GET /rest/v1/student_profiles?profile_id=eq.<uid>
    func fetchStudentProfile(profileId: String) async throws -> StudentProfile? {
        let query = [
            URLQueryItem(name: "profile_id", value: "eq.\(profileId)"),
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "limit", value: "1")
        ]
        let list = try await client.fetch([StudentProfile].self, .table("student_profiles", query: query))
        return list.first
    }

    /// Yoksa `student_profiles` kaydı oluşturur (API_CONTRACT.md §4.4 adım 1).
    /// Varsa mevcut kaydı döndürür; boş alanlar (ör. kayıtta girilen okul adı
    /// dışında kalanlar) verilen değerlerle tamamlanır.
    @discardableResult
    func ensureStudentProfile(profileId: String,
                              fieldName: String?,
                              educationLevel: String?,
                              schoolName: String?) async throws -> StudentProfile {
        if let existing = try await fetchStudentProfile(profileId: profileId) {
            let fillField = Self.isBlank(existing.fieldName) && !Self.isBlank(fieldName)
            let fillLevel = Self.isBlank(existing.educationLevel) && !Self.isBlank(educationLevel)
            let fillSchool = Self.isBlank(existing.schoolName) && !Self.isBlank(schoolName)

            if fillField || fillLevel || fillSchool {
                try? await updateStudentProfile(
                    studentProfileId: existing.id,
                    fieldName: fillField ? fieldName : existing.fieldName,
                    educationLevel: fillLevel ? educationLevel : existing.educationLevel,
                    schoolName: fillSchool ? schoolName : existing.schoolName
                )
                if let refreshed = try await fetchStudentProfile(profileId: profileId) {
                    return refreshed
                }
            }
            return existing
        }
        let body = StudentProfileCreateRequest(profileId: profileId,
                                               fieldName: fieldName,
                                               educationLevel: educationLevel,
                                               schoolName: schoolName)
        let endpoint = APIEndpoint.table("student_profiles",
                                         method: .post,
                                         body: body,
                                         preferRepresentation: true)
        let created = try await client.fetch([StudentProfile].self, endpoint)
        if let first = created.first {
            return first
        }
        if let existing = try await fetchStudentProfile(profileId: profileId) {
            return existing
        }
        throw AppError.unknown(ErrorTexts.general)
    }

    /// PATCH /rest/v1/student_profiles?id=eq.<id>
    func updateStudentProfile(studentProfileId: String,
                              fieldName: String?,
                              educationLevel: String?,
                              schoolName: String?) async throws {
        let body = StudentProfileUpdateRequest(fieldName: fieldName,
                                                educationLevel: educationLevel,
                                                schoolName: schoolName)
        let endpoint = APIEndpoint.table("student_profiles",
                                         method: .patch,
                                         query: [URLQueryItem(name: "id", value: "eq.\(studentProfileId)")],
                                         body: body,
                                         preferRepresentation: true)
        _ = try await client.perform(endpoint)
    }

    // MARK: - Yardımcılar

    /// String? değerinin boş olup olmadığını kontrol eder.
    private static func isBlank(_ value: String?) -> Bool {
        guard let value else { return true }
        return value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func store(_ session: AuthSession) {
        KeychainStore.shared.set(session.accessToken, for: .accessToken)
        KeychainStore.shared.set(session.refreshToken, for: .refreshToken)
        if let userId = session.user?.id {
            KeychainStore.shared.set(userId, for: .userId)
        }
    }

    /// GoTrue hata mesnetlarını API_CONTRACT.md §5'e göre Türkçeleştirir.
    private func mapAuthError(_ error: Error) -> Error {
        guard let appError = error as? AppError else {
            return error
        }
        guard case let .server(status, message, code) = appError else {
            return appError
        }
        let lower = message.lowercased(with: Locale(identifier: "tr_TR"))

        if lower.contains("already registered") || lower.contains("already been registered")
            || code == "email_exists" {
            return AppError.server(status: status, message: ErrorTexts.emailRegistered, code: code)
        }
        if lower.contains("invalid login credentials") || lower.contains("invalid_credentials") {
            return AppError.server(status: status,
                                   message: "E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.",
                                   code: code)
        }
        if lower.contains("email not confirmed") {
            return AppError.server(status: status,
                                   message: "E-posta adresiniz henüz doğrulanmadı. Lütfen e-postanızdaki bağlantıya tıklayıp tekrar deneyin.",
                                   code: code)
        }
        if lower.contains("rate limit") || code == "over_email_send_rate_limit" {
            return AppError.server(status: status,
                                   message: "Çok fazla deneme yaptınız. Lütfen bir süre sonra tekrar deneyin.",
                                   code: code)
        }
        if lower.contains("password") && (lower.contains("least") || lower.contains("short") || lower.contains("weak")) {
            return AppError.server(status: status,
                                   message: "Şifreniz en az 6 karakter olmalıdır.",
                                   code: code)
        }
        if lower.contains("invalid email") || lower.contains("unable to validate") {
            return AppError.server(status: status,
                                   message: "Geçerli bir e-posta adresi girin.",
                                   code: code)
        }
        if lower.contains("user not found") {
            return AppError.server(status: status,
                                   message: "Bu e-posta adresi ile kayıtlı bir hesap bulunamadı.",
                                   code: code)
        }
        return AppError.server(status: status,
                               message: message.isEmpty ? ErrorTexts.general : message,
                               code: code)
    }
}

// MARK: - Esnek signup yanıtı

/// GoTrue signup yanıtı; e-posta doğrulaması açıksa oturum alanları boş gelebilir.
private struct SignUpResponse: Decodable {
    let id: String?
    let accessToken: String?
    let refreshToken: String?
    let expiresIn: Int?
    let tokenType: String?
    let user: AuthUser?
}
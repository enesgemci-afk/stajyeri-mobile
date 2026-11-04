//
//  AuthModels.swift
//  Stajyeri
//
//  GoTrue giriş/kayıt yanıtları ve `profiles` tablosu modelleri.
//

import Foundation

// MARK: - GoTrue

/// POST /auth/v1/token yanıt gövdesi.
struct AuthSession: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int?
    let tokenType: String?
    let user: AuthUser?
}

/// GoTrue kullanıcısı.
struct AuthUser: Codable {
    let id: String
    let email: String?
    let createdAt: Date?
}

/// POST /auth/v1/signup istek gövdesi.
struct SignUpRequest: Codable {
    let email: String
    let password: String
    let data: SignUpMetadata
}

struct SignUpMetadata: Codable {
    let fullName: String
}

/// POST /auth/v1/token?grant_type=password istek gövdesi.
struct PasswordGrantRequest: Codable {
    let email: String
    let password: String
}

/// POST /auth/v1/token?grant_type=refresh_token istek gövdesi.
struct RefreshGrantRequest: Codable {
    let refreshToken: String
}

/// POST /auth/v1/recover istek gövdesi.
struct RecoverRequest: Codable {
    let email: String
    let redirectTo: String
}

// MARK: - profiles tablosu

struct Profile: Codable, Identifiable, Equatable {
    let id: String
    var fullName: String?
    var phone: String?
    var userType: String?
    var avatarUrl: String?
    var isAdmin: Bool?
    var premiumUntil: Date?
    var createdAt: Date?

    /// "student" | "employer"
    var isStudent: Bool { userType != "employer" }
}

/// POST /rest/v1/profiles upsert gövdesi (API_CONTRACT.md §1).
struct ProfileUpsertRequest: Codable {
    let id: String
    let fullName: String
    let userType: String
}

/// PATCH /rest/v1/profiles?id=eq.<id> gövdesi.
struct ProfileUpdateRequest: Codable {
    var fullName: String?
    var phone: String?
}
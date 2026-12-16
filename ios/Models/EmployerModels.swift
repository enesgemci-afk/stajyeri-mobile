//
//  EmployerModels.swift
//  Stajyeri
//
//  İşveren Paneli modelleri (API_CONTRACT.md §3.5).
//
//  Canlı veritabanı gerçeği (2026-12-16):
//   - company_details / job_posts → INSERT/UPDATE/DELETE **çalışıyor**.
//   - applications → SELECT **çalışıyor**, ancak UPDATE politikası **yok**
//     (PATCH 0 satır döner). Durum değişikliği bu yüzden doğrulanır ve
//     değişmemişse dürüst bir hata mesajı gösterilir.
//

import Foundation

// ---------- profiles (rol) ----------

struct EmployerProfile: Codable, Equatable {
    let id: String
    var userType: String?
    var fullName: String?
    var phone: String?
}

// ---------- company_details ----------

struct EmployerCompany: Codable, Identifiable, Equatable {
    let id: String
    var profileId: String?
    var companyName: String?
    var taxNumber: String?
    var industrialZone: String?
    var city: String?
    var district: String?
    var hasMasterTrainer: Bool?
    var website: String?
    var companyLogoUrl: String?
    var createdAt: Date?
}

struct EmployerCompanyCreateRequest: Encodable {
    let profileId: String
    let companyName: String
    let city: String
    let district: String
    var taxNumber: String?
    var industrialZone: String?
    var hasMasterTrainer: Bool?
    var website: String?
}

struct EmployerCompanyUpdateRequest: Encodable {
    var companyName: String?
    var city: String?
    var district: String?
    var taxNumber: String?
    var industrialZone: String?
    var hasMasterTrainer: Bool?
    var website: String?
}

// ---------- job_posts ----------

struct EmployerJob: Codable, Identifiable, Equatable {
    let id: String
    var companyId: String?
    var title: String
    var description: String?
    var fieldName: String?
    var programType: String?
    var city: String?
    var district: String?
    var hasShuttle: Bool?
    var hasLunch: Bool?
    var quota: Int?
    var wageInfo: String?
    var isActive: Bool?
    var createdAt: Date?
}

struct EmployerJobCreateRequest: Encodable {
    let companyId: String
    let title: String
    let description: String
    let fieldName: String
    let programType: String
    let city: String
    let district: String
    let quota: Int
    let hasShuttle: Bool
    let hasLunch: Bool
    var wageInfo: String?
    let isActive: Bool
}

struct EmployerJobUpdateRequest: Encodable {
    var title: String?
    var description: String?
    var fieldName: String?
    var programType: String?
    var city: String?
    var district: String?
    var quota: Int?
    var hasShuttle: Bool?
    var hasLunch: Bool?
    var wageInfo: String?
    var isActive: Bool?
}

// ---------- applications ----------

/// Başvuru içinden gömülü ilan.
struct EmployerApplicationJob: Codable, Equatable {
    let id: String
    var title: String
    var fieldName: String?
    var programType: String?
    var city: String?
    var district: String?
}

/// Başvuru içinden gömülü öğrenci profili.
struct EmployerApplicationStudent: Codable, Equatable {
    var fieldName: String?
    var educationLevel: String?
    var profiles: EmployerStudentProfile?
}

struct EmployerStudentProfile: Codable, Equatable {
    var fullName: String?
    var phone: String?
}

struct EmployerApplication: Codable, Identifiable, Equatable {
    let id: String
    var status: String?
    var phone: String?
    var message: String?
    var createdAt: Date?
    var respondedAt: Date?
    var studentId: String?
    var jobPosts: EmployerApplicationJob?
    var studentProfiles: EmployerApplicationStudent?

    var studentName: String {
        studentProfiles?.profiles?.fullName ?? "Öğrenci"
    }

    var statusText: String {
        AppConstants.applicationStatusLabel(for: status)
    }

    var createdText: String {
        guard let createdAt else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: createdAt)
    }
}

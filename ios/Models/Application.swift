//
//  Application.swift
//  Stajyeri
//
//  `applications` tablosu (API_CONTRACT.md §2, §4.4).
//  ⚠️ status: pending | approved | rejected — "fulfilled" YOKTUR.
//  ⚠️ student_id → student_profiles.id (profiles.id DEĞİL).
//

import Foundation

struct Application: Codable, Identifiable, Equatable {
    let id: String
    var jobId: String?
    /// FK → student_profiles.id (profiles.id DEĞİL!)
    var studentId: String?
    /// "pending" | "approved" | "rejected"
    var status: String?
    var phone: String?
    var message: String?
    var birthYear: Int?
    /// "not_required" | "pending" | "approved" | "rejected"
    var guardianStatus: String?
    var kvkkConsentedAt: Date?
    /// İşverenin ilk yanıt verdiği an
    var respondedAt: Date?
    var createdAt: Date?
    /// İlişkili ilan (§4.5 select).
    var jobPosts: JobPost?

    // MARK: - Görüntüleme

    /// Durum etiketleri (web → lib/appStatus.ts): İncelemede / Olumlu / Olumsuz
    var statusText: String {
        AppConstants.applicationStatusLabel(for: status)
    }

    var isApproved: Bool { status == "approved" }

    /// İşveren yanıt verdi mi? (responded_at)
    var isResponded: Bool { respondedAt != nil }

    var createdText: String {
        guard let createdAt else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: createdAt)
    }
}

/// POST /rest/v1/applications gövdesi (API_CONTRACT.md §4.4 adım 3).
struct ApplicationCreateRequest: Codable {
    let jobId: String
    let studentId: String
    let status: String
    var phone: String?
    var message: String?
    var birthYear: Int?
    var guardianStatus: String?
    var kvkkConsentedAt: Date?
}

/// Geriye uyumlu yeniden deneme için sadeleştirilmiş gövde
/// (kvkk_consented_at / birth_year / guardian_status sütunları yoksa).
struct ApplicationLegacyCreateRequest: Codable {
    let jobId: String
    let studentId: String
    let status: String
    var phone: String?
    var message: String?
}

// MARK: - Başvuru sayısı (kart sosyal kanıtı)

/// `applications` tablosundan **yalnızca** `job_id` kolonu.
/// API_CONTRACT.md §4.1.1 — telefon / mesaj / doğum yılı hiçbir zaman okunmaz.
struct ApplicationJobId: Codable {
    let jobId: String?
}
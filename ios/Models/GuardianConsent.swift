//
//  GuardianConsent.swift
//  Stajyeri
//
//  `guardian_consents` tablosu — 18 yaş altı başvurularda veli muvafakati
//  (API_CONTRACT.md §2, §4.4 adım 5). 3308 sayılı Kanun gereği zorunludur.
//
//  ⚠️ application_id ve consent_token ayrı ayrı UNIQUE.
//  ⚠️ Veli onay sayfası GİRİŞSİZ çalışır → mobilde yalnızca INSERT + link
//     üretimi yapılır; onay okuma/yazma RPC'leri web tarafındadır.
//

import Foundation

struct GuardianConsent: Codable, Identifiable, Equatable {
    let id: String?
    var applicationId: String?
    var studentId: String?
    var guardianName: String?
    var guardianPhone: String?
    var relation: String?
    var studentBirthYear: Int?
    var consentToken: String?
    /// "link" | "sms" | "edevlet"
    var provider: String?
    /// "pending" | "approved" | "rejected" | "expired"
    var status: String?
    /// Varsayılan now() + 7 gün
    var expiresAt: Date?
    var approvedAt: Date?
    var approverIp: String?
    /// Varsayılan "v1"
    var consentTextVersion: String?
    var createdAt: Date?

    /// Paylaşılacak veli onay bağlantısı.
    var consentURL: URL? {
        guard let consentToken else { return nil }
        return AppConstants.guardianConsentURL(token: consentToken)
    }
}

/// POST /rest/v1/guardian_consents gövdesi.
struct GuardianConsentCreateRequest: Codable {
    let applicationId: String
    let studentId: String
    let guardianName: String
    var guardianPhone: String?
    var relation: String?
    let studentBirthYear: Int
    let consentToken: String
    let provider: String
    var status: String?
    var consentTextVersion: String?
}

/// Eski şemaya geriye uyumlu yeniden deneme gövdesi.
struct GuardianConsentLegacyCreateRequest: Codable {
    let applicationId: String
    let studentId: String
    let guardianName: String
    var guardianPhone: String?
    var relation: String?
    let studentBirthYear: Int
    let consentToken: String
    let provider: String
}
//
//  TrainerRating.swift
//  Stajyeri
//
//  Staj Kalite Puanı — `trainer_ratings` tablosu (API_CONTRACT.md §2).
//  ⚠️ application_id UNIQUE → ikinci değerlendirme 23505.
//  ⚠️ RLS: INSERT yalnızca başvuru status='approved' iken mümkündür.
//  ⚠️ RLS: SELECT anon'a kapalı — boyut dökümü yalnızca üye görür.
//
//  Şema canlı API ile doğrulandı:
//    safety · education_quality · respect · wage_order (1-5)
//    would_recommend (bool) · comment · trainer_name
//
//  Dört boyut bilinçli olarak 3308 sayılı Kanun ekseninde seçildi:
//  güvenlik, öğretim kalitesi, saygı ve ücret düzeni.
//

import Foundation
import SwiftUI

struct TrainerRating: Codable, Identifiable, Equatable {
    let id: String
    var applicationId: String?
    var companyId: String?
    var studentId: String?
    var trainerName: String?
    var educationQuality: Int?
    var safety: Int?
    var respect: Int?
    var wageOrder: Int?
    var comment: String?
    var wouldRecommend: Bool?
    var createdAt: Date?
}

/// POST /rest/v1/trainer_ratings gövdesi — dört boyut zorunlu (NOT NULL).
struct TrainerRatingCreateRequest: Codable {
    let applicationId: String
    let companyId: String
    let studentId: String
    var trainerName: String?
    let educationQuality: Int
    let safety: Int
    let respect: Int
    let wageOrder: Int
    var comment: String?
    let wouldRecommend: Bool
}

/// Dört kalite boyutunun ortalama dökümü.
///
/// Gizlilik: yalnızca sayısal boyutlar toplanır. Yorum, öğrenci adı ve usta adı
/// ASLA toplulaştırılmaz — başka öğrencilere gösterilmez.
struct QualityBreakdown: Equatable {

    var safety: Double?
    var educationQuality: Double?
    var respect: Double?
    var wageOrder: Double?
    var recommendRatio: Double?
    var count: Int = 0

    var hasData: Bool { count > 0 }

    init() {}

    init(rows: [TrainerRating]) {
        count = rows.count
        guard !rows.isEmpty else { return }
        safety = Self.average(rows.compactMap(\.safety))
        educationQuality = Self.average(rows.compactMap(\.educationQuality))
        respect = Self.average(rows.compactMap(\.respect))
        wageOrder = Self.average(rows.compactMap(\.wageOrder))
        let recommended = rows.filter { $0.wouldRecommend == true }.count
        recommendRatio = Double(recommended) / Double(rows.count)
    }

    private static func average(_ values: [Int]) -> Double? {
        guard !values.isEmpty else { return nil }
        return Double(values.reduce(0, +)) / Double(values.count)
    }

    /// Ekranda gösterilecek boyut satırları.
    var rows: [(label: String, icon: String, value: Double?)] {
        [
            ("Güvenlik", "checkmark.shield.fill", safety),
            ("Eğitim kalitesi", "graduationcap.fill", educationQuality),
            ("Saygı", "person.2.fill", respect),
            ("Ücret düzeni", "wallet.pass.fill", wageOrder)
        ]
    }
}

/// `get_company_trust_scores` rozeti (RPC §3) — canlı şema ile doğrulandı.
enum TrustBadgeLevel: String {
    case none
    case bronze
    case silver
    case gold

    init(raw: String?) {
        switch raw?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "gold": self = .gold
        case "silver": self = .silver
        case "bronze": self = .bronze
        default: self = .none
        }
    }

    var label: String {
        switch self {
        case .gold: return "Altın İşletme"
        case .silver: return "Gümüş İşletme"
        case .bronze: return "Bronz İşletme"
        case .none: return "Değerlendirme bekleniyor"
        }
    }

    var systemImage: String {
        switch self {
        case .gold: return "rosette"
        case .silver: return "checkmark.seal.fill"
        case .bronze: return "star.fill"
        case .none: return "star"
        }
    }

    var color: Color {
        switch self {
        case .gold: return AppColor.accent
        case .silver: return AppColor.info
        case .bronze: return AppColor.accentLight
        case .none: return AppColor.textSoft
        }
    }
}

//
//  JobPost.swift
//  Stajyeri
//
//  `job_posts` tablosu (API_CONTRACT.md §2) + program tipi modeli.
//  Liste ve detay sorguları farklı alanlar seçtiği için alanlar opsiyoneldir.
//

import Foundation

/// Staj programı tipi (constants.json → programTypes).
struct ProgramType: Identifiable, Hashable {
    let value: String
    let label: String
    let shortLabel: String

    var id: String { value }
}

struct JobPost: Codable, Identifiable, Equatable, Hashable {
    let id: String
    var title: String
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
    var createdAt: Date?
    var companyDetails: CompanyDetails?

    // MARK: - Görüntüleme yardımcıları

    var companyName: String? { companyDetails?.companyName }

    var fieldDisplay: String { fieldName ?? "Genel" }

    var programShortLabel: String {
        AppConstants.programType(for: programType)?.shortLabel ?? "Staj Programı"
    }

    var programLabel: String {
        AppConstants.programType(for: programType)?.label ?? "Staj Programı"
    }

    var locationText: String {
        switch (city, district) {
        case let (city?, district?):
            return "\(city) / \(district)"
        case let (city?, nil):
            return city
        case let (nil, district?):
            return district
        default:
            return "Konum belirtilmemiş"
        }
    }

    var quotaText: String {
        guard let quota else { return "Kota belirtilmemiş" }
        return "\(quota) kişilik kontenjan"
    }

    var wageText: String {
        guard let wageInfo, !wageInfo.isEmpty else { return "Ücret bilgisi belirtilmemiş" }
        return wageInfo
    }

    /// Yayınlanma tarihi ("3 gün önce", "Bugün" vb.)
    var createdText: String {
        guard let createdAt else { return "" }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: createdAt, relativeTo: Date())
    }
}

// MARK: - Türkçe arama desteği

extension String {
    /// tr-TR kurallarına göre büyük/küçük harf ve aksan duyarsız arama karşılığı.
    /// "İstanbul" / "istanbul" / "Isparta" / "ısparta" gibi eşleşmeleri doğru yapar.
    var foldedForSearch: String {
        lowered(withTurkish: self)
            .folding(options: [.caseInsensitive, .diacriticInsensitive],
                     locale: Locale(identifier: "tr_TR"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Locale(identifier: "tr_TR") ile küçük harfe çevirme (I → ı, İ → i).
    private func lowered(withTurkish text: String) -> String {
        text.lowercased(with: Locale(identifier: "tr_TR"))
    }

    /// Serbest metin araması: kendisi veya sorgu boşsa true.
    func matches(searchQuery query: String) -> Bool {
        let needle = query.foldedForSearch
        guard !needle.isEmpty else { return true }
        return foldedForSearch.contains(needle)
    }
}
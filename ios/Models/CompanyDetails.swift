//
//  CompanyDetails.swift
//  Stajyeri
//
//  `company_details` tablosu (API_CONTRACT.md §2).
//

import Foundation

struct CompanyDetails: Codable, Equatable, Hashable {
    let id: String?
    var companyName: String?
    var hasMasterTrainer: Bool?
    var logoUrl: String?
    var companyLogoUrl: String?
    var logoColor: String?
    var city: String?
    var district: String?
    var website: String?
    var industrialZone: String?
    var createdAt: Date?

    /// Logo yoksa gösterilecek baş harf.
    var initial: String {
        let name = companyName ?? ""
        guard let first = name.trimmingCharacters(in: .whitespaces).first else {
            return "S"
        }
        return String(first).uppercased(with: Locale(identifier: "tr_TR"))
    }

    /// Logo rengi (hex) → görselde kullanılacak renk.
    var brandHex: String? { logoColor }
}
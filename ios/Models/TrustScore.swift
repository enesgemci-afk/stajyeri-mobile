//
//  TrustScore.swift
//  Stajyeri
//
//  `rpc/get_company_trust_scores` dönüş modeli.
//
//  Kaynak: stajyeri-web/supabase/00_install_all.sql (satır 515)
//    returns table (company_id uuid, trust_score numeric, rating_count bigint, badge text)
//
//  Yine de esnek çözülür; olası şema genişlemeleri uygulamayı kırmaz.
//

import Foundation

struct TrustScore: Decodable, Equatable {

    /// İşletme kimliği (bilinmiyorsa nil).
    let companyId: String?
    /// Güven skoru (0-100 civarı, numerik).
    let trustScore: Double?
    /// Değerlendirme sayısı.
    let ratingCount: Int?
    /// Rozet metni (ör. "Onaylı İşletme").
    let badge: String?

    /// JSON içindeki diğer değerler (anahtar → metin).
    let values: [String: String]

    // MARK: - Esnek çözümleme

    private struct DynamicKey: CodingKey {
        var stringValue: String
        init?(stringValue: String) { self.stringValue = stringValue }
        var intValue: Int? { nil }
        init?(intValue: Int) { nil }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DynamicKey.self)
        var captured: [String: String] = [:]

        for key in container.allKeys {
            if let value = try? container.decode(Double.self, forKey: key) {
                captured[key.stringValue] = TrustScore.format(number: value)
            } else if let value = try? container.decode(Int.self, forKey: key) {
                captured[key.stringValue] = String(value)
            } else if let value = try? container.decode(String.self, forKey: key) {
                if !value.isEmpty { captured[key.stringValue] = value }
            } else if let value = try? container.decode(Bool.self, forKey: key) {
                captured[key.stringValue] = value ? "Evet" : "Hayır"
            }
        }

        // Bilinen kolonlar
        self.companyId = (try? container.decode(String.self, forKey: DynamicKey(stringValue: "company_id")!)) ?? nil
        self.trustScore = (try? container.decode(Double.self, forKey: DynamicKey(stringValue: "trust_score")!)) ?? nil
        self.ratingCount = (try? container.decode(Int.self, forKey: DynamicKey(stringValue: "rating_count")!)) ?? nil
        self.badge = (try? container.decode(String.self, forKey: DynamicKey(stringValue: "badge")!)) ?? nil

        self.values = captured
    }

    private static func format(number: Double) -> String {
        if number.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(number))
        }
        return String(format: "%.1f", number)
    }

    // MARK: - Görüntüleme

    /// Bilinen alan adları için Türkçe etiketler.
    private static let labels: [String: String] = [
        "trust_score": "Güven skoru",
        "rating_count": "Değerlendirme sayısı",
        "badge": "Rozet",
        "company_id": "İşletme",
        "company_name": "İşletme"
    ]

    private static let knownOrder = ["trust_score", "rating_count", "badge", "company_name"]

    /// Ekranda gösterilecek (etiket, değer) satırları.
    var displayRows: [(label: String, value: String)] {
        var rows: [(String, String)] = []
        for key in Self.knownOrder {
            if let value = values[key], !value.isEmpty {
                rows.append((Self.labels[key] ?? key, value))
            }
        }
        for key in values.keys.sorted() where !Self.knownOrder.contains(key) && key != "company_id" {
            if let value = values[key], !value.isEmpty {
                rows.append((Self.labels[key] ?? key.replacingOccurrences(of: "_", with: " ").capitalized, value))
            }
        }
        return rows
    }

    /// Kart üzerinde gösterilecek özet rozet metni.
    /// Örn. "Güven 87 · 12 değerlendirme" veya "Onaylı İşletme"
    var summaryBadge: String? {
        if let badge, !badge.isEmpty { return badge }
        guard let trustScore else { return nil }
        let score = TrustScore.format(number: trustScore)
        if let ratingCount, ratingCount > 0 {
            return "Güven \(score) · \(ratingCount) değerlendirme"
        }
        return "Güven skoru \(score)"
    }

    var isEmpty: Bool { values.isEmpty }
}

/// `rpc/get_company_response_time` dönüşü.
/// Kaynak: 00_install_all.sql (satır 1027) → returns table (avg_hours numeric, sample_count bigint)
///
/// ⚠️ Bu RPC yalnızca **authenticated** rolüne açık (`grant ... to authenticated`).
/// Giriş yapılmamış kullanıcıda çağrı 401/42501 döner — sessizce yoksayılmalıdır.
struct CompanyResponseTime: Decodable, Equatable {
    let avgHours: Double?
    let sampleCount: Int?

    private struct DynamicKey: CodingKey {
        var stringValue: String
        init?(stringValue: String) { self.stringValue = stringValue }
        var intValue: Int? { nil }
        init?(intValue: Int) { nil }
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: DynamicKey.self)
        self.avgHours = (try? c.decode(Double.self, forKey: DynamicKey(stringValue: "avg_hours")!)) ?? nil
        self.sampleCount = (try? c.decode(Int.self, forKey: DynamicKey(stringValue: "sample_count")!)) ?? nil
    }

    /// "Ort. yanıt: 12 saat" gibi kısa metin.
    var summary: String? {
        guard let avgHours, let sampleCount, sampleCount > 0 else { return nil }
        if avgHours < 24 {
            return "Ort. yanıt: \(Int(avgHours.rounded())) saat"
        }
        let days = (avgHours / 24).rounded()
        return "Ort. yanıt: \(Int(days)) gün"
    }
}
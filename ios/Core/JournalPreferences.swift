//
//  JournalPreferences.swift
//  Stajyeri
//
//  Staj Defteri cihaz ayarları — **local-first**.
//
//  Canlı veritabanı gerçeği (2026-12-17): `staj_entries` tablosu **var**
//  (günlük kayıtlar sunucuda), ancak "izin günü" ve "hedef saat" kavramları
//  **yok**. Bu iki ayar cihazda saklanır — favorilerle aynı desen
//  (`FavoriteStore`), kapsam = `application_id`.
//
//  İzin günü: "bu gün çalışmadım" — eksik gün listesinden işaretlenir ve
//  listeden çıkar. Hedef saat: öğrencinin okulundan öğrendiği süre; uygulama
//  kanuni sayı uydurmaz.
//
//  Sözleşme: `shared/JOURNAL_RULES.md` §4.
//

import Foundation

final class JournalPreferences {

    static let shared = JournalPreferences()

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - İzin günleri

    /// İzin günleri (YYYY-MM-DD).
    func excusedDates(scope: String) -> [String] {
        defaults.stringArray(forKey: keyExcused(scope)) ?? []
    }

    /// Bir günü izin günü olarak işaretler / işareti kaldırır.
    func setExcused(_ excused: Bool, date: String, scope: String) {
        var days = excusedDates(scope: scope)
        if excused {
            if !days.contains(date) { days.append(date) }
        } else {
            days.removeAll { $0 == date }
        }
        defaults.set(days, forKey: keyExcused(scope))
    }

    // MARK: - Hedef saat

    /// Hedef saat (nil = belirlenmemiş).
    func targetHours(scope: String) -> Int? {
        let value = defaults.integer(forKey: keyTarget(scope))
        return value > 0 ? value : nil
    }

    /// Hedef saati kaydeder (nil → hedefi siler).
    func setTargetHours(_ hours: Int?, scope: String) {
        if let hours, hours > 0 {
            defaults.set(hours, forKey: keyTarget(scope))
        } else {
            defaults.removeObject(forKey: keyTarget(scope))
        }
    }

    // MARK: - Anahtarlar

    private func keyExcused(_ scope: String) -> String { "journal_excused_\(scope)" }
    private func keyTarget(_ scope: String) -> String { "journal_target_\(scope)" }

    /// Tüm defter ayarlarını (izin günleri + hedef saat) siler — hesap
    /// silme akışında çağrılır (Apple 5.1.1(v)).
    func clearAll() {
        let prefixes = ["journal_excused_", "journal_target_"]
        for key in defaults.dictionaryRepresentation().keys {
            if prefixes.contains(where: { key.hasPrefix($0) }) {
                defaults.removeObject(forKey: key)
            }
        }
    }

    // MARK: - Sınırlar

    /// Geçerli hedef saat aralığı (okul programına göre makul sınır).
    static let minTargetHours = 1
    static let maxTargetHours = 2000
}

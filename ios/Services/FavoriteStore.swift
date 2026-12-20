//
//  FavoriteStore.swift
//  Stajyeri
//
//  Favoriler + iş uyarısı için **cihazda saklama** (local-first).
//
//  Canlı veritabanı gerçeği (2026-12-16): `favorites` ve `job_alerts`
//  tabloları **yok** (PostgREST 404 / PGRST205). Önceki sürüm bu tablolara
//  yazıyordu ve üretimde hata ekranı gösteriyordu. Artık favori ilan id'leri
//  ve iş uyarısı UserDefaults'ta tutulur; ilan detayları yine de canlı
//  `job_posts` tablosundan okunur (API_CONTRACT.md §4.3, §4.6, §8).
//
//  Kapsam (scope): oturumdaki `profiles.id`; giriş yoksa `guest`.
//  Giriş yapıldığında misafir kapsamındaki favoriler otomatik birleştirilir.
//

import Foundation

final class FavoriteStore {

    static let shared = FavoriteStore()

    /// Giriş yapılmamış kullanıcılar için kapsam anahtarı.
    static let guestScope = "guest"

    private let defaults = UserDefaults.standard
    private let queue = DispatchQueue(label: "com.stajyeri.favorite-store")

    private init() {}

    // MARK: - Favoriler

    /// Favori ilan id'leri (en yeni en başta).
    func favoriteJobIds(scope: String) -> [String] {
        queue.sync {
            defaults.stringArray(forKey: keyIds(scope)) ?? []
        }
    }

    /// Favori ekler/çıkarır.
    func setFavorite(scope: String, jobId: String, isFavorite: Bool) {
        queue.sync {
            var ids = defaults.stringArray(forKey: keyIds(scope)) ?? []
            if isFavorite {
                if !ids.contains(jobId) { ids.insert(jobId, at: 0) }
            } else {
                ids.removeAll { $0 == jobId }
            }
            defaults.set(ids, forKey: keyIds(scope))
        }
    }

    /// Tüm favorileri ve iş uyarılarını siler — hesap silme akışında
    /// çağrılır (Apple 5.1.1(v)). Tüm kapsamlar (misafir dahil) temizlenir.
    func clearAll() {
        queue.sync {
            let prefixes = ["fav_ids_", "alert_field_", "alert_city_"]
            for key in defaults.dictionaryRepresentation().keys {
                if prefixes.contains(where: { key.hasPrefix($0) }) {
                    defaults.removeObject(forKey: key)
                }
            }
        }
    }

    // MARK: - İş uyarısı

    /// Kayıtlı iş uyarısı (varsa).
    func alert(scope: String) -> JobAlert? {
        queue.sync {
            let field = defaults.string(forKey: keyAlertField(scope)) ?? ""
            let city = defaults.string(forKey: keyAlertCity(scope)) ?? ""
            if field.isEmpty && city.isEmpty { return nil }
            return JobAlert(studentId: scope,
                            fieldName: field.isEmpty ? nil : field,
                            city: city.isEmpty ? nil : city,
                            createdAt: nil)
        }
    }

    /// İş uyarısını kaydeder (alan/şehir boşsa uyarı kapalı sayılır).
    func saveAlert(scope: String, fieldName: String?, city: String?) {
        queue.sync {
            defaults.set(fieldName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                         forKey: keyAlertField(scope))
            defaults.set(city?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                         forKey: keyAlertCity(scope))
        }
    }

    /// İş uyarısını kaldırır.
    func removeAlert(scope: String) {
        queue.sync {
            defaults.removeObject(forKey: keyAlertField(scope))
            defaults.removeObject(forKey: keyAlertCity(scope))
        }
    }

    // MARK: - Misafir → hesap geçişinde birleştirme

    /// Giriş yapılmadan kaydedilen favorileri ve iş uyarısını, giriş yapılan
    /// hesabın kapsamına taşır.
    func mergeGuestInto(scope: String) {
        guard scope != Self.guestScope else { return }
        queue.sync {
            let guestIds = defaults.stringArray(forKey: keyIds(Self.guestScope)) ?? []
            if !guestIds.isEmpty {
                var ids = defaults.stringArray(forKey: keyIds(scope)) ?? []
                for id in guestIds where !ids.contains(id) { ids.append(id) }
                defaults.set(ids, forKey: keyIds(scope))
                defaults.set([String](), forKey: keyIds(Self.guestScope))
            }

            let guestField = defaults.string(forKey: keyAlertField(Self.guestScope)) ?? ""
            let guestCity = defaults.string(forKey: keyAlertCity(Self.guestScope)) ?? ""
            let hasScopeAlert = !(defaults.string(forKey: keyAlertField(scope)) ?? "").isEmpty
                || !(defaults.string(forKey: keyAlertCity(scope)) ?? "").isEmpty
            if (!guestField.isEmpty || !guestCity.isEmpty) && !hasScopeAlert {
                defaults.set(guestField, forKey: keyAlertField(scope))
                defaults.set(guestCity, forKey: keyAlertCity(scope))
                defaults.removeObject(forKey: keyAlertField(Self.guestScope))
                defaults.removeObject(forKey: keyAlertCity(Self.guestScope))
            }
        }
    }

    // MARK: - Anahtarlar

    private func keyIds(_ scope: String) -> String { "fav_ids_\(scope)" }
    private func keyAlertField(_ scope: String) -> String { "alert_field_\(scope)" }
    private func keyAlertCity(_ scope: String) -> String { "alert_city_\(scope)" }
}

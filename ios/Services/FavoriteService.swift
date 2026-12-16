//
//  FavoriteService.swift
//  Stajyeri
//
//  Favoriler + iş uyarısı — **local-first** (API_CONTRACT.md §4.3, §4.6, §8).
//
//  Canlı veritabanı gerçeği (2026-12-16): `favorites` ve `job_alerts`
//  tabloları **yok** (PostgREST 404 / PGRST205). Önceki sürüm bu tablolara
//  yazıyordu ve üretimde hata ekranı gösteriyordu. Artık:
//    - favori ilan id'leri ve iş uyarısı **cihazda** saklanır
//      (`FavoriteStore` → UserDefaults),
//    - ilan detayleri yine de canlı `job_posts` tablosundan okunur.
//
//  Böylece özellik hem çevrimiçi hem çevrimdışı çalışır ve sessizce bozulmaz.
//

import Foundation

final class FavoriteService {

    private let client = SupabaseClient.shared
    private let store = FavoriteStore.shared

    // MARK: - Favoriler

    /// Favori ilan id'leri (cihazda saklanır).
    func fetchFavoriteJobIds(scope: String) async throws -> [String] {
        store.mergeGuestInto(scope: scope)
        return store.favoriteJobIds(scope: scope)
    }

    /// Favori ilanların tam listesi (§4.6) — detaylar `job_posts`'tan okunur.
    func fetchFavoriteJobs(scope: String) async throws -> [JobPost] {
        let ids = try await fetchFavoriteJobIds(scope: scope)
        guard !ids.isEmpty else { return [] }

        let query = [
            URLQueryItem(name: "id", value: "in.(\(ids.joined(separator: ",")))"),
            URLQueryItem(name: "is_active", value: "eq.true"),
            URLQueryItem(name: "select", value: JobService.listSelect),
            URLQueryItem(name: "order", value: "created_at.desc")
        ]
        return try await client.fetch([JobPost].self, .table("job_posts", query: query))
    }

    /// Favoriye ekler (cihazda saklanır).
    func addFavorite(scope: String, jobId: String) async throws {
        store.mergeGuestInto(scope: scope)
        store.setFavorite(scope: scope, jobId: jobId, isFavorite: true)
    }

    /// Favoriden çıkarır (cihazda saklanır).
    func removeFavorite(scope: String, jobId: String) async throws {
        store.setFavorite(scope: scope, jobId: jobId, isFavorite: false)
    }

    // MARK: - İş uyarısı

    /// Kayıtlı iş uyarısı (cihazda saklanır).
    func fetchAlert(scope: String) async throws -> JobAlert? {
        store.mergeGuestInto(scope: scope)
        return store.alert(scope: scope)
    }

    /// İş uyarısını kaydeder (alan/şehir boşsa uyarı kaldırılır).
    @discardableResult
    func saveAlert(scope: String, fieldName: String?, city: String?) async throws -> JobAlert? {
        let field = fieldName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let selectedCity = city?.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedField = (field?.isEmpty ?? true) ? nil : field
        let resolvedCity = (selectedCity?.isEmpty ?? true) ? nil : selectedCity

        store.mergeGuestInto(scope: scope)
        guard resolvedField != nil || resolvedCity != nil else {
            store.removeAlert(scope: scope)
            return nil
        }
        store.saveAlert(scope: scope, fieldName: resolvedField, city: resolvedCity)
        return store.alert(scope: scope)
    }

    /// İş uyarısını kaldırır.
    func deleteAlert(scope: String) async throws {
        store.removeAlert(scope: scope)
    }
}

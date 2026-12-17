//
//  FavoritesViewModel.swift
//  Stajyeri
//
//  Favorilerim + iş uyarısı (job_alerts) + son 30 günün eşleşen ilanları.
//  API_CONTRACT.md §4.6.
//

import Foundation
import Combine

@MainActor
final class FavoritesViewModel: ObservableObject {

    @Published private(set) var favoriteJobs: [JobPost] = []
    @Published private(set) var matchingJobs: [JobPost] = []
    @Published private(set) var loadState: Loadable<[JobPost]> = .idle

    /// Gerçek başvuru sayıları (API_CONTRACT §4.1.1) — kartlardaki sosyal kanıt.
    @Published private(set) var applicantCounts: [String: Int] = [:]

    // MARK: - İş uyarısı

    @Published var alertFieldName = ""
    @Published var alertCity = ""
    @Published var isSavingAlert = false
    @Published var alertMessage: String?

    private let favoriteService = FavoriteService()
    private let jobService = JobService()

    var hasJobAlert: Bool {
        !alertFieldName.isEmpty || !alertCity.isEmpty
    }

    /// Belirli bir ilanın gerçek başvuru sayısı (0 ise gösterilmez).
    func applicantCount(for jobId: String) -> Int? {
        applicantCounts[jobId]
    }

    // MARK: - Yükleme

    func loadIfNeeded() async {
        if case .idle = loadState {
            await load()
        }
    }

    func load() async {
        loadState = .loading

        // Favoriler ve iş uyarısı cihazda saklanır (canlı DB'de tablolar yok).
        let scope = SessionManager.shared.favoritesScope

        do {
            let favorites = try await favoriteService.fetchFavoriteJobs(scope: scope)
            favoriteJobs = favorites

            if let alert = try await favoriteService.fetchAlert(scope: scope) {
                alertFieldName = alert.fieldName ?? ""
                alertCity = alert.city ?? ""
                matchingJobs = (try? await jobService.fetchRecentJobs(
                    lastDays: 30,
                    fieldName: alert.fieldName,
                    city: alert.city,
                    limit: 9
                )) ?? []
            } else {
                alertFieldName = ""
                alertCity = ""
                matchingJobs = []
            }

            loadState = .loaded(favorites)

            // Gerçek başvuru sayıları — tek toplu istek (başarısız olursa boş kalır).
            let ids = Set((favorites + matchingJobs).map { $0.id })
            applicantCounts = (try? await jobService.fetchApplicantCounts(
                jobIds: Array(ids)
            )) ?? [:]
        } catch {
            loadState = .failed(JobListViewModel.message(for: error))
        }
    }

    // MARK: - Favori silme

    func removeFavorite(_ job: JobPost) async {
        let scope = SessionManager.shared.favoritesScope
        do {
            try await favoriteService.removeFavorite(scope: scope, jobId: job.id)
            favoriteJobs.removeAll { $0.id == job.id }
            loadState = .loaded(favoriteJobs)
        } catch {
            alertMessage = JobListViewModel.message(for: error)
        }
    }

    // MARK: - İş uyarısı kaydetme

    func saveAlert() async {
        let scope = SessionManager.shared.favoritesScope

        isSavingAlert = true
        defer { isSavingAlert = false }

        do {
            let field = alertFieldName.isEmpty ? nil : alertFieldName
            let city = alertCity.isEmpty ? nil : alertCity
            _ = try await favoriteService.saveAlert(scope: scope,
                                                    fieldName: field,
                                                    city: city)
            alertMessage = (field != nil || city != nil)
                ? "İş uyarın kaydedildi. Yeni ilanlarda haber vereceğiz."
                : "İş uyarın kapatıldı."

            matchingJobs = (try? await jobService.fetchRecentJobs(
                lastDays: 30,
                fieldName: field,
                city: city,
                limit: 9
            )) ?? []
        } catch {
            alertMessage = JobListViewModel.message(for: error)
        }
    }
}
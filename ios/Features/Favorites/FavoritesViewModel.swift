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

    // MARK: - Yükleme

    func loadIfNeeded() async {
        if case .idle = loadState {
            await load()
        }
    }

    func load() async {
        loadState = .loading

        guard let studentId = SessionManager.shared.studentProfileId else {
            // Henüz student_profiles yoksa favori/uyarı da yoktur.
            favoriteJobs = []
            matchingJobs = []
            loadState = .loaded([])
            return
        }

        do {
            let favorites = try await favoriteService.fetchFavoriteJobs(studentId: studentId)
            favoriteJobs = favorites

            if let alert = try await favoriteService.fetchAlert(studentId: studentId) {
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
        } catch {
            loadState = .failed(JobListViewModel.message(for: error))
        }
    }

    // MARK: - Favori silme

    func removeFavorite(_ job: JobPost) async {
        guard let studentId = SessionManager.shared.studentProfileId else { return }
        do {
            try await favoriteService.removeFavorite(studentId: studentId, jobId: job.id)
            favoriteJobs.removeAll { $0.id == job.id }
            loadState = .loaded(favoriteJobs)
        } catch {
            alertMessage = JobListViewModel.message(for: error)
        }
    }

    // MARK: - İş uyarısı kaydetme

    func saveAlert() async {
        guard let studentId = SessionManager.shared.studentProfileId else {
            alertMessage = ErrorTexts.loginRequired
            return
        }

        isSavingAlert = true
        defer { isSavingAlert = false }

        do {
            let field = alertFieldName.isEmpty ? nil : alertFieldName
            let city = alertCity.isEmpty ? nil : alertCity
            _ = try await favoriteService.saveAlert(studentId: studentId,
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
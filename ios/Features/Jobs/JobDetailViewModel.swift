//
//  JobDetailViewModel.swift
//  Stajyeri
//
//  İlan detayı: güven skoru (RPC), benzer ilanlar (§4.2), favori (§4.3).
//

import Foundation
import Combine

@MainActor
final class JobDetailViewModel: ObservableObject {

    let job: JobPost

    /// Tam detay (liste sorguları kısmi alanlar döndürebilir).
    @Published private(set) var detail: JobPost

    @Published private(set) var trustScores: [TrustScore] = []
    /// rpc/get_company_response_time — yanıt hızı rozeti (§3, §4.2)
    @Published private(set) var responseTime: [CompanyResponseTime] = []
    /// Staj Kalite Puanı boyut dökümü — yalnızca üye erişimine açık (RLS).
    @Published private(set) var qualityBreakdown: QualityBreakdown?
    @Published private(set) var similarJobs: [JobPost] = []
    @Published private(set) var isFavorite = false
    @Published private(set) var isFavoriteLoading = false
    @Published var errorMessage: String?
    @Published var showApply = false
    @Published private(set) var isLoading = false

    private let jobService = JobService()
    private let favoriteService = FavoriteService()
    private let authService = AuthService()
    private let ratingService = TrainerRatingService()

    init(job: JobPost) {
        self.job = job
        self.detail = job
    }

    // MARK: - Yükleme

    func load() async {
        isLoading = true
        defer { isLoading = false }

        // Tam detay (§4.2)
        if let full = try? await jobService.fetchJob(id: job.id) {
            detail = full
        }

        // Güven skoru (rpc/get_company_trust_scores) + yanıt hızı (rpc/get_company_response_time)
        if let companyId = detail.companyDetails?.id, !companyId.isEmpty {
            trustScores = (try? await jobService.fetchTrustScores(companyId: companyId)) ?? []
            responseTime = (try? await jobService.fetchCompanyResponseTime(companyId: companyId)) ?? []

            // Boyut dökümü yalnızca üye erişimine açıktır (RLS anon'a kapalı).
            if SessionManager.shared.userId != nil,
               let rows = try? await ratingService.fetchCompanyRatings(companyId: companyId) {
                let breakdown = QualityBreakdown(rows: rows)
                qualityBreakdown = breakdown.hasData ? breakdown : nil
            }
        }

        // Benzer ilanlar (§4.2)
        similarJobs = (try? await jobService.fetchSimilarJobs(to: detail)) ?? []

        // Favori durumu
        await refreshFavoriteState()
    }

    func refreshFavoriteState() async {
        guard let studentId = SessionManager.shared.studentProfileId,
              let favoriteIds = try? await favoriteService.fetchFavoriteJobIds(studentId: studentId) else {
            isFavorite = false
            return
        }
        isFavorite = favoriteIds.contains(job.id)
    }

    // MARK: - Favori (§4.3)

    func toggleFavorite() async {
        errorMessage = nil
        isFavoriteLoading = true
        defer { isFavoriteLoading = false }

        guard let studentId = await ensureStudentId() else {
            errorMessage = ErrorTexts.loginRequired
            return
        }

        do {
            if isFavorite {
                try await favoriteService.removeFavorite(studentId: studentId, jobId: job.id)
                isFavorite = false
            } else {
                try await favoriteService.addFavorite(studentId: studentId, jobId: job.id)
                isFavorite = true
            }
        } catch {
            errorMessage = JobListViewModel.message(for: error)
        }
    }

    /// Favoriler için student_profiles kaydını garantiler.
    private func ensureStudentId() async -> String? {
        if let existing = SessionManager.shared.studentProfileId {
            return existing
        }
        guard let userId = SessionManager.shared.userId else {
            return nil
        }
        let created = try? await authService.ensureStudentProfile(profileId: userId,
                                                                  fieldName: nil,
                                                                  educationLevel: nil,
                                                                  schoolName: nil)
        await SessionManager.shared.reload()
        return created?.id ?? SessionManager.shared.studentProfileId
    }

    /// Yanıt hızı rozeti değeri (rpc/get_company_response_time).
    /// RPC yalnızca authenticated'a açık olduğundan giriş yapılmamışken nil döner — rozet gizlenir.
    var responseTimeText: String? {
        responseTime.first?.summary
    }
}
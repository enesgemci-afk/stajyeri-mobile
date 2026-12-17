//
//  HomeViewModel.swift
//  Stajyeri
//
//  Ana Sayfa: öne çıkan ilanlar (son 6) + hızlı araçlar.
//

import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {

    /// Öne çıkan ilanlar (son 6 — created_at.desc sırasının ilk 6'sı).
    @Published private(set) var featuredJobs: [JobPost] = []
    @Published private(set) var loadState: Loadable<[JobPost]> = .idle

    /// Gerçek başvuru sayıları (API_CONTRACT §4.1.1) — kartlardaki sosyal kanıt.
    /// Sabit metin havuzu **kullanılmaz**; sayı 0 ise kartta gösterilmez.
    @Published private(set) var applicantCounts: [String: Int] = [:]

    private let jobService = JobService()

    var isLoading: Bool { loadState.isLoading }

    /// Belirli bir ilanın gerçek başvuru sayısı (0 ise gösterilmez).
    func applicantCount(for jobId: String) -> Int? {
        applicantCounts[jobId]
    }

    func loadIfNeeded() async {
        if case .idle = loadState {
            await load()
        }
    }

    func load() async {
        loadState = .loading
        do {
            let jobs = try await jobService.fetchJobs()
            featuredJobs = Array(jobs.prefix(6))
            // NOT: loadState TÜM aktif ilanları tutar (sadece 6 değil) —
            // ana sayfadaki meslek karuseli alan bazlı ilan sayısını
            // buradan hesaplar (istemci tarafı, ekstra ağ isteği yok).
            // "Öne Çıkan İlanlar" bölümü kendi içinde prefix(3) uygular.
            loadState = .loaded(jobs)

            // Gerçek başvuru sayıları — tek toplu istek (başarısız olursa boş kalır).
            applicantCounts = (try? await jobService.fetchApplicantCounts(
                jobIds: jobs.map { $0.id }
            )) ?? [:]
        } catch {
            loadState = .failed(JobListViewModel.message(for: error))
        }
    }
}
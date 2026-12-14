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

    private let jobService = JobService()

    var isLoading: Bool { loadState.isLoading }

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
        } catch {
            loadState = .failed(JobListViewModel.message(for: error))
        }
    }
}
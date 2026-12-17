//
//  JobListViewModel.swift
//  Stajyeri
//
//  İlan listesi + istemci tarafı filtreleme (API_CONTRACT.md §4.1).
//

import Foundation
import Combine

@MainActor
final class JobListViewModel: ObservableObject {

    /// Tüm ilanlar (tek seferde çekilir).
    @Published private(set) var allJobs: [JobPost] = []
    /// Filtre durumu.
    @Published var filter = JobFilter()
    /// Yükleme durumu (loading / empty / error).
    @Published private(set) var loadState: Loadable<[JobPost]> = .idle
    /// Filtre sheet'i görünürlüğü.
    @Published var showFilterSheet = false

    /// Gerçek başvuru sayıları (API_CONTRACT §4.1.1) — kartlardaki sosyal kanıt.
    /// Hata/boş yanıt → boş harita; kart sayı satırı gösterilmez.
    @Published private(set) var applicantCounts: [String: Int] = [:]

    private let jobService = JobService()

    /// Belirli bir ilanın gerçek başvuru sayısı (0 ise gösterilmez).
    func applicantCount(for jobId: String) -> Int? {
        applicantCounts[jobId]
    }

    /// Filtrelenmiş + sıralanmış ilanlar.
    var filteredJobs: [JobPost] {
        filter.apply(to: allJobs)
    }

    /// Seçili şehre göre dinamik ilçe listesi.
    var districtOptions: [String] {
        JobFilter.districts(for: filter.city, in: allJobs)
    }

    var isLoading: Bool { loadState.isLoading }

    // MARK: - Yükleme

    func loadIfNeeded() async {
        if case .idle = loadState {
            await load()
        }
    }

    func load() async {
        loadState = .loading
        do {
            let jobs = try await jobService.fetchJobs()
            allJobs = jobs
            loadState = .loaded(jobs)
            // Gerçek başvuru sayıları — tek toplu istek (başarısız olursa boş kalır).
            applicantCounts = (try? await jobService.fetchApplicantCounts(
                jobIds: jobs.map { $0.id }
            )) ?? [:]
        } catch {
            loadState = .failed(Self.message(for: error))
        }
    }

    // MARK: - Filtre işlemleri

    func clearFilters() {
        filter.reset()
    }

    func toggleField(_ field: String) {
        if filter.selectedFields.contains(field) {
            filter.selectedFields.remove(field)
        } else {
            filter.selectedFields.insert(field)
        }
    }

    func selectCity(_ city: String?) {
        filter.city = city
        // Şehir değişince ilçe sıfırlanır (dinamik liste).
        filter.district = nil
    }

    static func message(for error: Error) -> String {
        if let appError = error as? AppError {
            return appError.localizedDescription
        }
        return ErrorTexts.general
    }
}
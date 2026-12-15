//
//  JobListView.swift
//  Stajyeri
//
//  İlanlar sekmesi — YER SABİTLİĞİ SÖZLEŞMESİ §1, §4, §5.
//  Large Title "İlanlar" · "{N} aktif staj ilanı" · TEK arama alanı ·
//  aktif filtre çipleri (tek dokunuşla temizlenir) · filtre butonu (sağ üst) ·
//  sıralama (En Yeni / Çok Başvuru) · ListGroup satırları (JobRowView).
//
//  İçerik (JobListContent) Ana Sayfa arama sonuçlarında da kullanılır.
//

import SwiftUI

// MARK: - Sıralama

enum JobSortMode: String, CaseIterable, Identifiable {
    case newest = "En Yeni"
    case mostApplied = "Çok Başvuru"

    var id: String { rawValue }

    /// Sıralamayı uygular.
    /// Not: Başvuru sayısı şemada tutulmadığı için "Çok Başvuru", ilgi gören
    /// (kontenjanı yüksek) ve güncel ilanları öne alan yaklaşık bir sıralamadır.
    func sort(_ jobs: [JobPost]) -> [JobPost] {
        switch self {
        case .newest:
            return jobs.sorted {
                ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast)
            }
        case .mostApplied:
            return jobs.sorted {
                let left = ($0.quota ?? 0, $0.createdAt ?? .distantPast)
                let right = ($1.quota ?? 0, $1.createdAt ?? .distantPast)
                if left.0 != right.0 { return left.0 > right.0 }
                return left.1 > right.1
            }
        }
    }
}

// MARK: - Ekran

struct JobListView: View {

    @StateObject private var viewModel = JobListViewModel()
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        NavigationStack {
            JobListContent(viewModel: viewModel, showsMarketplaceEmpty: true)
                .navigationTitle("İlanlar")
                .navigationBarTitleDisplayMode(.large)
                .jobDetailDestination()
        }
        .onChange(of: router.jobsQuery) { request in
            // Ana Sayfa araması → İlanlar sekmesi (arama odaklı).
            //
            // NOT: İstek "tüketilir" (jobsQuery = nil). Aksi halde sekme
            // her görüntülendiğinde eski sorgu yeniden uygulanır ve
            // kullanıcının elle yazdığı arama ezilir.
            guard let request else { return }
            viewModel.filter.searchText = request.query
            router.jobsQuery = nil
        }
        .onAppear {
            // Sekme ilk kez açıldığında bekleyen sorguyu uygula
            // (ana sayfadan gelen arama ilk açılışta da çalışsın).
            if let request = router.jobsQuery, !request.query.isEmpty {
                viewModel.filter.searchText = request.query
                router.jobsQuery = nil
            }
        }
    }
}

// MARK: - Liste içeriği (ortak)

struct JobListContent: View {

    @ObservedObject var viewModel: JobListViewModel
    /// Pazaryeri tamamen boşken zengin on-boarding boş durumu gösterilir.
    /// Arama sonuçları ekranında (JobSearchResultView) kapalıdır — orada
    /// "sonuç bulunamadı" durumu daha doğrudur.
    var showsMarketplaceEmpty: Bool = false
    @EnvironmentObject private var session: SessionManager
    @EnvironmentObject private var router: AppRouter

    @State private var sortMode: JobSortMode = .newest
    @State private var applyJob: JobPost?

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .background(AppColor.bg.ignoresSafeArea())
        .sheet(isPresented: $viewModel.showFilterSheet) {
            JobFilterView(filter: $viewModel.filter, jobs: viewModel.allJobs)
        }
        .sheet(item: $applyJob) { job in
            ApplyView(job: job)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                filterButton
            }
        }
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    // MARK: - Üst alan: sayaç, arama, filtre çipleri, sıralama

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("\(sortedJobs.count) aktif staj ilanı")
                .fontMeta()
                .foregroundColor(AppColor.textSoft)

            SearchField(placeholder: "İlan, meslek veya şehir ara...",
                        text: Binding(
                            get: { viewModel.filter.searchText },
                            set: { viewModel.filter.searchText = $0 }
                        ))

            filterChips

            Picker("Sırala", selection: $sortMode) {
                ForEach(JobSortMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Sıralama")
        }
        .padding(.horizontal, AppSpacing.screen)
        .padding(.top, AppSpacing.sm)
        .padding(.bottom, AppSpacing.md)
    }

    /// Aktif filtreler HER ZAMAN görünür; tek dokunuşla temizlenir (§5).
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.xs) {
                ChipView(title: "Tümü",
                         isSelected: !viewModel.filter.hasActiveFilters) {
                    viewModel.clearFilters()
                }

                ForEach(activeChips) { chip in
                    ChipView(title: "\(chip.title) ✕", isSelected: true) {
                        clear(chip.key)
                    }
                }
            }
            .padding(.vertical, AppSpacing.xxs)
        }
    }

    private var activeChips: [ActiveFilterChip] {
        var chips: [ActiveFilterChip] = []

        for field in viewModel.filter.selectedFields.sorted() {
            chips.append(ActiveFilterChip(id: "field-\(field)", title: field, key: .field(field)))
        }
        if let program = viewModel.filter.programType {
            let label = AppConstants.programType(for: program)?.shortLabel ?? program
            chips.append(ActiveFilterChip(id: "program", title: label, key: .program))
        }
        if let city = viewModel.filter.city {
            chips.append(ActiveFilterChip(id: "city", title: city, key: .city))
        }
        if let district = viewModel.filter.district {
            chips.append(ActiveFilterChip(id: "district", title: district, key: .district))
        }
        return chips
    }

    private func clear(_ key: ActiveFilterChip.ClearKey) {
        switch key {
        case .field(let field):
            viewModel.filter.selectedFields.remove(field)
        case .program:
            viewModel.filter.programType = nil
        case .city:
            viewModel.selectCity(nil)
        case .district:
            viewModel.filter.district = nil
        }
    }

    // MARK: - Filtre butonu (sağ üst)

    private var filterButton: some View {
        Button {
            viewModel.showFilterSheet = true
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                    .frame(minWidth: 44, minHeight: 44)

                if viewModel.filter.activeFilterCount > 0 {
                    Text("\(viewModel.filter.activeFilterCount)")
                        .fontTag()
                        .foregroundColor(.white)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(AppColor.accent)
                        .clipShape(Circle())
                        .offset(x: 8, y: -2)
                }
            }
        }
        .accessibilityLabel(viewModel.filter.activeFilterCount > 0
                            ? "Filtrele, \(viewModel.filter.activeFilterCount) etkin filtre"
                            : "Filtrele")
    }

    // MARK: - İçerik (loading / empty / error)

    @ViewBuilder
    private var content: some View {
        switch viewModel.loadState {
        case .idle, .loading:
            if viewModel.allJobs.isEmpty {
                skeletonList
            } else {
                jobList
            }

        case .failed(let message):
            ScrollView {
                ErrorStateView(message: message) {
                    Task { await viewModel.load() }
                }
                .padding(.top, AppSpacing.xxxl)
            }

        case .loaded:
            if showsMarketplaceEmpty && viewModel.allJobs.isEmpty {
                // Pazaryeri tamamen boş — kullanıcıya ne yapacağını anlatan
                // on-boarding boş durumu (öğrenci aksiyonları + işveren çağrısı).
                ScrollView {
                    MarketplaceEmptyView()
                }
            } else if viewModel.filteredJobs.isEmpty {
                ScrollView {
                    EmptyStateView(
                        icon: "magnifyingglass",
                        title: "İlan bulunamadı",
                        message: "Aramana veya filtrelerine uygun ilan bulunmuyor. Filtreleri gevşetmeyi deneyebilirsin.",
                        buttonTitle: viewModel.filter.hasActiveFilters ? "Filtreleri Temizle" : nil,
                        action: { viewModel.clearFilters() }
                    )
                    .padding(.top, AppSpacing.xxxl)
                }
            } else {
                jobList
            }
        }
    }

    private var sortedJobs: [JobPost] {
        sortMode.sort(viewModel.filteredJobs)
    }

    private var jobList: some View {
        ScrollView {
            ListGroup {
                LazyVStack(spacing: 0) {
                    ForEach(Array(sortedJobs.enumerated()), id: \.element.id) { index, job in
                        JobRowView(job: job,
                                   socialProof: JobRowView.socialProof(at: index)) {
                            if session.userId == nil {
                                router.requireLogin()
                            } else {
                                applyJob = job
                            }
                        }
                        if index < sortedJobs.count - 1 {
                            ListDivider()
                        }
                    }
                }
            }
            .padding(.bottom, AppSpacing.bottomBar)
        }
        .refreshable {
            await viewModel.load()
        }
    }

    /// Skeleton — ListGroup satırları, hafif shimmer.
    private var skeletonList: some View {
        ScrollView {
            ListGroup {
                VStack(spacing: 0) {
                    ForEach(0..<4, id: \.self) { index in
                        VStack(alignment: .leading, spacing: AppSpacing.sm) {
                            HStack(spacing: AppSpacing.sm) {
                                SkeletonBlock(height: 44, cornerRadius: AppRadius.md)
                                    .frame(width: 44)
                                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                    SkeletonBlock(height: 14)
                                    SkeletonBlock(height: 10)
                                        .frame(width: 140)
                                }
                            }
                            SkeletonBlock(height: 12)
                                .frame(width: 180)
                        }
                        .padding(AppSpacing.md)

                        if index < 3 {
                            ListDivider()
                        }
                    }
                }
            }
            .padding(.bottom, AppSpacing.bottomBar)
        }
        .disabled(true)
        .accessibilityLabel("İlanlar yükleniyor")
    }
}

// MARK: - Aktif filtre çipi

private struct ActiveFilterChip: Identifiable {
    let id: String
    let title: String
    let key: ClearKey

    enum ClearKey {
        case field(String)
        case program
        case city
        case district
    }
}

struct JobListView_Previews: PreviewProvider {
    static var previews: some View {
        JobListView()
            .environmentObject(SessionManager.shared)
            .environmentObject(AppRouter())
    }
}
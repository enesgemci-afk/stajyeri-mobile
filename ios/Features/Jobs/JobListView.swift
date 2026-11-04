//
//  JobListView.swift
//  Stajyeri
//
//  İlanlar sekmesi: liste + filtre sheet'i + boş/yükleme/hata durumları.
//  İçerik (JobListContent) Ana Sayfa'daki arama sonuçlarında da kullanılır.
//

import SwiftUI

struct JobListView: View {

    @StateObject private var viewModel = JobListViewModel()

    var body: some View {
        NavigationStack {
            JobListContent(viewModel: viewModel)
                .navigationTitle("İlanlar")
                .jobDetailDestination()
        }
    }
}

// MARK: - Liste içeriği (ortak)

struct JobListContent: View {

    @ObservedObject var viewModel: JobListViewModel

    var body: some View {
        VStack(spacing: 0) {
            searchBar
            content
        }
        .background(AppColor.bg.ignoresSafeArea())
        .sheet(isPresented: $viewModel.showFilterSheet) {
            JobFilterView(filter: $viewModel.filter, jobs: viewModel.allJobs)
        }
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    // MARK: - Arama + filtre çubuğu

    private var searchBar: some View {
        VStack(spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.md) {
                SearchField(placeholder: "İlan, meslek veya şehir ara...",
                            text: Binding(
                                get: { viewModel.filter.searchText },
                                set: { viewModel.filter.searchText = $0 }
                            ))

                Button {
                    viewModel.showFilterSheet = true
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(AppColor.primary)
                            .frame(width: 48, height: 48)
                            .background(AppColor.primarySoft)
                            .cornerRadius(AppRadius.md)

                        if viewModel.filter.activeFilterCount > 0 {
                            Text("\(viewModel.filter.activeFilterCount)")
                                .fontBadge()
                                .foregroundColor(.white)
                                .frame(minWidth: 18, minHeight: 18)
                                .background(AppColor.accent)
                                .clipShape(Circle())
                                .offset(x: 6, y: -4)
                        }
                    }
                }
                .accessibilityLabel("Filtrele")
            }

            if case .loaded = viewModel.loadState {
                HStack {
                    Text("\(viewModel.filteredJobs.count) ilan listeleniyor")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                    Spacer()
                    if viewModel.filter.hasActiveFilters {
                        Button("Filtreleri Temizle") {
                            viewModel.clearFilters()
                        }
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                        .frame(minHeight: 44)
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.screen)
        .padding(.top, AppSpacing.sm)
        .padding(.bottom, AppSpacing.md)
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
            if viewModel.filteredJobs.isEmpty {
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

    private var jobList: some View {
        ScrollView {
            LazyVStack(spacing: AppSpacing.md) {
                ForEach(viewModel.filteredJobs) { job in
                    NavigationLink(value: job) {
                        JobCardView(job: job)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .refreshable {
            await viewModel.load()
        }
    }

    /// Skeleton — #E2E8F0 bloklar, 12 radius, hafif shimmer.
    private var skeletonList: some View {
        ScrollView {
            LazyVStack(spacing: AppSpacing.md) {
                ForEach(0..<6, id: \.self) { _ in
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        HStack(spacing: AppSpacing.md) {
                            SkeletonBlock(height: 44, cornerRadius: AppRadius.md)
                                .frame(width: 44)
                            VStack(alignment: .leading, spacing: 8) {
                                SkeletonBlock(height: 14)
                                SkeletonBlock(height: 10)
                                    .frame(width: 120)
                            }
                        }
                        SkeletonBlock(height: 12)
                        SkeletonBlock(height: 12)
                            .frame(width: 180)
                    }
                    .padding(AppSpacing.lg)
                    .background(AppColor.surface)
                    .cornerRadius(AppRadius.lg)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                            .stroke(AppColor.border, lineWidth: 1)
                    )
                }
            }
            .padding(.horizontal, AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .disabled(true)
        .accessibilityLabel("İlanlar yükleniyor")
    }
}

struct JobListView_Previews: PreviewProvider {
    static var previews: some View {
        JobListView()
            .environmentObject(SessionManager.shared)
    }
}
//
//  FavoritesView.swift
//  Stajyeri
//
//  Favorilerim: favori ilanlar + iş uyarısı + son 30 günün eşleşen ilanları.
//

import SwiftUI

struct FavoritesView: View {

    @StateObject private var viewModel = FavoritesViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                    favoritesSection
                    jobAlertSection
                    matchingSection
                }
                .padding(AppSpacing.screen)
                .padding(.bottom, AppSpacing.xxxl)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle("Favorilerim")
            .jobDetailDestination()
            .task {
                await viewModel.loadIfNeeded()
            }
            .alert("Bilgi", isPresented: Binding(
                get: { viewModel.alertMessage != nil },
                set: { if !$0 { viewModel.alertMessage = nil } }
            )) {
                Button("Tamam", role: .cancel) { viewModel.alertMessage = nil }
            } message: {
                Text(viewModel.alertMessage ?? "")
            }
        }
    }

    // MARK: - Favori ilanlar

    private var favoritesSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader(title: "Favori İlanlarım")

            switch viewModel.loadState {
            case .idle, .loading:
                VStack(spacing: AppSpacing.md) {
                    ForEach(0..<2, id: \.self) { _ in
                        SkeletonBlock(height: 110, cornerRadius: AppRadius.lg)
                    }
                }

            case .failed(let message):
                ErrorStateView(message: message) {
                    Task { await viewModel.load() }
                }

            case .loaded(let jobs):
                if jobs.isEmpty {
                    EmptyStateView(
                        icon: "heart",
                        title: "Henüz favorin yok",
                        message: "Beğendiğin ilanları kalp simgesiyle favorilerine ekle; buradan kolayca takip et."
                    )
                } else {
                    VStack(spacing: AppSpacing.md) {
                        ForEach(jobs) { job in
                            NavigationLink(value: job) {
                                JobCardView(job: job)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) {
                                    Task { await viewModel.removeFavorite(job) }
                                } label: {
                                    Label("Favorilerden çıkar", systemImage: "heart.slash")
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - İş uyarısı

    private var jobAlertSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader(title: "İş Uyarısı")

            CardView(padding: AppSpacing.xl) {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    Text("İlgilendiğin meslek alanı ve şehri seç; sana uygun yeni ilanlar eklendiğinde haber verelim.")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)

                    FieldPickerField(label: "Meslek Alanı",
                                     selection: $viewModel.alertFieldName,
                                     placeholder: "Tüm alanlar")

                    AppPickerField(label: "Şehir",
                                   options: AppConstants.turkeyCities,
                                   selection: $viewModel.alertCity,
                                   placeholder: "Tüm Türkiye")

                    PrimaryButton(title: "Uyarıyı Kaydet",
                                  isLoading: viewModel.isSavingAlert) {
                        Task { await viewModel.saveAlert() }
                    }

                    if viewModel.hasJobAlert {
                        HStack(spacing: AppSpacing.sm) {
                            Image(systemName: "bell.badge")
                                .foregroundColor(AppColor.accent)
                            Text("Uyarı aktif: \(alertSummary)")
                                .fontMeta()
                                .foregroundColor(AppColor.textMuted)
                        }
                    }
                }
            }
        }
    }

    private var alertSummary: String {
        var parts: [String] = []
        if !viewModel.alertFieldName.isEmpty { parts.append(viewModel.alertFieldName) }
        if !viewModel.alertCity.isEmpty { parts.append(viewModel.alertCity) }
        return parts.isEmpty ? "Tüm ilanlar" : parts.joined(separator: " • ")
    }

    // MARK: - Son 30 günün eşleşen ilanları

    private var matchingSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader(title: "Sana Uygun Son İlanlar")

            if !viewModel.hasJobAlert {
                Text("İş uyarısı oluşturduğunda son 30 günün eşleşen ilanları burada listelenir.")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            } else if viewModel.matchingJobs.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "Eşleşen yeni ilan yok",
                    message: "Son 30 günde uyarı kriterlerine uyan yeni ilan eklenmedi."
                )
            } else {
                VStack(spacing: AppSpacing.md) {
                    ForEach(viewModel.matchingJobs) { job in
                        NavigationLink(value: job) {
                            JobCardView(job: job)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct FavoritesView_Previews: PreviewProvider {
    static var previews: some View {
        FavoritesView()
            .environmentObject(SessionManager.shared)
    }
}
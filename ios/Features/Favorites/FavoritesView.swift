//
//  FavoritesView.swift
//  Stajyeri
//
//  Favorilerim: favori ilanlar + iş uyarısı + son 30 günün eşleşen ilanları.
//  Favoriler ayrı sekme DEĞİLDİR (yer sabitliği sözleşmesi §1):
//  FavoritesContentView, Başvurular sekmesinde "Favorilerim" bölümünde gösterilir.
//

import SwiftUI

/// Tek başına kullanılan sarmalayıcı (kendi NavigationStack'i ile).
struct FavoritesView: View {

    var body: some View {
        NavigationStack {
            FavoritesContentView()
                .background(AppColor.bg.ignoresSafeArea())
                .navigationTitle("Favorilerim")
                .jobDetailDestination()
        }
    }
}

/// Favorilerin içeriği — Başvurular sekmesindeki "Favorilerim" bölümünde
/// mevcut NavigationStack içinde çalışır.
struct FavoritesContentView: View {

    @StateObject private var viewModel = FavoritesViewModel()
    @EnvironmentObject private var session: SessionManager
    @EnvironmentObject private var router: AppRouter

    @State private var applyJob: JobPost?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                favoritesSection
                jobAlertSection
                matchingSection
            }
            .padding(.vertical, AppSpacing.md)
            .padding(.bottom, AppSpacing.bottomBar)
            .alert("Bilgi", isPresented: Binding(
                get: { viewModel.alertMessage != nil },
                set: { if !$0 { viewModel.alertMessage = nil } }
            )) {
                Button("Tamam", role: .cancel) { viewModel.alertMessage = nil }
            } message: {
                Text(viewModel.alertMessage ?? "")
            }
        }
        .sheet(item: $applyJob) { job in
            ApplyView(job: job)
        }
        .task {
            await viewModel.loadIfNeeded()
        }
    }

    // MARK: - Favori ilanlar

    private var favoritesSection: some View {
        ListGroup(header: "Favori İlanlarım") {
            switch viewModel.loadState {
            case .idle, .loading:
                VStack(spacing: AppSpacing.md) {
                    ForEach(0..<2, id: \.self) { _ in
                        SkeletonBlock(height: 96, cornerRadius: AppRadius.md)
                    }
                }
                .padding(AppSpacing.md)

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
                    ForEach(Array(jobs.enumerated()), id: \.element.id) { index, job in
                        JobRowView(job: job,
                                   socialProof: JobRowView.socialProof(at: index)) {
                            if session.userId == nil {
                                router.requireLogin()
                            } else {
                                applyJob = job
                            }
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                Task { await viewModel.removeFavorite(job) }
                            } label: {
                                Label("Favorilerden çıkar", systemImage: "heart.slash")
                            }
                        }

                        if index < jobs.count - 1 {
                            ListDivider()
                        }
                    }
                }
            }
        }
    }

    // MARK: - İş uyarısı

    private var jobAlertSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("İŞ UYARISI")
                .fontTag()
                .foregroundColor(AppColor.textSoft)
                .padding(.horizontal, AppSpacing.screen)

            CardView(padding: AppSpacing.lg) {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    Text("İlgilendiğin meslek alanı ve şehri seç; sana uygun yeni ilanlar eklendiğinde haber verelim.")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("Favorilerin ve iş uyarın bu cihazda saklanır.")
                        .font(.system(size: 11))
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
                                .accessibilityHidden(true)
                            Text("Uyarı aktif: \(alertSummary)")
                                .fontMeta()
                                .foregroundColor(AppColor.textMuted)
                        }
                    }
                }
            }
            .padding(.horizontal, AppSpacing.screen)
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
            Text("SANA UYGUN SON İLANLAR")
                .fontTag()
                .foregroundColor(AppColor.textSoft)
                .padding(.horizontal, AppSpacing.screen)

            if !viewModel.hasJobAlert {
                Text("İş uyarısı oluşturduğunda son 30 günün eşleşen ilanları burada listelenir.")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, AppSpacing.screen)
            } else if viewModel.matchingJobs.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "Eşleşen yeni ilan yok",
                    message: "Son 30 günde uyarı kriterlerine uyan yeni ilan eklenmedi."
                )
            } else {
                ListGroup {
                    ForEach(Array(viewModel.matchingJobs.enumerated()), id: \.element.id) { index, job in
                        JobRowView(job: job,
                                   socialProof: JobRowView.socialProof(at: index)) {
                            if session.userId == nil {
                                router.requireLogin()
                            } else {
                                applyJob = job
                            }
                        }
                        if index < viewModel.matchingJobs.count - 1 {
                            ListDivider()
                        }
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
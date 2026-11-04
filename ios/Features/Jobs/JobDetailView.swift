//
//  JobDetailView.swift
//  Stajyeri
//
//  İlan detayı — başlık, işletme, rozetler, bilgiler, güven skoru,
//  benzer ilanlar, favori butonu ve "Başvur" akışı.
//

import SwiftUI

struct JobDetailView: View {

    private let initialJob: JobPost
    @StateObject private var viewModel: JobDetailViewModel

    init(job: JobPost) {
        self.initialJob = job
        _viewModel = StateObject(wrappedValue: JobDetailViewModel(job: job))
    }

    /// Görüntülenen ilan (tam detay yüklendikçe güncellenir).
    private var job: JobPost { viewModel.detail }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                heroCard
                detailCard
                descriptionCard
                trustScoreCard
                similarSection
            }
            .padding(AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                favoriteButton
            }
        }
        .safeAreaInset(edge: .bottom) { bottomBar }
        .sheet(isPresented: $viewModel.showApply) {
            ApplyView(job: job)
        }
        .task {
            await viewModel.load()
        }
        .alert("Bilgi", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("Tamam", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Favori butonu

    private var favoriteButton: some View {
        Button {
            Task { await viewModel.toggleFavorite() }
        } label: {
            ZStack {
                if viewModel.isFavoriteLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                } else {
                    Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(viewModel.isFavorite ? AppColor.accent : AppColor.textMuted)
                }
            }
            .frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel(viewModel.isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")
    }

    // MARK: - Hero

    private var heroCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                HStack(alignment: .top, spacing: AppSpacing.md) {
                    CompanyLogoView(logoUrl: job.companyDetails?.logoUrl,
                                    logoColor: job.companyDetails?.logoColor,
                                    initial: job.companyDetails?.initial ?? "S",
                                    size: 56)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(job.title)
                            .fontScreenTitle()
                            .foregroundColor(AppColor.navy)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(job.companyName ?? "İşletme")
                            .fontBody()
                            .foregroundColor(AppColor.textMuted)
                    }
                }

                HStack(spacing: AppSpacing.sm) {
                    BadgeView(text: job.fieldDisplay, style: .primary, systemImage: "graduationcap")
                    if job.companyDetails?.hasMasterTrainer == true {
                        BadgeView(text: "Usta Öğretici", style: .success, systemImage: "checkmark.seal")
                    }
                    if let responseTimeText = viewModel.responseTimeText {
                        BadgeView(text: "Yanıt süresi: \(responseTimeText)",
                                  style: .info,
                                  systemImage: "bolt.clock")
                    }
                }

                HStack(spacing: AppSpacing.lg) {
                    IconLabel(systemName: "mappin.and.ellipse", text: job.locationText)
                    IconLabel(systemName: "calendar", text: job.createdText)
                }
            }
        }
    }

    // MARK: - İlan bilgileri

    private var detailCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text("İlan Bilgileri")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)

                InfoRow(label: "Meslek Alanı", value: job.fieldDisplay, icon: "graduationcap")
                InfoRow(label: "Konum", value: job.locationText, icon: "mappin.and.ellipse")
                InfoRow(label: "Staj Modeli", value: job.programLabel, icon: "clock")
                InfoRow(label: "Kontenjan", value: job.quotaText, icon: "person.2")
                InfoRow(label: "Ücret", value: job.wageText, icon: "wallet.pass")

                HStack(spacing: AppSpacing.lg) {
                    if job.hasShuttle == true {
                        IconLabel(systemName: "bus.fill", text: "Servis var", tint: AppColor.primary)
                    } else {
                        IconLabel(systemName: "bus", text: "Servis yok", tint: AppColor.textFaint)
                    }
                    if job.hasLunch == true {
                        IconLabel(systemName: "fork.knife", text: "Yemek var", tint: AppColor.primary)
                    } else {
                        IconLabel(systemName: "fork.knife", text: "Yemek yok", tint: AppColor.textFaint)
                    }
                }
                .padding(.top, AppSpacing.xs)
            }
        }
    }

    // MARK: - Açıklama

    private var descriptionCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Text("İlan Açıklaması")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)

                Text(job.description?.isEmpty == false ? (job.description ?? "") : "Bu ilan için açıklama girilmemiş.")
                    .fontBody()
                    .foregroundColor(AppColor.textStrong)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Güven skoru (RPC)

    private var trustScoreCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                    Text("İşletme Güven Skoru")
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)
                }

                if viewModel.trustScores.isEmpty {
                    Text("Bu işletme için henüz güven skoru verisi bulunmuyor.")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    ForEach(Array(viewModel.trustScores.enumerated()), id: \.offset) { _, score in
                        VStack(alignment: .leading, spacing: AppSpacing.sm) {
                            ForEach(Array(score.displayRows.enumerated()), id: \.offset) { _, row in
                                InfoRow(label: row.label, value: row.value)
                            }
                        }
                    }
                }

                Text("Güven skoru; başvuru yanıtlama oranı, onaylanan başvuru sayısı ve işletme doğrulama durumundan hesaplanır.")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Benzer ilanlar (§4.2)

    private var similarSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader(title: "Benzer İlanlar")

            if viewModel.similarJobs.isEmpty {
                Text("Benzer ilan bulunamadı.")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.md) {
                        ForEach(viewModel.similarJobs) { similar in
                            NavigationLink(value: similar) {
                                JobCardView(job: similar)
                                    .frame(width: 300)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, AppSpacing.xs)
                }
            }
        }
    }

    // MARK: - Alt butonlar

    private var bottomBar: some View {
        HStack(spacing: AppSpacing.md) {
            Button {
                Task { await viewModel.toggleFavorite() }
            } label: {
                Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(viewModel.isFavorite ? AppColor.accent : AppColor.textMuted)
                    .frame(width: 52, height: 48)
                    .background(AppColor.surface)
                    .cornerRadius(AppRadius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(AppColor.border, lineWidth: 1)
                    )
            }
            .accessibilityLabel(viewModel.isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")

            AccentButton(title: "Başvur") {
                viewModel.showApply = true
            }
        }
        .padding(AppSpacing.screen)
        .background(AppColor.surface)
        .overlay(
            Rectangle()
                .fill(AppColor.border)
                .frame(height: 1),
            alignment: .top
        )
    }
}

struct JobDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            JobDetailView(job: JobPost(id: "1", title: "Örnek İlan"))
        }
        .environmentObject(SessionManager.shared)
    }
}
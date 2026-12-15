//
//  ApplicationsView.swift
//  Stajyeri
//
//  Başvurular sekmesi — YER SABİTLİĞİ SÖZLEŞMESİ §1:
//  Favoriler ayrı sekme DEĞİLDİR; bu ekranın içinde bölümdür.
//  İki sekme: Başvurularım · Favorilerim.
//
//  Durum rozetleri (API_CONTRACT.md §2):
//  pending → "İncelemede" (amber), approved → "Olumlu" (yeşil),
//  rejected → "Olumsuz" (kırmızı). "fulfilled" YOKTUR.
//  Onaylı başvurulardan Staj Defteri'ne erişilir.
//

import SwiftUI

struct ApplicationsView: View {

    @StateObject private var viewModel = ApplicationsViewModel()
    @EnvironmentObject private var session: SessionManager
    @EnvironmentObject private var router: AppRouter
    @State private var section: Section = .applications

    enum Section: String, CaseIterable, Identifiable {
        case applications = "Başvurularım"
        case favorites = "Favorilerim"

        var id: String { rawValue }
    }

    /// Misafir modu: hesap yok (yalnızca geziyor).
    private var isGuest: Bool {
        session.userId == nil
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                sectionPicker

                if isGuest {
                    guestCta
                } else {
                    switch section {
                    case .applications:
                        applicationsContent
                    case .favorites:
                        FavoritesContentView()
                    }
                }
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle(section.rawValue)
            .jobDetailDestination()
            .task {
                guard !isGuest else { return }
                await viewModel.loadIfNeeded()
            }
        }
    }

    // MARK: - Misafir: giriş daveti

    /// Site ile aynı akış: göz atmak serbest, başvurular hesapla.
    private var guestCta: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                EmptyStateView(
                    icon: "person.badge.key",
                    title: "Başvuruların seni beklesin",
                    message: "Giriş yaptığında başvurularını ve favori ilanlarını buradan takip edebilirsin."
                )

                PrimaryButton(title: "Giriş Yap veya Hesap Oluştur") {
                    router.requireLogin()
                }
                .padding(.horizontal, AppSpacing.screen)
            }
            .padding(.top, AppSpacing.xxxl)
        }
    }

    // MARK: - Bölüm seçici (Başvurularım / Favorilerim)

    private var sectionPicker: some View {
        Picker("Bölüm", selection: $section) {
            ForEach(Section.allCases) { section in
                Text(section.rawValue).tag(section)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, AppSpacing.screen)
        .padding(.vertical, AppSpacing.sm)
        .accessibilityLabel("Başvurularım ve Favorilerim")
    }

    // MARK: - İçerik (loading / empty / error)

    @ViewBuilder
    private var applicationsContent: some View {
        switch viewModel.loadState {
        case .idle, .loading:
            ScrollView {
                LazyVStack(spacing: AppSpacing.md) {
                    ForEach(0..<4, id: \.self) { _ in
                        SkeletonBlock(height: 130, cornerRadius: AppRadius.lg)
                    }
                }
                .padding(AppSpacing.screen)
            }

        case .failed(let message):
            ScrollView {
                ErrorStateView(message: message) {
                    Task { await viewModel.load() }
                }
                .padding(.top, AppSpacing.xxxl)
            }

        case .loaded(let applications):
            if applications.isEmpty {
                ScrollView {
                    EmptyStateView(
                        icon: "doc.text",
                        title: "Henüz başvurun yok",
                        message: "İlanlara göz at ve sana uygun staja hemen başvur."
                    )
                    .padding(.top, AppSpacing.xxxl)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: AppSpacing.md) {
                        ForEach(applications) { application in
                            applicationCard(application)
                        }
                    }
                    .padding(AppSpacing.screen)
                    .padding(.bottom, AppSpacing.bottomBar)
                }
                .refreshable {
                    await viewModel.load()
                }
            }
        }
    }

    // MARK: - Başvuru kartı

    private func applicationCard(_ application: Application) -> some View {
        let job = application.jobPosts

        return CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(alignment: .top, spacing: AppSpacing.md) {
                    CompanyLogoView(logoUrl: job?.companyDetails?.logoUrl,
                                    name: job?.companyName,
                                    size: 44)

                    VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                        Text(job?.title ?? "İlan")
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(job?.companyName ?? "")
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                    }

                    Spacer(minLength: 0)
                }

                HStack(spacing: AppSpacing.sm) {
                    StatusBadge(text: application.statusText,
                                color: statusColor(application.status))

                    if application.guardianStatus == "pending" {
                        StatusBadge(text: "Veli onayı bekleniyor", color: AppColor.amber)
                    }
                    if application.isResponded {
                        StatusBadge(text: "İşveren yanıt verdi", color: AppColor.success)
                    }
                }

                HStack {
                    IconLabel(systemName: "calendar", text: "Başvuru: \(application.createdText)")
                    Spacer()
                    if let job {
                        IconLabel(systemName: "mappin.and.ellipse", text: job.locationText)
                    }
                }

                // Aksiyonlar
                HStack(spacing: AppSpacing.md) {
                    if let job {
                        NavigationLink(value: job) {
                            actionLabel(icon: "briefcase", text: "İlanı Gör")
                        }
                        .buttonStyle(.plain)
                    }

                    if application.isApproved {
                        NavigationLink {
                            StajDefterView(application: application)
                        } label: {
                            actionLabel(icon: "book.closed", text: "Defteri Aç", highlighted: true)
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer(minLength: 0)
                }

                // Staj Kalite Puanı — rakiplerin durduğu "başvuru" adımından sonraki katman.
                if application.isApproved, let companyId = job?.companyDetails?.id, !companyId.isEmpty {
                    NavigationLink {
                        TrainerRatingView(application: application, companyId: companyId)
                    } label: {
                        ratingCtaLabel
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(job?.title ?? "İlan") başvurusu, durum: \(application.statusText)")
    }

    /// "Stajı Değerlendir" çağrısı — onaylı staj sonrası işletmeyi puanlama.
    /// Kart içi eylem satırından ayrı tutulur: mevcut iki eylemi bozmaz,
    /// öğrenciye yeni bir değer sunar.
    private var ratingCtaLabel: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "star.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppColor.primary)

            VStack(alignment: .leading, spacing: 2) {
                Text("Stajı Değerlendir")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)
                Text("Puanın diğer öğrencilere yardımcı olur")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(AppColor.primary)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: 44)
        .background(AppColor.primarySoft)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(AppColor.primarySoft20, lineWidth: 1)
        )
        .cornerRadius(AppRadius.md)
    }

    private func actionLabel(icon: String, text: String, highlighted: Bool = false) -> some View {
        HStack(spacing: AppSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
            Text(text)
                .fontMeta()
        }
        .padding(.horizontal, AppSpacing.md)
        .frame(minHeight: 44)
        .background(highlighted ? AppColor.primarySoft : AppColor.bg)
        .foregroundColor(highlighted ? AppColor.primary : AppColor.textMuted)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(highlighted ? AppColor.primarySoft20 : AppColor.border, lineWidth: 1)
        )
        .cornerRadius(AppRadius.md)
    }

    // MARK: - Durum renkleri (web → lib/appStatus.ts)

    private func statusColor(_ status: String?) -> Color {
        switch status {
        case "approved": return AppColor.success
        case "rejected": return AppColor.danger
        default: return AppColor.amber
        }
    }
}

struct ApplicationsView_Previews: PreviewProvider {
    static var previews: some View {
        ApplicationsView()
            .environmentObject(SessionManager.shared)
    }
}
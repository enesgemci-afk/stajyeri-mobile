//
//  HomeView.swift
//  Stajyeri
//
//  Ana Sayfa: hero başlık, arama alanı, öne çıkan ilanlar (son 6),
//  araç kartları ve bildirim zili.
//

import SwiftUI

struct HomeView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = HomeViewModel()

    @State private var searchText = ""
    @State private var showSearchResults = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    heroSection
                    featuredSection
                    toolsSection
                }
                .padding(AppSpacing.screen)
                .padding(.bottom, AppSpacing.xxxl)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    bellButton
                }
            }
            .navigationDestination(isPresented: $showSearchResults) {
                JobSearchResultView(initialQuery: searchText)
            }
            .navigationDestination(for: JobPost.self) { job in
                JobDetailView(job: job)
            }
            .task {
                await viewModel.loadIfNeeded()
            }
        }
    }

    // MARK: - Bildirim zili

    private var bellButton: some View {
        NavigationLink {
            NotificationsView()
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColor.navy)
                    .frame(minWidth: 44, minHeight: 44)

                if session.unreadNotificationCount > 0 {
                    Text(session.unreadNotificationCount > 9 ? "9+" : "\(session.unreadNotificationCount)")
                        .fontBadge()
                        .foregroundColor(.white)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(AppColor.accent)
                        .clipShape(Circle())
                        .offset(x: 8, y: 2)
                }
            }
        }
        .accessibilityLabel(session.unreadNotificationCount > 0
                            ? "Bildirimler, \(session.unreadNotificationCount) okunmamış"
                            : "Bildirimler")
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(greeting)
                    .fontBody()
                    .foregroundColor(.white.opacity(0.85))

                Text("Doğru Stajı Keşfet")
                    .fontHero()
                    .foregroundColor(.white)

                Text(AppConstants.tagline)
                    .fontMeta()
                    .foregroundColor(AppColor.cyan)
            }

            HStack(spacing: AppSpacing.md) {
                SearchField(placeholder: "Meslek alanı, şehir veya işletme ara...",
                            text: $searchText) {
                    showSearchResults = true
                }

                Button {
                    showSearchResults = true
                } label: {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppColor.navy)
                        .frame(width: 48, height: 48)
                        .background(AppColor.cyan)
                        .cornerRadius(AppRadius.md)
                }
                .accessibilityLabel("Ara")
            }
        }
        .padding(AppSpacing.xl)
        .background(
            LinearGradient(colors: [AppColor.navy, AppColor.primaryDark],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
        )
        .cornerRadius(AppRadius.xl)
        .heroShadow()
    }

    private var greeting: String {
        if let name = session.profile?.fullName, !name.isEmpty {
            let firstName = name.split(separator: " ").first.map(String.init) ?? name
            return "Merhaba \(firstName) 👋"
        }
        return "Merhaba 👋"
    }

    // MARK: - Öne çıkan ilanlar (son 6)

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader(title: "Öne Çıkan İlanlar", actionTitle: "Tümünü Gör") {
                showSearchResults = true
                searchText = ""
            }

            switch viewModel.loadState {
            case .idle, .loading:
                VStack(spacing: AppSpacing.md) {
                    ForEach(0..<2, id: \.self) { _ in
                        SkeletonBlock(height: 120, cornerRadius: AppRadius.lg)
                    }
                }

            case .failed(let message):
                ErrorStateView(title: "İlanlar yüklenemedi", message: message) {
                    Task { await viewModel.load() }
                }

            case .loaded(let jobs):
                if jobs.isEmpty {
                    EmptyStateView(
                        icon: "briefcase",
                        title: "Henüz ilan yok",
                        message: "Yeni staj ilanları eklendiğinde burada göreceksin."
                    )
                } else {
                    VStack(spacing: AppSpacing.md) {
                        ForEach(jobs) { job in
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

    // MARK: - Araç kartları

    private var toolsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader(title: "Araçlar")

            NavigationLink {
                WageCalculatorView()
            } label: {
                ToolCard(icon: "wallet.pass",
                         iconColor: AppColor.accent,
                         title: "Staj Ücretleri Hesaplayıcı",
                         subtitle: "3308 sayılı Kanun'a göre yaklaşık aylık ücreti hesapla")
            }
            .buttonStyle(.plain)

            NavigationLink {
                FieldTestView()
            } label: {
                ToolCard(icon: "list.clipboard",
                         iconColor: AppColor.primary,
                         title: "Alan Seçim Testi",
                         subtitle: "6 soruda sana uygun meslek alanını keşfet")
            }
            .buttonStyle(.plain)

            NavigationLink {
                CVView()
            } label: {
                ToolCard(icon: "doc.text",
                         iconColor: AppColor.info,
                         title: "CV Oluştur",
                         subtitle: "Özgeçmişini hazırla, başvurularında öne çık")
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Araç kartı

private struct ToolCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String

    var body: some View {
        CardView(padding: AppSpacing.lg) {
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .fontCardTitle()
                        .foregroundColor(AppColor.navy)
                    Text(subtitle)
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppColor.textFaint)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(subtitle)")
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(SessionManager.shared)
    }
}
//
//  MainTabView.swift
//  Stajyeri
//
//  Alt sekme yapısı: Ana Sayfa / İlanlar / Favoriler / Başvurular / Profil
//  Bottom bar: beyaz zemin, üst 1px border, aktif ikon primary, pasif textFaint.
//

import SwiftUI

struct MainTabView: View {

    enum Tab: Hashable {
        case home, jobs, favorites, applications, profile
    }

    @EnvironmentObject private var session: SessionManager
    @State private var selection: Tab = .home

    init() {
        configureTabBarAppearance()
    }

    var body: some View {
        TabView(selection: $selection) {
            HomeView()
                .tabItem {
                    Label("Ana Sayfa", systemImage: "house")
                }
                .tag(Tab.home)

            JobListView()
                .tabItem {
                    Label("İlanlar", systemImage: "briefcase")
                }
                .tag(Tab.jobs)

            FavoritesView()
                .tabItem {
                    Label("Favoriler", systemImage: "heart")
                }
                .tag(Tab.favorites)

            ApplicationsView()
                .tabItem {
                    Label("Başvurular", systemImage: "doc.text")
                }
                .tag(Tab.applications)

            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person")
                }
                .tag(Tab.profile)
        }
        .tint(AppColor.primary)
        .onAppear {
            session.refreshUnreadCount()
        }
        .onChange(of: selection) { _ in
            session.refreshUnreadCount()
        }
    }

    /// iOS tab bar görünümü (DESIGN_TOKENS.md → Bottom bar).
    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppColor.surface)
        appearance.shadowColor = UIColor(AppColor.border)

        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = UIColor(AppColor.textFaint)
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(AppColor.textFaint)
        ]
        itemAppearance.selected.iconColor = UIColor(AppColor.primary)
        itemAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(AppColor.primary)
        ]

        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

// MARK: - Ortak navigasyon hedefi

/// JobPost detayına giden her yolda ortak hedef.
struct JobDetailDestination: ViewModifier {
    func body(content: Content) -> some View {
        content.navigationDestination(for: JobPost.self) { job in
            JobDetailView(job: job)
        }
    }
}

extension View {
    func jobDetailDestination() -> some View {
        modifier(JobDetailDestination())
    }
}
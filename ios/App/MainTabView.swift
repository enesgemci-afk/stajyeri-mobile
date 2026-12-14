//
//  MainTabView.swift
//  Stajyeri
//
//  Alt sekme yapısı — YER SABİTLİĞİ SÖZLEŞMESİ §1 (DEĞİŞMEYECEK):
//    Ana Sayfa (house) · İlanlar (briefcase) · Başvurular (doc.text) · Profil (person)
//  Favoriler ayrı sekme DEĞİLDİR — Başvurular ekranının içinde bölümdür.
//  Aktif sekme AppColor.primary, pasif AppColor.textSoft.
//  Tab bar: ultraThinMaterial zemin, ~78pt (49pt çubuk + güvenli alan).
//

import SwiftUI
import UIKit

// MARK: - Uygulama yönlendirici

/// Sekeme göre yönlendirme (ör. Ana Sayfa araması → İlanlar sekmesi).
/// Yer sabitliği: arama TEK yerde yapılır, İlanlar sekmesine götürür.
@MainActor
final class AppRouter: ObservableObject {

    /// İlanlar sekmesine iletilen arama isteği (her dokunuşta yeni kimlik).
    struct JobQueryRequest: Equatable {
        let id = UUID()
        let query: String
    }

    @Published var selectedTab: MainTabView.Tab = .home
    @Published var jobsQuery: JobQueryRequest? = nil

    /// Misafir modunda hesap gerektiren işlem (başvuru, favori, CV...)
    /// tetiklendiğinde giriş ekranını açar.
    @Published var presentLogin = false

    /// Hesap gerektiren bir işlemi misafir tetiklediyse giriş ekranını aç.
    func requireLogin() {
        presentLogin = true
    }

    /// İlanlar sekmesini açar (arama odaklı).
    func openJobs(search: String = "") {
        jobsQuery = JobQueryRequest(query: search)
        selectedTab = .jobs
    }

    /// Profil sekmesini açar (özgeçmiş gücü kartının oku).
    func openProfile() {
        selectedTab = .profile
    }

    /// Meslek seçimi rehberi açar — öğrenciye alan tercihleri gösterir.
    func openProfessionGuide() {
        // Profession guide, ana sayfada inline gösterilecek.
        // Sheet olarak açılacak ana akışta.
    }
}

// MARK: - Ana sekmeler

struct MainTabView: View {

    enum Tab: Hashable {
        case home, jobs, applications, profile
    }

    @EnvironmentObject private var session: SessionManager
    @StateObject private var router = AppRouter()

    init() {
        configureTabBarAppearance()
    }

    var body: some View {
        TabView(selection: $router.selectedTab) {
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
        .environmentObject(router)
        .tint(AppColor.primary)
        // Misafir modu: başvuru/favori gibi işlemler için giriş ekranı.
        // LoginView kendi NavigationStack'ini içerir.
        .fullScreenCover(isPresented: $router.presentLogin) {
            LoginView()
        }
        .onChange(of: session.state) { newState in
            if newState == .signedIn {
                router.presentLogin = false
            }
        }
        .onAppear {
            session.refreshUnreadCount()
        }
        .onChange(of: router.selectedTab) { _ in
            session.refreshUnreadCount()
        }
    }

    /// iOS tab bar görünümü: ultraThinMaterial zemin, seçili teal, pasif gri.
    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        appearance.backgroundColor = UIColor(AppColor.surface).withAlphaComponent(0.75)
        appearance.shadowColor = UIColor(AppColor.border)

        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = UIColor(AppColor.textSoft)
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(AppColor.textSoft)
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
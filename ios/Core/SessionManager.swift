//
//  SessionManager.swift
//  Stajyeri
//
//  Oturum durumu: token kontrolü, giriş/kayıt/çıkış, profil verisi.
//  Token'lar Keychain'de saklanır; ASLA log'lanmaz veya gösterilmez.
//

import Foundation
import Combine

@MainActor
final class SessionManager: ObservableObject {

    enum SessionState: Equatable {
        case loading
        case signedOut
        case signedIn
    }

    static let shared = SessionManager()

    @Published private(set) var state: SessionState = .loading
    @Published private(set) var profile: Profile?
    @Published private(set) var studentProfile: StudentProfile?
    @Published private(set) var unreadNotificationCount: Int = 0
    /// Secrets.xcconfig eksikse true (Splash'te uyarı gösterilir).
    @Published private(set) var configurationMissing: Bool = false

    private let authService = AuthService()
    private let notificationService = NotificationService()

    private init() {
        SupabaseClient.shared.onUnauthorized = { [weak self] in
            guard let self else { return false }
            return await self.handleUnauthorized()
        }
    }

    var userId: String? {
        KeychainStore.shared.get(.userId)
    }

    /// Başvuru/favori işlemleri için student_profiles.id
    var studentProfileId: String? {
        studentProfile?.id
    }

    /// Favoriler ve iş uyarısı **cihazda** saklanır (canlı DB'de `favorites`
    /// ve `job_alerts` tabloları yok — API_CONTRACT.md §8).
    /// Kapsam: oturumdaki `profiles.id`; giriş yoksa misafir kapsamı.
    var favoritesScope: String {
        userId ?? FavoriteStore.guestScope
    }

    // MARK: - Başlangıç (Splash / oturum kontrolü)

    func bootstrap() async {
        guard Secrets.isConfigured else {
            configurationMissing = true
            state = .signedOut
            return
        }
        configurationMissing = false

        guard let token = KeychainStore.shared.get(.accessToken), !token.isEmpty,
              let userId = KeychainStore.shared.get(.userId), !userId.isEmpty else {
            state = .signedOut
            return
        }

        do {
            // Token geçerliliğini doğrula
            let user = try await authService.currentUser()
            await loadUserData(userId: user.id.isEmpty ? userId : user.id)
            state = .signedIn
            refreshUnreadCount()
        } catch {
            KeychainStore.shared.clearSession()
            profile = nil
            studentProfile = nil
            state = .signedOut
        }
    }

    // MARK: - Giriş / Kayıt / Çıkış

    func signIn(email: String, password: String) async throws {
        let session = try await authService.signIn(email: email, password: password)
        let userId = session.user?.id ?? KeychainStore.shared.get(.userId) ?? ""
        if !userId.isEmpty {
            await loadUserData(userId: userId)
        }
        state = .signedIn
        refreshUnreadCount()
    }

    func signUp(fullName: String, email: String, password: String, schoolName: String? = nil) async throws {
        let session = try await authService.signUp(fullName: fullName,
                                                   email: email,
                                                   password: password,
                                                   schoolName: schoolName)
        let userId = session.user?.id ?? KeychainStore.shared.get(.userId) ?? ""
        if !userId.isEmpty {
            await loadUserData(userId: userId)
        }
        state = .signedIn
        refreshUnreadCount()
    }

    func signOut() async {
        await authService.signOut()
        profile = nil
        studentProfile = nil
        unreadNotificationCount = 0
        state = .signedOut
    }

    // MARK: - Profil verisi

    func loadUserData(userId: String) async {
        profile = (try? await authService.fetchProfile(userId: userId)) ?? nil
        studentProfile = (try? await authService.fetchStudentProfile(profileId: userId)) ?? nil
    }

    /// Profil ekranı kaydından sonra veriyi tazele.
    func reload() async {
        guard let userId = KeychainStore.shared.get(.userId) else { return }
        await loadUserData(userId: userId)
    }

    // MARK: - Bildirim rozeti

    func refreshUnreadCount() {
        guard let userId = KeychainStore.shared.get(.userId) else {
            unreadNotificationCount = 0
            return
        }
        Task { [weak self] in
            guard let self else { return }
            let count = (try? await self.notificationService.unreadCount(profileId: userId)) ?? 0
            self.unreadNotificationCount = count
        }
    }

    // MARK: - 401 → oturum yenileme

    private func handleUnauthorized() async -> Bool {
        guard let refreshToken = KeychainStore.shared.get(.refreshToken), !refreshToken.isEmpty else {
            KeychainStore.shared.clearSession()
            state = .signedOut
            return false
        }
        do {
            _ = try await authService.refreshSession(refreshToken: refreshToken)
            return true
        } catch {
            KeychainStore.shared.clearSession()
            profile = nil
            studentProfile = nil
            state = .signedOut
            return false
        }
    }
}
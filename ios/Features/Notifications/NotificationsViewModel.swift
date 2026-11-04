//
//  NotificationsViewModel.swift
//  Stajyeri
//
//  Bildirimler — API_CONTRACT.md §4.8.
//

import Foundation
import Combine

@MainActor
final class NotificationsViewModel: ObservableObject {

    @Published private(set) var notifications: [NotificationItem] = []
    @Published private(set) var loadState: Loadable<[NotificationItem]> = .idle

    private let notificationService = NotificationService()

    func loadIfNeeded() async {
        if case .idle = loadState {
            await load()
        }
    }

    func load() async {
        loadState = .loading

        guard let userId = SessionManager.shared.userId else {
            notifications = []
            loadState = .loaded([])
            return
        }

        do {
            let list = try await notificationService.fetchNotifications(profileId: userId)
            notifications = list
            loadState = .loaded(list)
        } catch {
            loadState = .failed(JobListViewModel.message(for: error))
        }
    }

    /// Bildirimi okundu işaretle (PATCH is_read: true).
    func markAsRead(_ notification: NotificationItem) async {
        guard notification.isRead != true else { return }

        // Optimistik güncelleme
        if let index = notifications.firstIndex(where: { $0.id == notification.id }) {
            notifications[index].isRead = true
        }

        do {
            try await notificationService.markAsRead(id: notification.id)
            SessionManager.shared.refreshUnreadCount()
        } catch {
            // Hata olursa listeyi tazele
            await load()
        }
    }

    /// Tümünü okundu işaretle.
    func markAllAsRead() async {
        guard let userId = SessionManager.shared.userId else { return }

        for index in notifications.indices {
            notifications[index].isRead = true
        }

        do {
            try await notificationService.markAllAsRead(profileId: userId)
        } catch {
            await load()
        }
        SessionManager.shared.refreshUnreadCount()
    }
}
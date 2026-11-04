//
//  NotificationService.swift
//  Stajyeri
//
//  Bildirimler — API_CONTRACT.md §4.8.
//  ⚠️ İstemci bildirim YAZAMAZ (insert yalnızca SECURITY DEFINER RPC
//     `create_notification` ile). Burada yalnızca SELECT ve UPDATE is_read var.
//  ⚠️ RLS §8: sorgular her zaman profile_id=eq.<kendi uid> ile filtrelenir.
//

import Foundation

final class NotificationService {

    private let client = SupabaseClient.shared

    /// Okunmamış bildirim sayısı.
    /// GET ...&is_read=eq.false&select=id&head=true + Prefer: count=exact
    func unreadCount(profileId: String) async throws -> Int {
        let endpoint = APIEndpoint.table("notifications", query: [
            URLQueryItem(name: "profile_id", value: "eq.\(profileId)"),
            URLQueryItem(name: "is_read", value: "eq.false"),
            URLQueryItem(name: "select", value: "id")
        ])
        return try await client.fetchCount(endpoint)
    }

    /// GET /rest/v1/notifications?profile_id=eq.<id>&order=created_at.desc
    func fetchNotifications(profileId: String) async throws -> [NotificationItem] {
        let query = [
            URLQueryItem(name: "profile_id", value: "eq.\(profileId)"),
            URLQueryItem(name: "order", value: "created_at.desc")
        ]
        return try await client.fetch([NotificationItem].self, .table("notifications", query: query))
    }

    /// PATCH /rest/v1/notifications?id=eq.<id> { is_read: true }
    func markAsRead(id: String) async throws {
        let endpoint = APIEndpoint.table("notifications",
                                         method: .patch,
                                         query: [URLQueryItem(name: "id", value: "eq.\(id)")],
                                         body: NotificationReadRequest(isRead: true),
                                         preferRepresentation: true)
        _ = try await client.perform(endpoint)
    }

    /// Tümünü okundu işaretle.
    func markAllAsRead(profileId: String) async throws {
        let endpoint = APIEndpoint.table("notifications",
                                         method: .patch,
                                         query: [URLQueryItem(name: "profile_id", value: "eq.\(profileId)"),
                                                 URLQueryItem(name: "is_read", value: "eq.false")],
                                         body: NotificationReadRequest(isRead: true),
                                         preferRepresentation: true)
        _ = try await client.perform(endpoint)
    }
}

private struct NotificationReadRequest: Encodable {
    let isRead: Bool
}
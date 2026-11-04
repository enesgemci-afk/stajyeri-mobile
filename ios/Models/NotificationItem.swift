//
//  NotificationItem.swift
//  Stajyeri
//
//  `notifications` tablosu (API_CONTRACT.md §2, §4.8).
//  Kolonlar: id, profile_id, type, title, body, link, is_read, created_at
//  ⚠️ İstemci bildirim YAZAMAZ — yalnızca SELECT ve UPDATE is_read.
//

import Foundation

struct NotificationItem: Codable, Identifiable, Equatable {
    let id: String
    var profileId: String?
    /// "info" | "success" | "warning" | "error"
    var type: String?
    var title: String?
    var body: String?
    var link: String?
    var isRead: Bool?
    var createdAt: Date?

    var displayTitle: String {
        if let title, !title.isEmpty { return title }
        return "Bildirim"
    }

    var displayMessage: String {
        if let body, !body.isEmpty { return body }
        return ""
    }

    var createdText: String {
        guard let createdAt else { return "" }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: createdAt, relativeTo: Date())
    }
}
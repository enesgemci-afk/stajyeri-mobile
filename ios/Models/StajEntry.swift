//
//  StajEntry.swift
//  Stajyeri
//
//  `staj_entries` tablosu — Staj Defteri (API_CONTRACT.md §2, §4.9).
//  ⚠️ UNIQUE (application_id, entry_date) → aynı güne ikinci kayıt 23505.
//  ⚠️ INSERT yalnızca başvuru status = 'approved' iken mümkündür (RLS).
//

import Foundation

struct StajEntry: Codable, Identifiable, Equatable {
    let id: String
    var applicationId: String?
    var studentId: String?
    /// YYYY-MM-DD (date kolonu)
    var entryDate: String?
    /// Yapılan iş (NOT NULL)
    var workDone: String?
    /// Süre (saat)
    var hours: Int?
    var createdAt: Date?

    /// Gösterim için tarih (YYYY-MM-DD → Date).
    var date: Date? {
        guard let entryDate else { return nil }
        return Self.dateFormatter.date(from: entryDate)
    }

    /// "4 Kasım 2026, Çarşamba" biçiminde tarih metni.
    var dateText: String {
        guard let date else { return entryDate ?? "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    /// Bugünün tarihi (YYYY-MM-DD).
    static func todayString() -> String {
        dateFormatter.string(from: Date())
    }
}

/// POST /rest/v1/staj_entries gövdesi (API_CONTRACT.md §4.9).
struct StajEntryCreateRequest: Codable {
    let applicationId: String
    let studentId: String
    /// YYYY-MM-DD
    let entryDate: String
    let workDone: String
    var hours: Int?
}

/// PATCH /rest/v1/staj_entries?id=eq.<id> gövdesi.
struct StajEntryUpdateRequest: Codable {
    var entryDate: String?
    var workDone: String?
    var hours: Int?
}
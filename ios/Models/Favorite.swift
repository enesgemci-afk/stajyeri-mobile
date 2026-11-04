//
//  Favorite.swift
//  Stajyeri
//
//  `favorites` ve `job_alerts` tabloları (API_CONTRACT.md §2, §4.3, §4.6).
//  ⚠️ RLS notu (§8): SELECT politikaları açık olabilir — uygulama mutlaka
//     kendi filtrelerini ekler (student_id=eq.<kendi id>).
//

import Foundation

struct Favorite: Codable, Identifiable, Equatable {
    var studentId: String?
    var jobId: String?

    var id: String { jobId ?? UUID().uuidString }
}

/// POST /rest/v1/favorites gövdesi.
struct FavoriteCreateRequest: Codable {
    let jobId: String
    let studentId: String
}

/// `job_alerts` tablosu — alan/şehir bazlı iş uyarısı.
/// ⚠️ PK = student_id (öğrenci başına tek kayıt → upsert mantığı).
struct JobAlert: Codable, Identifiable, Equatable {
    /// PK = student_id
    var studentId: String?
    var fieldName: String?
    var city: String?
    var createdAt: Date?

    var id: String { studentId ?? UUID().uuidString }
}

/// POST /rest/v1/job_alerts gövdesi.
struct JobAlertCreateRequest: Codable {
    let studentId: String
    var fieldName: String?
    var city: String?
}

/// PATCH /rest/v1/job_alerts?student_id=eq.<id> gövdesi.
struct JobAlertUpdateRequest: Codable {
    var fieldName: String?
    var city: String?
}
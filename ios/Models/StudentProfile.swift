//
//  StudentProfile.swift
//  Stajyeri
//
//  `student_profiles` tablosu (API_CONTRACT.md §2).
//

import Foundation

struct StudentProfile: Codable, Identifiable, Equatable {
    /// Tablo PK'sı (student_profiles.id) — başvurular ve favoriler bunu kullanır.
    let id: String
    /// FK → profiles.id (auth.uid)
    var profileId: String?
    var fieldName: String?
    var educationLevel: String?
    var schoolName: String?
    var createdAt: Date?
}

/// POST /rest/v1/student_profiles gövdesi (API_CONTRACT.md §4.4 adım 1).
struct StudentProfileCreateRequest: Codable {
    let profileId: String
    var fieldName: String?
    var educationLevel: String?
    var schoolName: String?
}

/// PATCH /rest/v1/student_profiles?id=eq.<id> gövdesi.
struct StudentProfileUpdateRequest: Codable {
    var fieldName: String?
    var educationLevel: String?
    var schoolName: String?
}
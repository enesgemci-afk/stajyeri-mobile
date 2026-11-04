//
//  StudentCV.swift
//  Stajyeri
//
//  `student_cvs` tablosu (API_CONTRACT.md §2, §4.7).
//  ⚠️ profile_id UNIQUE — öğrenci başına tek CV.
//  ⚠️ skills / experiences jsonb dizilerdir (JSON array gönderilir).
//

import Foundation

struct StudentCV: Codable, Identifiable, Equatable {
    let id: String
    var profileId: String?
    var fullName: String?
    var phone: String?
    var email: String?
    var city: String?
    var educationLevel: String?
    var fieldName: String?
    var schoolName: String?
    var about: String?
    /// jsonb dizi
    var skills: [String]?
    /// jsonb dizi
    var experiences: [String]?
    var photoUrl: String?
    var createdAt: Date?
    var updatedAt: Date?

    var skillsList: [String] { skills ?? [] }
    var experiencesList: [String] { experiences ?? [] }
}

/// POST /rest/v1/student_cvs gövdesi (yeni kayıt).
/// Not: profile_id UNIQUE olduğundan 23505 gelirse PATCH ile güncellenir.
struct StudentCVCreateRequest: Codable {
    let profileId: String
    var fullName: String?
    var phone: String?
    var email: String?
    var city: String?
    var educationLevel: String?
    var fieldName: String?
    var schoolName: String?
    var about: String?
    var skills: [String]?
    var experiences: [String]?
    var photoUrl: String?
    var updatedAt: Date?
}

/// PATCH /rest/v1/student_cvs?id=eq.<id> gövdesi (güncelleme).
struct StudentCVUpdateRequest: Codable {
    var fullName: String?
    var phone: String?
    var email: String?
    var city: String?
    var educationLevel: String?
    var fieldName: String?
    var schoolName: String?
    var about: String?
    var skills: [String]?
    var experiences: [String]?
    var photoUrl: String?
    var updatedAt: Date?
}
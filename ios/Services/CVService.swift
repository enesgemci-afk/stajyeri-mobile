//
//  CVService.swift
//  Stajyeri
//
//  Öğrenci CV'si — API_CONTRACT.md §4.7.
//  ⚠️ student_cvs.profile_id UNIQUE (öğrenci başına tek CV):
//     insert 23505 verirse PATCH ile güncellenir.
//  ⚠️ skills / experiences jsonb dizilerdir (JSON array gönderilir).
//

import Foundation

/// CV form verisi (kaydetmeden önce ViewModel'de tutulur).
struct StudentCVDraft {
    var fullName: String = ""
    var phone: String = ""
    var email: String = ""
    var city: String = ""
    var educationLevel: String = ""
    var fieldName: String = ""
    var schoolName: String = ""
    var about: String = ""
    var skills: [String] = []
    var experiences: [String] = []
    var photoUrl: String? = nil

    var isEmptyForm: Bool {
        fullName.isEmpty && phone.isEmpty && email.isEmpty && city.isEmpty
            && educationLevel.isEmpty && fieldName.isEmpty && schoolName.isEmpty
            && about.isEmpty && skills.isEmpty && experiences.isEmpty
    }
}

final class CVService {

    private let client = SupabaseClient.shared

    // MARK: - Okuma

    /// GET /rest/v1/student_cvs?profile_id=eq.<uid>&select=*  (maybeSingle karşılığı)
    /// RLS §8: yalnızca kendi CV'si okunur (profile_id filtresi zorunlu).
    func fetchCV(profileId: String) async throws -> StudentCV? {
        let query = [
            URLQueryItem(name: "profile_id", value: "eq.\(profileId)"),
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "limit", value: "1")
        ]
        let list = try await client.fetch([StudentCV].self, .table("student_cvs", query: query))
        return list.first
    }

    // MARK: - Yazma (upsert mantığı)

    /// Varsa PATCH /rest/v1/student_cvs?id=eq.<id>, yoksa POST.
    /// POST 23505 (profile_id UNIQUE) verirse mevcut kayıt PATCH ile güncellenir.
    @discardableResult
    func saveCV(profileId: String,
                existingId: String?,
                draft: StudentCVDraft) async throws -> StudentCV {
        if let existingId {
            return try await patchCV(id: existingId, profileId: profileId, draft: draft)
        }

        let body = StudentCVCreateRequest(profileId: profileId,
                                          fullName: draft.fullName,
                                          phone: draft.phone,
                                          email: draft.email,
                                          city: draft.city,
                                          educationLevel: draft.educationLevel,
                                          fieldName: draft.fieldName,
                                          schoolName: draft.schoolName,
                                          about: draft.about,
                                          skills: draft.skills,
                                          experiences: draft.experiences,
                                          photoUrl: draft.photoUrl,
                                          updatedAt: Date())
        do {
            let created = try await client.fetch([StudentCV].self,
                                                 APIEndpoint.table("student_cvs",
                                                                   method: .post,
                                                                   body: body,
                                                                   preferRepresentation: true))
            if let first = created.first {
                return first
            }
        } catch let error as AppError {
            // profile_id UNIQUE → 23505: kayıt zaten var, PATCH ile güncelle
            if error.sqlState == "23505" {
                if let existing = try await fetchCV(profileId: profileId) {
                    return try await patchCV(id: existing.id, profileId: profileId, draft: draft)
                }
            } else {
                throw AppError.unknown(error.localizedDescription)
            }
        }

        // Yanıt gövdesi boşsa kaydı yeniden oku.
        if let reloaded = try await fetchCV(profileId: profileId) {
            return reloaded
        }
        throw AppError.unknown(ErrorTexts.general)
    }

    private func patchCV(id: String,
                         profileId: String,
                         draft: StudentCVDraft) async throws -> StudentCV {
        let body = StudentCVUpdateRequest(fullName: draft.fullName,
                                          phone: draft.phone,
                                          email: draft.email,
                                          city: draft.city,
                                          educationLevel: draft.educationLevel,
                                          fieldName: draft.fieldName,
                                          schoolName: draft.schoolName,
                                          about: draft.about,
                                          skills: draft.skills,
                                          experiences: draft.experiences,
                                          photoUrl: draft.photoUrl,
                                          updatedAt: Date())
        let endpoint = APIEndpoint.table("student_cvs",
                                         method: .patch,
                                         query: [URLQueryItem(name: "id", value: "eq.\(id)")],
                                         body: body,
                                         preferRepresentation: true)
        let updated = try await client.fetch([StudentCV].self, endpoint)
        if let first = updated.first {
            return first
        }
        if let reloaded = try await fetchCV(profileId: profileId) {
            return reloaded
        }
        throw AppError.unknown(ErrorTexts.general)
    }

    // MARK: - Fotoğraf (bucket: cv-photos)

    /// POST /storage/v1/object/cv-photos/<uid>.jpg → public URL döndürür.
    func uploadPhoto(profileId: String, imageData: Data) async throws -> String {
        let objectName = "\(profileId).jpg"
        var endpoint = APIEndpoint(path: "/storage/v1/object/cv-photos/\(objectName)",
                                   method: .post,
                                   rawBody: imageData,
                                   authorized: true,
                                   includeProfileHeader: false)
        endpoint.headers["Content-Type"] = "image/jpeg"

        _ = try await client.perform(endpoint)
        return publicPhotoURL(objectName: objectName)
    }

    /// cv-photos bucket'ındaki nesnenin herkese açık adresi.
    func publicPhotoURL(objectName: String) -> String {
        "\(Secrets.supabaseURL)/storage/v1/object/public/cv-photos/\(objectName)"
    }
}
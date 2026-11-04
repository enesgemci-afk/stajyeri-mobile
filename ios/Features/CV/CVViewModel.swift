//
//  CVViewModel.swift
//  Stajyeri
//
//  CV Oluştur — API_CONTRACT.md §4.7 (öğrenci_cvs + cv-photos bucket'ı).
//

import Foundation
import Combine
import UIKit

@MainActor
final class CVViewModel: ObservableObject {

    @Published var draft = StudentCVDraft()
    @Published var existingId: String?
    @Published var localPhoto: UIImage?

    @Published var isLoading = false
    @Published var isSaving = false
    @Published var isUploadingPhoto = false
    @Published var message: String?

    @Published var newSkill = ""
    @Published var newExperience = ""

    private let cvService = CVService()
    private let authService = AuthService()

    // MARK: - Yükleme

    func load() async {
        isLoading = true
        defer { isLoading = false }

        // Profil bilgileriyle ön doldurma
        let session = SessionManager.shared
        if let profile = session.profile {
            if draft.fullName.isEmpty { draft.fullName = profile.fullName ?? "" }
            if draft.phone.isEmpty { draft.phone = profile.phone ?? "" }
        }
        if let student = session.studentProfile {
            if draft.fieldName.isEmpty { draft.fieldName = student.fieldName ?? "" }
            if draft.educationLevel.isEmpty { draft.educationLevel = student.educationLevel ?? "" }
            if draft.schoolName.isEmpty { draft.schoolName = student.schoolName ?? "" }
        }
        if draft.email.isEmpty, let user = try? await authService.currentUser() {
            draft.email = user.email ?? ""
        }

        // Kayıtlı CV
        guard let userId = SessionManager.shared.userId else { return }
        if let cv = try? await cvService.fetchCV(profileId: userId) {
            existingId = cv.id
            if let value = cv.fullName, !value.isEmpty { draft.fullName = value }
            if let value = cv.phone, !value.isEmpty { draft.phone = value }
            if let value = cv.email, !value.isEmpty { draft.email = value }
            if let value = cv.city, !value.isEmpty { draft.city = value }
            if let value = cv.educationLevel, !value.isEmpty { draft.educationLevel = value }
            if let value = cv.fieldName, !value.isEmpty { draft.fieldName = value }
            if let value = cv.schoolName, !value.isEmpty { draft.schoolName = value }
            if let value = cv.about, !value.isEmpty { draft.about = value }
            draft.skills = cv.skillsList
            draft.experiences = cv.experiencesList
            draft.photoUrl = cv.photoUrl
        }
    }

    // MARK: - Kaydetme

    func save() async {
        message = nil

        let name = draft.fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            message = "Ad soyad alanını doldurun."
            return
        }
        guard let userId = SessionManager.shared.userId else {
            message = ErrorTexts.loginRequired
            return
        }

        isSaving = true
        defer { isSaving = false }

        do {
            var draftCopy = draft
            draftCopy.fullName = name
            let saved = try await cvService.saveCV(profileId: userId,
                                                   existingId: existingId,
                                                   draft: draftCopy)
            existingId = saved.id
            message = "CV'n kaydedildi."
        } catch {
            message = JobListViewModel.message(for: error)
        }
    }

    // MARK: - Beceri / deneyim listeleri

    func addSkill() {
        let value = newSkill.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty, !draft.skills.contains(value) else {
            newSkill = ""
            return
        }
        draft.skills.append(value)
        newSkill = ""
    }

    func removeSkill(_ skill: String) {
        draft.skills.removeAll { $0 == skill }
    }

    func addExperience() {
        let value = newExperience.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else {
            newExperience = ""
            return
        }
        draft.experiences.append(value)
        newExperience = ""
    }

    func removeExperience(_ experience: String) {
        draft.experiences.removeAll { $0 == experience }
    }

    // MARK: - Fotoğraf (bucket: cv-photos)

    func uploadPhoto(data: Data) async {
        guard let userId = SessionManager.shared.userId else {
            message = ErrorTexts.loginRequired
            return
        }

        isUploadingPhoto = true
        defer { isUploadingPhoto = false }

        do {
            let url = try await cvService.uploadPhoto(profileId: userId, imageData: data)
            draft.photoUrl = url
            message = "Fotoğrafın yüklendi. Değişiklikleri kaydetmeyi unutma."
        } catch {
            message = JobListViewModel.message(for: error)
        }
    }

    /// Fotoğrafı 1024px'e küçültüp JPEG'e çevirir.
    static func downsampledJPEG(from data: Data,
                                maxDimension: CGFloat = 1024,
                                quality: CGFloat = 0.8) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let size = image.size
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension, maxSide > 0 else {
            return image.jpegData(compressionQuality: quality)
        }
        let scale = maxDimension / maxSide
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: quality)
    }
}
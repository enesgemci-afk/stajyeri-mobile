//
//  ProfileViewModel.swift
//  Stajyeri
//
//  Profil bilgileri düzenleme (profiles + student_profiles).
//

import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {

    // MARK: - Form alanları

    @Published var fullName = ""
    @Published var phone = ""
    @Published var email = ""
    @Published var fieldName = ""
    @Published var educationLevel = ""
    @Published var schoolName = ""

    // MARK: - Durum

    @Published var isLoading = false
    @Published var isSaving = false
    @Published var message: String?

    private let authService = AuthService()

    // MARK: - Yükleme

    func load() async {
        isLoading = true
        defer { isLoading = false }

        let session = SessionManager.shared
        fullName = session.profile?.fullName ?? ""
        phone = session.profile?.phone ?? ""

        if let student = session.studentProfile {
            fieldName = student.fieldName ?? ""
            educationLevel = student.educationLevel ?? ""
            schoolName = student.schoolName ?? ""
        }

        // E-posta GoTrue'dan gelir
        if let user = try? await authService.currentUser() {
            email = user.email ?? ""
        }
    }

    // MARK: - Kaydetme

    func save() async {
        message = nil

        let name = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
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
            // profiles güncelle
            try await authService.updateProfile(userId: userId,
                                                fullName: name,
                                                phone: phone.trimmingCharacters(in: .whitespacesAndNewlines))

            // student_profiles oluştur / güncelle
            let student = SessionManager.shared.studentProfile
            if let student, !student.id.isEmpty {
                try await authService.updateStudentProfile(
                    studentProfileId: student.id,
                    fieldName: fieldName.isEmpty ? nil : fieldName,
                    educationLevel: educationLevel.isEmpty ? nil : educationLevel,
                    schoolName: schoolName.isEmpty ? nil : schoolName
                )
            } else {
                _ = try await authService.ensureStudentProfile(
                    profileId: userId,
                    fieldName: fieldName.isEmpty ? nil : fieldName,
                    educationLevel: educationLevel.isEmpty ? nil : educationLevel,
                    schoolName: schoolName.isEmpty ? nil : schoolName
                )
            }

            await SessionManager.shared.reload()
            message = "Bilgilerin kaydedildi."
        } catch {
            message = JobListViewModel.message(for: error)
        }
    }
}
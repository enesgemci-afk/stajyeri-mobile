//
//  ApplyViewModel.swift
//  Stajyeri
//
//  Başvuru formu + doğrulama. Akışın kendisi ApplicationService içinde
//  API_CONTRACT.md §4.4 sırasına göre uygulanır.
//

import Foundation
import Combine

@MainActor
final class ApplyViewModel: ObservableObject {

    let job: JobPost

    // MARK: - Form alanları

    @Published var fullName = ""
    @Published var phone = ""
    @Published var birthYearText = ""
    @Published var message = ""
    @Published var kvkkAccepted = false

    // MARK: - Veli bilgileri (18 yaş altı)

    @Published var guardianName = ""
    @Published var guardianPhone = ""
    @Published var guardianRelation = "Anne"

    let guardianRelations = ["Anne", "Baba", "Vasi", "Diğer"]

    // MARK: - Durum

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successResult: ApplyResult?

    private let applicationService = ApplicationService()

    // MARK: - student_profiles alanları (başvuru adımında kullanılır)

    private var fieldName: String? = nil
    private var educationLevel: String? = nil
    private var schoolName: String? = nil

    init(job: JobPost) {
        self.job = job

        // Mevcut profil bilgileriyle ön doldurma
        let profile = SessionManager.shared.profile
        fullName = profile?.fullName ?? ""
        phone = profile?.phone ?? ""

        if let student = SessionManager.shared.studentProfile {
            if fullName.isEmpty {
                fullName = SessionManager.shared.profile?.fullName ?? ""
            }
            fieldName = student.fieldName ?? job.fieldName
            educationLevel = student.educationLevel
            schoolName = student.schoolName
        } else {
            fieldName = job.fieldName
        }
    }

    // MARK: - Hesaplananlar

    var birthYear: Int? {
        Int(birthYearText.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// 18 yaş altıysa veli bilgisi zorunlu (3308 s. Kanun).
    var requiresGuardian: Bool {
        AppConstants.requiresGuardian(birthYear: birthYear)
    }

    var phoneDigits: String {
        phone.filter { $0.isNumber }
    }

    var guardianPhoneDigits: String {
        guardianPhone.filter { $0.isNumber }
    }

    /// KVKK onayı olmadan gönderim engellenir (§5).
    var canSubmit: Bool {
        kvkkAccepted && !isLoading
    }

    // MARK: - Gönderim

    func submit() async {
        errorMessage = nil

        // Doğrulamalar
        guard kvkkAccepted else {
            errorMessage = ErrorTexts.kvkk
            return
        }
        guard !fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Ad soyad alanını doldurun."
            return
        }
        guard phoneDigits.count >= 10 else {
            errorMessage = "Geçerli bir telefon numarası girin (en az 10 rakam)."
            return
        }
        guard let year = birthYear,
              year >= 1900,
              year <= Calendar.current.component(.year, from: Date()) - 10 else {
            errorMessage = "Geçerli bir doğum yılı girin."
            return
        }
        if requiresGuardian {
            guard !guardianName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                errorMessage = ErrorTexts.guardianRequired
                return
            }
            guard guardianPhoneDigits.count >= 10 else {
                errorMessage = ErrorTexts.guardianPhone
                return
            }
        }

        guard let userId = SessionManager.shared.userId else {
            errorMessage = ErrorTexts.loginRequired
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await applicationService.submitApplication(
                jobId: job.id,
                profileId: userId,
                fieldName: fieldName,
                educationLevel: educationLevel,
                schoolName: schoolName,
                fullName: fullName.trimmingCharacters(in: .whitespacesAndNewlines),
                phone: phone.trimmingCharacters(in: .whitespacesAndNewlines),
                message: message.trimmingCharacters(in: .whitespacesAndNewlines),
                birthYear: year,
                kvkkConsented: kvkkAccepted,
                guardianName: guardianName.trimmingCharacters(in: .whitespacesAndNewlines),
                guardianPhone: guardianPhone.trimmingCharacters(in: .whitespacesAndNewlines),
                guardianRelation: guardianRelation
            )
            successResult = result
            await SessionManager.shared.reload()
        } catch {
            errorMessage = JobListViewModel.message(for: error)
        }
    }

    /// Paylaşılacak veli onay bağlantısı (18 yaş altı).
    var guardianLink: URL? {
        successResult?.guardianConsentURL
    }
}
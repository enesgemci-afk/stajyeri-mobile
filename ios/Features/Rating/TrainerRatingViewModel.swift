//
//  TrainerRatingViewModel.swift
//  Stajyeri
//
//  Staj Kalite Puanı — onaylı bir stajın ardından işletmeyi ve usta öğreticiyi
//  dört boyutta değerlendirme (API_CONTRACT.md §4.10).
//
//  Bu, rakiplerin durduğu "başvuru" adımından sonraki katmandır: değerlendirme
//  yapıldığında işletmenin herkese açık güven rozeti güncellenir.
//

import Foundation
import Combine

@MainActor
final class TrainerRatingViewModel: ObservableObject {

    let application: Application
    let companyId: String

    // MARK: - Form

    @Published var safety = 0
    @Published var educationQuality = 0
    @Published var respect = 0
    @Published var wageOrder = 0
    @Published var trainerName = ""
    @Published var comment = ""
    @Published var wouldRecommend = true

    // MARK: - Durum

    @Published private(set) var existing: TrainerRating?
    @Published private(set) var isSubmitting = false
    @Published var message: String?

    private let service = TrainerRatingService()

    init(application: Application, companyId: String) {
        self.application = application
        self.companyId = companyId
    }

    // MARK: - Görüntüleme

    var companyName: String { application.jobPosts?.companyName ?? "İşletme" }
    var jobTitle: String { application.jobPosts?.title ?? "Staj" }
    var hasExisting: Bool { existing != nil }
    var isComplete: Bool {
        safety > 0 && educationQuality > 0 && respect > 0 && wageOrder > 0
    }

    // MARK: - Yükleme

    func loadIfNeeded() async {
        guard existing == nil else { return }
        do {
            let mine = try await service.fetchMyRating(applicationId: application.id)
            existing = mine
            if let mine {
                safety = mine.safety ?? 0
                educationQuality = mine.educationQuality ?? 0
                respect = mine.respect ?? 0
                wageOrder = mine.wageOrder ?? 0
                trainerName = mine.trainerName ?? ""
                comment = mine.comment ?? ""
                wouldRecommend = mine.wouldRecommend ?? true
            }
        } catch {
            // Değerlendirme yoksa form boş kalır — hata mesafesi göstermeye gerek yok.
        }
    }

    // MARK: - Kaydet

    func submit() async {
        message = nil

        guard let studentId = SessionManager.shared.studentProfileId else {
            message = ErrorTexts.loginRequired
            return
        }
        guard existing == nil else {
            message = "Bu staj için zaten bir değerlendirme yaptın."
            return
        }
        guard isComplete else {
            message = "Dört kalite boyutunun tamamını puanlamalısın."
            return
        }
        let trimmedName = trainerName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            message = "Usta öğretici adını yazmalısın."
            return
        }

        isSubmitting = true
        defer { isSubmitting = false }

        let trimmedComment = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        let request = TrainerRatingCreateRequest(
            applicationId: application.id,
            companyId: companyId,
            studentId: studentId,
            trainerName: trimmedName,
            educationQuality: educationQuality,
            safety: safety,
            respect: respect,
            wageOrder: wageOrder,
            comment: trimmedComment.isEmpty ? nil : trimmedComment,
            wouldRecommend: wouldRecommend
        )

        do {
            let created = try await service.createRating(request)
            existing = created
            message = "Değerlendirmen kaydedildi. Teşekkürler!"
        } catch {
            message = JobListViewModel.message(for: error)
        }
    }
}

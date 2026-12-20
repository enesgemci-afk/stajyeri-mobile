//
//  AccountService.swift
//  Stajyeri
//
//  Hesap silme — Apple App Store İnceleme Kuralı 5.1.1(v): hesap
//  oluşturulabilen uygulamalarda hesap **uygulama içinden** silinebilir
//  olmalıdır.
//
//  Akış (sıra önemlidir — önce alt kayıtlar):
//  1. applications    (student_id)
//  2. staj_entries    (student_id) — Staj Defteri
//  3. trainer_ratings (student_id) — Staj Kalite Puanı
//  4. student_cvs     (profile_id) — CV
//  5. notifications   (profile_id)
//  6. student_profiles(id)
//  7. profiles        (id)
//
//  Her adım birbirinden bağımsız yürütülür; biri başarısız olursa
//  kalan adımlar devam eder ve **dürüst bir rapor** döner — sessizce
//  "başarılı" gösterilmez.
//
//  Android karşılığı: `data/repository/AccountRepository.kt` (birebir).
//

import Foundation

/// Adım adım silme raporu — dürüst sonuç.
struct AccountDeletionReport: Equatable {
    var applicationsDeleted = false
    var entriesDeleted = false
    var ratingsDeleted = false
    var cvDeleted = false
    var notificationsDeleted = false
    var studentProfileDeleted = false
    var profileDeleted = false

    var allSucceeded: Bool {
        applicationsDeleted && entriesDeleted && ratingsDeleted && cvDeleted &&
            notificationsDeleted && studentProfileDeleted && profileDeleted
    }

    /// Başarısız adımların kullanıcı dostu adları.
    var failedSteps: [String] {
        var steps: [String] = []
        if !applicationsDeleted { steps.append("başvurular") }
        if !entriesDeleted { steps.append("staj defteri") }
        if !ratingsDeleted { steps.append("değerlendirmeler") }
        if !cvDeleted { steps.append("CV") }
        if !notificationsDeleted { steps.append("bildirimler") }
        if !studentProfileDeleted { steps.append("öğrenci profili") }
        if !profileDeleted { steps.append("profil") }
        return steps
    }
}

final class AccountService {

    private let client = SupabaseClient.shared

    /// Oturumdaki kullanıcının `student_profiles.id` değerini çözer.
    private func resolveStudentProfileId(profileId: String) async -> String? {
        let query = [URLQueryItem(name: "profile_id", value: "eq.\(profileId)"),
                     URLQueryItem(name: "select", value: "id")]
        return try? await client.fetch([StudentProfile].self,
                                       .table("student_profiles", query: query)).first?.id
    }

    /// Tek bir DELETE adımını yürütür; hata yutulmaz, `false` döner.
    private func deleteStep(table: String, column: String, value: String) async -> Bool {
        let query = [URLQueryItem(name: column, value: "eq.\(value)")]
        return (try? await client.perform(.table(table,
                                                 method: .delete,
                                                 query: query,
                                                 preferRepresentation: true))) != nil
    }

    /**
     * Hesabı ve tüm kişisel veriyi siler.
     *
     * Cihaz tarafı temizliği (favoriler / iş uyarısı / defter ayarları)
     * `ProfileView` akışında, oturum kapanmadan önce yapılır.
     */
    func deleteAccount() async -> AccountDeletionReport {
        var report = AccountDeletionReport()
        guard let uid = SessionManager.shared.userId else { return report }
        let studentId = await resolveStudentProfileId(profileId: uid)

        if let studentId {
            report.applicationsDeleted = await deleteStep(table: "applications",
                                                          column: "student_id",
                                                          value: studentId)
            report.entriesDeleted = await deleteStep(table: "staj_entries",
                                                      column: "student_id",
                                                      value: studentId)
            report.ratingsDeleted = await deleteStep(table: "trainer_ratings",
                                                     column: "student_id",
                                                     value: studentId)
        }
        report.cvDeleted = await deleteStep(table: "student_cvs",
                                            column: "profile_id",
                                            value: uid)
        report.notificationsDeleted = await deleteStep(table: "notifications",
                                                        column: "profile_id",
                                                        value: uid)
        if let studentId {
            report.studentProfileDeleted = await deleteStep(table: "student_profiles",
                                                            column: "id",
                                                            value: studentId)
        }
        report.profileDeleted = await deleteStep(table: "profiles",
                                                 column: "id",
                                                 value: uid)
        return report
    }
}

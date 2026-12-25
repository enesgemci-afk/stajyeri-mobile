//
//  AccountService.swift
//  Stajyeri
//
//  Hesap silme — Apple App Store İnceleme Kuralı 5.1.1(v): hesap
//  oluşturulabilen uygulamalarda hesap **uygulama içinden** silinebilir
//  olmalıdır.
//
//  Silme adımları (sıra önemlidir — önce alt kayıtlar):
//  1. applications     (student_id)
//  2. staj_entries     (student_id) — Staj Defteri
//  3. trainer_ratings  (student_id) — Staj Kalite Puanı
//  4. guardian_consents(student_id) — veli onay kayıtları
//  5. student_cvs      (profile_id) — CV
//  6. notifications    (profile_id)
//  7. student_profiles (id)
//  8. profiles         (id)
//
//  DOĞRULAMALI DÜRÜST RAPOR (2026-12-21 canlı test sonucu):
//  Çocuk tabloların doğrudan DELETE'i RLS tarafından sessizce 0 satır
//  silerek HTTP 200 döner; asıl temizlik `student_profiles` +
//  `profiles` silinirken FK cascade ile yapılır. Bu yüzden rapor HTTP
//  durumuna DEĞİL, silme sonrası **kalan satır sayısına** bakar —
//  sessiz "başarılı" gösterilmez (projenin dürüst hata kuralı).
//  Doğrulama öğrencinin kendi okuma erişimiyle yapılır (anon erişim
//  satırları gizler); okunamayan kategori "silinemedi" sayılır.
//
//  Android karşılığı: `data/repository/AccountRepository.kt` (birebir).
//

import Foundation

/// Doğrulamalı silme raporu — dürüst sonuç.
struct AccountDeletionReport: Equatable {
    var applicationsDeleted = false
    var entriesDeleted = false
    var ratingsDeleted = false
    var guardianConsentsDeleted = false
    var cvDeleted = false
    var notificationsDeleted = false
    var studentProfileDeleted = false
    var profileDeleted = false

    var allSucceeded: Bool {
        applicationsDeleted && entriesDeleted && ratingsDeleted && guardianConsentsDeleted &&
            cvDeleted && notificationsDeleted && studentProfileDeleted && profileDeleted
    }

    /// Başarısız kategorilerin kullanıcı dostu adları (rapor için).
    var failedSteps: [String] {
        var steps: [String] = []
        if !applicationsDeleted { steps.append("başvurular") }
        if !entriesDeleted { steps.append("staj defteri") }
        if !ratingsDeleted { steps.append("değerlendirmeler") }
        if !guardianConsentsDeleted { steps.append("veli onayları") }
        if !cvDeleted { steps.append("CV") }
        if !notificationsDeleted { steps.append("bildirimler") }
        if !studentProfileDeleted { steps.append("öğrenci profili") }
        if !profileDeleted { steps.append("profil") }
        return steps
    }
}

final class AccountService {

    private let client = SupabaseClient.shared

    /// Doğrulama satırı — yalnızca `select=id` sorgularında çözülür.
    private struct IDRow: Decodable {
        let id: String?
    }

    /// Oturumdaki kullanıcının `student_profiles.id` değerini çözer.
    /// `nil` = satır yok (meşru); hata fırlatma = okunamadı (ağ sorunu).
    private func resolveStudentProfileId(profileId: String) async throws -> String? {
        let query = [URLQueryItem(name: "profile_id", value: "eq.\(profileId)"),
                     URLQueryItem(name: "select", value: "id")]
        return try await client.fetch([StudentProfile].self,
                                       .table("student_profiles", query: query)).first?.id
    }

    /// Tek bir DELETE adımı yürütür. Sonuç yok sayılır — başarı, silme
    /// sonrası yapılan doğrulamayla belirlenir (RLS sessizce 0 satır
    /// silebildiği için HTTP 200 başarı sayılmaz).
    private func deleteStep(table: String, column: String, value: String) async {
        let query = [URLQueryItem(name: column, value: "eq.\(value)")]
        _ = try? await client.perform(.table(table,
                                             method: .delete,
                                             query: query,
                                             preferRepresentation: true))
    }

    /// Kalan satır yoksa `true`; sorgu okunamazsa `false`
    /// (dürüst-konservatif: okunamayan veri "silindi" sayılmaz).
    private func isClean(table: String, column: String, value: String) async -> Bool {
        let query = [URLQueryItem(name: column, value: "eq.\(value)"),
                     URLQueryItem(name: "select", value: "id")]
        guard let rows = try? await client.fetch([IDRow].self,
                                                 .table(table, query: query)) else {
            return false
        }
        return rows.isEmpty
    }

    /**
     * Hesabı ve tüm kişisel veriyi siler; sonucu doğrulayarak raporlar.
     *
     * Cihaz tarafı temizliği (favoriler / iş uyarısı / defter ayarları)
     * ve oturum kapatma `ProfileView` akışında yapılır — yalnızca profil
     * satırı gerçekten silindiyse.
     */
    func deleteAccount() async -> AccountDeletionReport {
        var report = AccountDeletionReport()
        // SessionManager @MainActor izolasyonludur; async (nonisolated)
        // baglamdan erisim icin await gerekir (Xcode 26 katiligi).
        guard let uid = await SessionManager.shared.userId else { return report }

        // Öğrenci profili çözülemezse (ağ hatası) dürüstçe başarısız
        // sayılır — veri varken "silindi" gösterilmez. Satır hiç yoksa
        // (nil) bu meşru bir durumdur: o kategorilerde veri olamaz.
        let studentId: String?
        do {
            studentId = try await resolveStudentProfileId(profileId: uid)
        } catch {
            return report
        }

        // 1) Silme adımları — her biri bağımsız; hatalar yutulur çünkü
        //    gerçek sonuç aşağıdaki doğrulamada ölçülür.
        if let studentId {
            await deleteStep(table: "applications", column: "student_id", value: studentId)
            await deleteStep(table: "staj_entries", column: "student_id", value: studentId)
            await deleteStep(table: "trainer_ratings", column: "student_id", value: studentId)
            await deleteStep(table: "guardian_consents", column: "student_id", value: studentId)
            await deleteStep(table: "student_profiles", column: "id", value: studentId)
        }
        await deleteStep(table: "student_cvs", column: "profile_id", value: uid)
        await deleteStep(table: "notifications", column: "profile_id", value: uid)
        await deleteStep(table: "profiles", column: "id", value: uid)

        // 2) DOĞRULAMA — JWT hâlâ geçerliyken kalan satırlar sayılır.
        //    Okunamayan kategori "silinemedi" sayılır (sessiz başarı yok).
        if let studentId {
            report.applicationsDeleted = await isClean(table: "applications",
                                                        column: "student_id",
                                                        value: studentId)
            report.entriesDeleted = await isClean(table: "staj_entries",
                                                   column: "student_id",
                                                   value: studentId)
            report.ratingsDeleted = await isClean(table: "trainer_ratings",
                                                   column: "student_id",
                                                   value: studentId)
            report.guardianConsentsDeleted = await isClean(table: "guardian_consents",
                                                            column: "student_id",
                                                            value: studentId)
        } else {
            // Öğrenci profili hiç yoktu — bu kategorilerde veri olamaz.
            report.applicationsDeleted = true
            report.entriesDeleted = true
            report.ratingsDeleted = true
            report.guardianConsentsDeleted = true
        }
        report.cvDeleted = await isClean(table: "student_cvs",
                                          column: "profile_id",
                                          value: uid)
        report.notificationsDeleted = await isClean(table: "notifications",
                                                     column: "profile_id",
                                                     value: uid)
        // student_profiles yoksa (nil) zaten satır da yoktur.
        if studentId == nil {
            report.studentProfileDeleted = true
        } else {
            report.studentProfileDeleted = await isClean(table: "student_profiles",
                                                          column: "profile_id",
                                                          value: uid)
        }
        report.profileDeleted = await isClean(table: "profiles",
                                               column: "id",
                                               value: uid)
        return report
    }
}

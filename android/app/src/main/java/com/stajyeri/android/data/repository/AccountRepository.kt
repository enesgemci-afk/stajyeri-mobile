package com.stajyeri.android.data.repository

import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.RowIdDto
import kotlinx.coroutines.CancellationException

/**
 * Hesap silme — Apple App Store İnceleme Kuralı 5.1.1(v):
 * hesap oluşturulabilen uygulamalarda hesap **uygulama içinden**
 * silinebilir olmalıdır.
 *
 * Silme adımları (sıra önemlidir — önce alt kayıtlar):
 * 1. `applications`    (student_id)
 * 2. `staj_entries`    (student_id) — Staj Defteri
 * 3. `trainer_ratings` (student_id) — Staj Kalite Puanı
 * 4. `guardian_consents`(student_id) — veli onay kayıtları
 * 5. `student_cvs`     (profile_id) — CV
 * 6. `notifications`   (profile_id)
 * 7. `student_profiles`(id)
 * 8. `profiles`        (id)
 *
 * DOĞRULAMALI DÜRÜST RAPOR (2026-12-21 canlı test sonucu):
 * Çocuk tabloların doğrudan DELETE'i RLS tarafından sessizce 0 satır
 * silerek HTTP 200 döner; asıl temizlik `student_profiles` + `profiles`
 * silinirken FK cascade ile yapılır. Bu yüzden rapor HTTP durumuna
 * DEĞİL, silme sonrası **kalan satır sayısına** bakar — sessiz
 * "başarılı" gösterilmez (projenin dürüst hata kuralı). Doğrulama
 * öğrencinin kendi okuma erişimiyle yapılır (anon erişim satırları
 * gizler); okunamayan kategori "silinemedi" sayılır.
 *
 * Profil satırı gerçekten silindiyse [onLocalCleanup] ile cihaz
 * verileri (favoriler / iş uyarısı / defter ayarları) temizlenir ve
 * oturum kapatılır; silinemediyse oturum **açık kalır** — kullanıcı
 * hatayı okuyup yeniden deneyebilir.
 *
 * Kimlik doğrulama kaydı (e-posta) GoTrue'da kalır — anon anahtarın
 * yetkisi yoktur; kalıcı çözüm `SECURITY DEFINER` RPC'dir
 * (API_CONTRACT.md §4.11). Uygulama içi silme tüm kişisel veriyi kaldırır.
 */
class AccountRepository(
    private val studentApi: StudentApi,
    private val sessionManager: SessionManager,
) {

    /** Doğrulamalı silme raporu — dürüst sonuç. */
    data class DeletionReport(
        val applicationsDeleted: Boolean,
        val entriesDeleted: Boolean,
        val ratingsDeleted: Boolean,
        val guardianConsentsDeleted: Boolean,
        val cvDeleted: Boolean,
        val notificationsDeleted: Boolean,
        val studentProfileDeleted: Boolean,
        val profileDeleted: Boolean,
    ) {
        val allSucceeded: Boolean
            get() = applicationsDeleted && entriesDeleted && ratingsDeleted &&
                guardianConsentsDeleted && cvDeleted && notificationsDeleted &&
                studentProfileDeleted && profileDeleted

        /** Başarısız kategorilerin kullanıcı dostu adları (rapor için). */
        fun failedSteps(): List<String> = buildList {
            if (!applicationsDeleted) add("başvurular")
            if (!entriesDeleted) add("staj defteri")
            if (!ratingsDeleted) add("değerlendirmeler")
            if (!guardianConsentsDeleted) add("veli onayları")
            if (!cvDeleted) add("CV")
            if (!notificationsDeleted) add("bildirimler")
            if (!studentProfileDeleted) add("öğrenci profili")
            if (!profileDeleted) add("profil")
        }
    }

    /**
     * Hesabı ve tüm kişisel veriyi siler; sonucu doğrulayarak raporlar.
     *
     * @param onLocalCleanup profil satırı silindiyse cihazdaki yerel
     *        veriler (favoriler, iş uyarısı, defter ayarları) bu blokta
     *        temizlenir — oturum kapanmadan önce çalışır.
     */
    suspend fun deleteAccount(onLocalCleanup: () -> Unit = {}): DeletionReport {
        val uid = sessionManager.uid
            ?: return failedReport()

        // Öğrenci profili çözülemezse (ağ hatası) dürüstçe başarısız
        // sayılır — veri varken "silindi" gösterilmez. Satır hiç yoksa
        // (null) bu meşru bir durumdur: o kategorilerde veri olamaz.
        val studentId: String?
        try {
            studentId = resolveStudentProfileId(uid)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            return failedReport()
        }

        // 1) Silme adımları — her biri bağımsız; hatalar yutulur çünkü
        //    gerçek sonuç aşağıdaki doğrulamada ölçülür.
        if (studentId != null) {
            runCatching { studentApi.deleteApplicationsForStudent(studentIdEq = "eq.$studentId") }
            runCatching { studentApi.deleteStajEntriesForStudent(studentIdEq = "eq.$studentId") }
            runCatching { studentApi.deleteRatingsForStudent(studentIdEq = "eq.$studentId") }
            runCatching { studentApi.deleteGuardianConsentsForStudent(studentIdEq = "eq.$studentId") }
            runCatching { studentApi.deleteStudentProfileById(idEq = "eq.$studentId") }
        }
        runCatching { studentApi.deleteCvForProfile(profileIdEq = "eq.$uid") }
        runCatching { studentApi.deleteNotificationsForProfile(profileIdEq = "eq.$uid") }
        runCatching { studentApi.deleteProfileById(idEq = "eq.$uid") }

        // 2) DOĞRULAMA — JWT hâlâ geçerliyken kalan satırlar sayılır.
        //    Okunamayan kategori "silinemedi" sayılır (sessiz başarı yok).
        val applicationsClean = studentId == null || isClean {
            studentApi.getRemainingApplicationIds(studentIdEq = "eq.$studentId", select = "id")
        }
        val entriesClean = studentId == null || isClean {
            studentApi.getRemainingStajEntryIds(studentIdEq = "eq.$studentId", select = "id")
        }
        val ratingsClean = studentId == null || isClean {
            studentApi.getRemainingRatingIds(studentIdEq = "eq.$studentId", select = "id")
        }
        val guardianClean = studentId == null || isClean {
            studentApi.getRemainingGuardianConsentIds(studentIdEq = "eq.$studentId", select = "id")
        }
        val cvClean = isClean {
            studentApi.getRemainingCvIds(profileIdEq = "eq.$uid", select = "id")
        }
        val notificationsClean = isClean {
            studentApi.getRemainingNotificationIds(profileIdEq = "eq.$uid", select = "id")
        }
        // student_profiles yoksa (null) zaten satır da yoktur.
        val studentProfileClean = studentId == null || isClean {
            studentApi.getRemainingStudentProfileIds(profileIdEq = "eq.$uid", select = "id")
        }
        val profileClean = isClean {
            studentApi.getRemainingProfileIds(idEq = "eq.$uid", select = "id")
        }

        val report = DeletionReport(
            applicationsDeleted = applicationsClean,
            entriesDeleted = entriesClean,
            ratingsDeleted = ratingsClean,
            guardianConsentsDeleted = guardianClean,
            cvDeleted = cvClean,
            notificationsDeleted = notificationsClean,
            studentProfileDeleted = studentProfileClean,
            profileDeleted = profileClean,
        )

        // 3) Profil satırı gerçekten gittiyse cihaz temizliği + oturum
        //    kapanır. Silinemediyse oturum açık kalır → yeniden denenebilir.
        if (report.profileDeleted) {
            onLocalCleanup()
            sessionManager.clear()
        }

        return report
    }

    /** Tüm adımları başarısız sayan rapor (oturum yok / profil çözülemedi). */
    private fun failedReport() = DeletionReport(
        applicationsDeleted = false,
        entriesDeleted = false,
        ratingsDeleted = false,
        guardianConsentsDeleted = false,
        cvDeleted = false,
        notificationsDeleted = false,
        studentProfileDeleted = false,
        profileDeleted = false,
    )

    /** Kalan satır yoksa true; sorgu okunamazsa false (dürüst-konservatif). */
    private suspend fun isClean(query: suspend () -> List<RowIdDto>): Boolean =
        try {
            query().isEmpty()
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            false
        }

    /** Oturumdaki kullanıcının `student_profiles.id` değerini çözer. */
    @Throws(Exception::class)
    private suspend fun resolveStudentProfileId(uid: String): String? {
        return studentApi.getStudentProfile(
            profileIdEq = "eq.$uid",
            select = "id",
        ).firstOrNull()?.id
    }
}

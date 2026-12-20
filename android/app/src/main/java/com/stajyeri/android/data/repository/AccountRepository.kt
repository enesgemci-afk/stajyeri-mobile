package com.stajyeri.android.data.repository

import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.StudentApi

/**
 * Hesap silme — Apple App Store İnceleme Kuralı 5.1.1(v):
 * hesap oluşturulabilen uygulamalarda hesap **uygulama içinden**
 * silinebilir olmalıdır.
 *
 * Akış (sıra önemlidir — önce alt kayıtlar):
 * 1. `applications`   (student_id)
 * 2. `staj_entries`   (student_id) — Staj Defteri
 * 3. `trainer_ratings`(student_id) — Staj Kalite Puanı
 * 4. `student_cvs`    (profile_id) — CV
 * 5. `notifications`  (profile_id)
 * 6. `student_profiles`(id)
 * 7. `profiles`       (id)
 *
 * Her adım birbirinden bağımsız yürütülür; biri başarısız olursa
 * kalan adımlar devam eder ve **dürüst bir rapor** döner — sessizce
 * "başarılı" gösterilmez (projenin dürüst hata kuralı).
 *
 * Cihaz tarafı: [deleteAccount] çağrılmadan önce [onLocalCleanup]
 * ile favoriler / iş uyarısı / defter ayarları temizlenir; sonunda
 * oturum kapatılır (`SessionManager.clear`).
 *
 * Kimlik doğrulama kaydı (e-posta) GoTrue'da kalır — anon anahtarın
 * yetkisi yoktur; kalıcı çözüm `SECURITY DEFINER` RPC'dir
 * (API_CONTRACT.md §8). Uygulama içi silme tüm kişisel veriyi kaldırır.
 */
class AccountRepository(
    private val studentApi: StudentApi,
    private val sessionManager: SessionManager,
) {

    /** Adım adım silme raporu — dürüst sonuç. */
    data class DeletionReport(
        val applicationsDeleted: Boolean,
        val entriesDeleted: Boolean,
        val ratingsDeleted: Boolean,
        val cvDeleted: Boolean,
        val notificationsDeleted: Boolean,
        val studentProfileDeleted: Boolean,
        val profileDeleted: Boolean,
    ) {
        val allSucceeded: Boolean
            get() = applicationsDeleted && entriesDeleted && ratingsDeleted &&
                cvDeleted && notificationsDeleted && studentProfileDeleted && profileDeleted

        /** Başarısız adımların kullanıcı dostu adları (rapor için). */
        fun failedSteps(): List<String> = buildList {
            if (!applicationsDeleted) add("başvurular")
            if (!entriesDeleted) add("staj defteri")
            if (!ratingsDeleted) add("değerlendirmeler")
            if (!cvDeleted) add("CV")
            if (!notificationsDeleted) add("bildirimler")
            if (!studentProfileDeleted) add("öğrenci profili")
            if (!profileDeleted) add("profil")
        }
    }

    /**
     * Hesabı ve tüm kişisel veriyi siler.
     *
     * @param onLocalCleanup cihazdaki yerel veriler (favoriler, iş uyarısı,
     *        defter ayarları) bu blokta temizlenir — oturum kapanmadan önce
     *        çalışır.
     */
    suspend fun deleteAccount(onLocalCleanup: () -> Unit = {}): DeletionReport {
        val uid = sessionManager.uid
        val studentId = uid?.let { resolveStudentProfileId(it) }

        var applications = false
        var entries = false
        var ratings = false
        var cv = false
        var notifications = false
        var studentProfile = false
        var profile = false

        if (studentId != null) {
            applications = runCatching {
                studentApi.deleteApplicationsForStudent(studentIdEq = "eq.$studentId")
            }.isSuccess
            entries = runCatching {
                studentApi.deleteStajEntriesForStudent(studentIdEq = "eq.$studentId")
            }.isSuccess
            ratings = runCatching {
                studentApi.deleteRatingsForStudent(studentIdEq = "eq.$studentId")
            }.isSuccess
        }
        if (uid != null) {
            cv = runCatching {
                studentApi.deleteCvForProfile(profileIdEq = "eq.$uid")
            }.isSuccess
            notifications = runCatching {
                studentApi.deleteNotificationsForProfile(profileIdEq = "eq.$uid")
            }.isSuccess
        }
        if (studentId != null) {
            studentProfile = runCatching {
                studentApi.deleteStudentProfileById(idEq = "eq.$studentId")
            }.isSuccess
        }
        if (uid != null) {
            profile = runCatching {
                studentApi.deleteProfileById(idEq = "eq.$uid")
            }.isSuccess
        }

        onLocalCleanup()
        sessionManager.clear()

        return DeletionReport(
            applicationsDeleted = applications,
            entriesDeleted = entries,
            ratingsDeleted = ratings,
            cvDeleted = cv,
            notificationsDeleted = notifications,
            studentProfileDeleted = studentProfile,
            profileDeleted = profile,
        )
    }

    /** Oturumdaki kullanıcının `student_profiles.id` değerini çözer. */
    private suspend fun resolveStudentProfileId(uid: String): String? {
        return runCatching {
            studentApi.getStudentProfile(
                profileIdEq = "eq.$uid",
                select = "id",
            ).firstOrNull()?.id
        }.getOrNull()
    }
}

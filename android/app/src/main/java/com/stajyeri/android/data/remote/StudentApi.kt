package com.stajyeri.android.data.remote

import com.stajyeri.android.data.remote.dto.ApplicationDto
import com.stajyeri.android.data.remote.dto.ApplicationInsert
import com.stajyeri.android.data.remote.dto.ApplicationInsertLegacy
import com.stajyeri.android.data.remote.dto.GuardianConsentInsert
import com.stajyeri.android.data.remote.dto.NotificationDto
import com.stajyeri.android.data.remote.dto.NotificationReadUpdate
import com.stajyeri.android.data.remote.dto.ProfileDto
import com.stajyeri.android.data.remote.dto.ProfileUpdate
import com.stajyeri.android.data.remote.dto.ProfileUpsert
import com.stajyeri.android.data.remote.dto.RowIdDto
import com.stajyeri.android.data.remote.dto.StajEntryDto
import com.stajyeri.android.data.remote.dto.StajEntryInsert
import com.stajyeri.android.data.remote.dto.StajEntryUpdate
import com.stajyeri.android.data.remote.dto.StudentCvDto
import com.stajyeri.android.data.remote.dto.StudentCvUpdate
import com.stajyeri.android.data.remote.dto.StudentProfileDto
import com.stajyeri.android.data.remote.dto.StudentProfileInsert
import com.stajyeri.android.data.remote.dto.StudentProfileUpdate
import com.stajyeri.android.data.remote.dto.TrainerRatingDto
import com.stajyeri.android.data.remote.dto.TrainerRatingInsert
import retrofit2.Response
import retrofit2.http.Body
import retrofit2.http.DELETE
import retrofit2.http.GET
import retrofit2.http.Headers
import retrofit2.http.PATCH
import retrofit2.http.POST
import retrofit2.http.Query

/** PostgREST (rest/v1) öğrenci uçları — API_CONTRACT.md §4.3 - §4.8. */
interface StudentApi {

    // ---------- profiles ----------

    @GET("rest/v1/profiles")
    suspend fun getProfile(
        @Query("id") idEq: String,
        @Query("select") select: String,
    ): List<ProfileDto>

    @Headers("Prefer: return=representation,resolution=merge-duplicates")
    @POST("rest/v1/profiles")
    suspend fun upsertProfile(@Body body: ProfileUpsert): List<ProfileDto>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/profiles")
    suspend fun updateProfile(
        @Query("id") idEq: String,
        @Body body: ProfileUpdate,
    ): List<ProfileDto>

    // ---------- student_profiles ----------

    @GET("rest/v1/student_profiles")
    suspend fun getStudentProfile(
        @Query("profile_id") profileIdEq: String,
        @Query("select") select: String,
    ): List<StudentProfileDto>

    @Headers("Prefer: return=representation")
    @POST("rest/v1/student_profiles")
    suspend fun createStudentProfile(@Body body: StudentProfileInsert): List<StudentProfileDto>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/student_profiles")
    suspend fun updateStudentProfile(
        @Query("id") idEq: String,
        @Body body: StudentProfileUpdate,
    ): List<StudentProfileDto>

    // ---------- applications (§4.4, §4.5) ----------

    @Headers("Prefer: return=representation")
    @POST("rest/v1/applications")
    suspend fun createApplication(@Body body: ApplicationInsert): List<ApplicationDto>

    @Headers("Prefer: return=representation")
    @POST("rest/v1/applications")
    suspend fun createApplicationLegacy(@Body body: ApplicationInsertLegacy): List<ApplicationDto>

    @GET("rest/v1/applications")
    suspend fun getApplications(
        @Query("student_id") studentIdEq: String,
        @Query("select") select: String,
        @Query("order") order: String,
    ): List<ApplicationDto>

    @GET("rest/v1/applications")
    suspend fun getApplicationIds(
        @Query("job_id") jobIdEq: String,
        @Query("student_id") studentIdEq: String,
        @Query("select") select: String,
        @Query("limit") limit: String?,
    ): List<ApplicationDto>

    /** Tek başvuru — Staj Kalite Puanı ekranının başlık bilgisi için. */
    @GET("rest/v1/applications")
    suspend fun getApplicationById(
        @Query("id") idEq: String,
        @Query("select") select: String,
    ): List<ApplicationDto>

    // ---------- favorites / job_alerts (§4.3, §4.6) ----------
    // ⚠️ Canlı DB'de `favorites` ve `job_alerts` tabloları YOK (404 PGRST205).
    // Bu uçlar kaldırıldı; favoriler ve iş uyarısı **cihazda** saklanır:
    // `data/local/LocalFavoritesStore.kt` + `FavoritesRepository`.
    // Bkz. `shared/API_CONTRACT.md` §4.3, §4.6 ve §8.1.

    // ---------- guardian_consents (§4.4) ----------

    @Headers("Prefer: return=representation")
    @POST("rest/v1/guardian_consents")
    suspend fun createGuardianConsent(@Body body: GuardianConsentInsert): List<GuardianConsentInsert>

    // ---------- student_cvs (§4.7) ----------

    @GET("rest/v1/student_cvs")
    suspend fun getCv(
        @Query("profile_id") profileIdEq: String,
        @Query("select") select: String,
    ): List<StudentCvDto>

    @Headers("Prefer: return=representation")
    @POST("rest/v1/student_cvs")
    suspend fun createCv(@Body body: StudentCvUpdate): List<StudentCvDto>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/student_cvs")
    suspend fun updateCv(
        @Query("id") idEq: String,
        @Body body: StudentCvUpdate,
    ): List<StudentCvDto>

    /** profile_id UNIQUE → insert 23505 verirse profile_id üzerinden güncellenir. */
    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/student_cvs")
    suspend fun updateCvByProfile(
        @Query("profile_id") profileIdEq: String,
        @Body body: StudentCvUpdate,
    ): List<StudentCvDto>

    // ---------- staj_entries (Staj Defteri) ----------

    @GET("rest/v1/staj_entries")
    suspend fun getStajEntries(
        @Query("application_id") applicationIdEq: String,
        @Query("select") select: String,
        @Query("order") order: String,
    ): List<StajEntryDto>

    @Headers("Prefer: return=representation")
    @POST("rest/v1/staj_entries")
    suspend fun createStajEntry(@Body body: StajEntryInsert): List<StajEntryDto>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/staj_entries")
    suspend fun updateStajEntry(
        @Query("id") idEq: String,
        @Body body: StajEntryUpdate,
    ): List<StajEntryDto>

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/staj_entries")
    suspend fun deleteStajEntry(
        @Query("id") idEq: String,
    ): List<StajEntryDto>

    // ---------- trainer_ratings (Staj Kalite Puanı, §4.10) ----------

    /** Boyut dökümü — gizlilik için sadece sayısal alanlar seçilir. */
    @GET("rest/v1/trainer_ratings")
    suspend fun getCompanyRatings(
        @Query("company_id") companyIdEq: String,
        @Query("select") select: String,
    ): List<TrainerRatingDto>

    /** Bu başvuru için mevcut değerlendirme (kendi kaydı). */
    @GET("rest/v1/trainer_ratings")
    suspend fun getRatingByApplication(
        @Query("application_id") applicationIdEq: String,
        @Query("select") select: String,
    ): List<TrainerRatingDto>

    @Headers("Prefer: return=representation")
    @POST("rest/v1/trainer_ratings")
    suspend fun createTrainerRating(@Body body: TrainerRatingInsert): List<TrainerRatingDto>

    // NOT: simulator_leads (İMEP danışmanlık talebi) ucu kaldırıldı —
    // uygulama öğrenci odaklıdır; işveren talebi web'de (/tesvik-simulasyon).

    // ---------- notifications (§4.8) ----------

    @GET("rest/v1/notifications")
    suspend fun getNotifications(
        @Query("profile_id") profileIdEq: String,
        @Query("select") select: String,
        @Query("order") order: String,
    ): List<NotificationDto>

    @GET("rest/v1/notifications")
    suspend fun getUnreadCount(
        @Query("profile_id") profileIdEq: String,
        @Query("select") select: String,
        @Query("is_read") isReadEq: String,
        @Query("head") head: String,
        @retrofit2.http.Header("Prefer") prefer: String,
    ): Response<List<NotificationDto>>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/notifications")
    suspend fun markNotificationRead(
        @Query("id") idEq: String,
        @Body body: NotificationReadUpdate,
    ): List<NotificationDto>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/notifications")
    suspend fun markAllNotificationsRead(
        @Query("profile_id") profileIdEq: String,
        @Query("is_read") isReadEq: String,
        @Body body: NotificationReadUpdate,
    ): List<NotificationDto>

    // ---------- Hesap silme (Apple App Store 5.1.1(v)) ----------
    // Sıra: önce alt kayıtlar (başvuru → defter → puan → CV → bildirim),
    // sonra student_profiles ve profiles. Her adım bağımsızdır;
    // `AccountRepository` adım adım dürüst rapor üretir.

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/applications")
    suspend fun deleteApplicationsForStudent(
        @Query("student_id") studentIdEq: String,
    ): List<ApplicationDto>

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/staj_entries")
    suspend fun deleteStajEntriesForStudent(
        @Query("student_id") studentIdEq: String,
    ): List<StajEntryDto>

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/trainer_ratings")
    suspend fun deleteRatingsForStudent(
        @Query("student_id") studentIdEq: String,
    ): List<TrainerRatingDto>

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/student_cvs")
    suspend fun deleteCvForProfile(
        @Query("profile_id") profileIdEq: String,
    ): List<StudentCvDto>

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/notifications")
    suspend fun deleteNotificationsForProfile(
        @Query("profile_id") profileIdEq: String,
    ): List<NotificationDto>

    /** Veli onay kayıtları — kişisel veri (veli adı/telefon). Gövde çözülmez. */
    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/guardian_consents")
    suspend fun deleteGuardianConsentsForStudent(
        @Query("student_id") studentIdEq: String,
    ): Response<Unit>

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/student_profiles")
    suspend fun deleteStudentProfileById(
        @Query("id") idEq: String,
    ): List<StudentProfileDto>

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/profiles")
    suspend fun deleteProfileById(
        @Query("id") idEq: String,
    ): List<ProfileDto>

    // ---------- Hesap silme DOĞRULAMASI ----------
    // 2026-12-21 canlı test: çocuk tabloların doğrudan DELETE'i RLS
    // tarafından sessizce 0 satır silerek HTTP 200 döner; asıl temizlik
    // student_profiles + profiles silinirken FK cascade ile olur.
    // Bu yüzden başarı HTTP durumundan DEĞİL, kalan satır sayısından
    // belirlenir (dürüst rapor). Anon erişim satırları gizler —
    // doğrulama daima kullanıcı JWT'si ile yapılır.

    @GET("rest/v1/applications")
    suspend fun getRemainingApplicationIds(
        @Query("student_id") studentIdEq: String,
        @Query("select") select: String,
    ): List<RowIdDto>

    @GET("rest/v1/staj_entries")
    suspend fun getRemainingStajEntryIds(
        @Query("student_id") studentIdEq: String,
        @Query("select") select: String,
    ): List<RowIdDto>

    @GET("rest/v1/trainer_ratings")
    suspend fun getRemainingRatingIds(
        @Query("student_id") studentIdEq: String,
        @Query("select") select: String,
    ): List<RowIdDto>

    @GET("rest/v1/guardian_consents")
    suspend fun getRemainingGuardianConsentIds(
        @Query("student_id") studentIdEq: String,
        @Query("select") select: String,
    ): List<RowIdDto>

    @GET("rest/v1/student_cvs")
    suspend fun getRemainingCvIds(
        @Query("profile_id") profileIdEq: String,
        @Query("select") select: String,
    ): List<RowIdDto>

    @GET("rest/v1/notifications")
    suspend fun getRemainingNotificationIds(
        @Query("profile_id") profileIdEq: String,
        @Query("select") select: String,
    ): List<RowIdDto>

    @GET("rest/v1/student_profiles")
    suspend fun getRemainingStudentProfileIds(
        @Query("profile_id") profileIdEq: String,
        @Query("select") select: String,
    ): List<RowIdDto>

    @GET("rest/v1/profiles")
    suspend fun getRemainingProfileIds(
        @Query("id") idEq: String,
        @Query("select") select: String,
    ): List<RowIdDto>
}
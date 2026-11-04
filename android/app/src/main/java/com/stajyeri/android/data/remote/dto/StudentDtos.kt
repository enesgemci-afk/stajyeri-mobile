package com.stajyeri.android.data.remote.dto

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// ---------- student_profiles ----------

@Serializable
data class StudentProfileDto(
    val id: String = "",
    @SerialName("profile_id") val profileId: String = "",
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("education_level") val educationLevel: String? = null,
    @SerialName("school_name") val schoolName: String? = null,
    @SerialName("created_at") val createdAt: String? = null,
)

@Serializable
data class StudentProfileInsert(
    @SerialName("profile_id") val profileId: String,
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("education_level") val educationLevel: String? = null,
    @SerialName("school_name") val schoolName: String? = null,
)

@Serializable
data class StudentProfileUpdate(
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("education_level") val educationLevel: String? = null,
    @SerialName("school_name") val schoolName: String? = null,
)

// ---------- applications ----------

@Serializable
data class ApplicationInsert(
    @SerialName("job_id") val jobId: String,
    @SerialName("student_id") val studentId: String,
    val status: String = "pending",
    val phone: String? = null,
    val message: String? = null,
    @SerialName("birth_year") val birthYear: Int? = null,
    @SerialName("guardian_status") val guardianStatus: String? = null,
    @SerialName("kvkk_consented_at") val kvkkConsentedAt: String? = null,
)

/** Geriye uyumlu tekrar deneme için (yeni sütunlar yoksa). */
@Serializable
data class ApplicationInsertLegacy(
    @SerialName("job_id") val jobId: String,
    @SerialName("student_id") val studentId: String,
    val status: String = "pending",
    val phone: String? = null,
    val message: String? = null,
)

@Serializable
data class ApplicationDto(
    val id: String = "",
    @SerialName("job_id") val jobId: String = "",
    @SerialName("student_id") val studentId: String = "",
    val status: String = "pending",
    val phone: String? = null,
    val message: String? = null,
    @SerialName("birth_year") val birthYear: Int? = null,
    @SerialName("guardian_status") val guardianStatus: String? = null,
    @SerialName("kvkk_consented_at") val kvkkConsentedAt: String? = null,
    @SerialName("responded_at") val respondedAt: String? = null,
    @SerialName("created_at") val createdAt: String? = null,
    @SerialName("job_posts") val job: JobPostNestedDto? = null,
)

// ---------- favorites ----------

@Serializable
data class FavoriteDto(
    @SerialName("job_id") val jobId: String = "",
)

@Serializable
data class FavoriteInsert(
    @SerialName("job_id") val jobId: String,
    @SerialName("student_id") val studentId: String,
)

// ---------- job_alerts ----------

@Serializable
data class JobAlertDto(
    @SerialName("field_name") val fieldName: String? = null,
    val city: String? = null,
)

@Serializable
data class JobAlertInsert(
    @SerialName("student_id") val studentId: String,
    @SerialName("field_name") val fieldName: String? = null,
    val city: String? = null,
)

// ---------- guardian_consents ----------

@Serializable
data class GuardianConsentInsert(
    @SerialName("application_id") val applicationId: String,
    @SerialName("student_id") val studentId: String,
    @SerialName("guardian_name") val guardianName: String,
    @SerialName("guardian_phone") val guardianPhone: String? = null,
    val relation: String? = null,
    @SerialName("student_birth_year") val studentBirthYear: Int,
    @SerialName("consent_token") val consentToken: String,
    val provider: String = "link",
)

// ---------- student_cvs ----------

@Serializable
data class StudentCvDto(
    val id: String = "",
    @SerialName("profile_id") val profileId: String = "",
    @SerialName("full_name") val fullName: String? = null,
    val phone: String? = null,
    val email: String? = null,
    val city: String? = null,
    @SerialName("education_level") val educationLevel: String? = null,
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("school_name") val schoolName: String? = null,
    val about: String? = null,
    val skills: List<String> = emptyList(),
    val experiences: List<String> = emptyList(),
    @SerialName("photo_url") val photoUrl: String? = null,
    @SerialName("created_at") val createdAt: String? = null,
    @SerialName("updated_at") val updatedAt: String? = null,
)

@Serializable
data class StudentCvUpdate(
    @SerialName("profile_id") val profileId: String,
    @SerialName("full_name") val fullName: String = "",
    val phone: String = "",
    val email: String = "",
    val city: String = "",
    @SerialName("education_level") val educationLevel: String = "",
    @SerialName("field_name") val fieldName: String = "",
    @SerialName("school_name") val schoolName: String = "",
    val about: String = "",
    val skills: List<String> = emptyList(),
    val experiences: List<String> = emptyList(),
    @SerialName("updated_at") val updatedAt: String = "",
)

// ---------- notifications ----------
// İstemci bildirim YAZAMAZ (insert yalnızca RPC `create_notification`).
// Sadece SELECT (kendi kayıtları) ve UPDATE is_read yapılır.

@Serializable
data class NotificationDto(
    val id: String = "",
    @SerialName("profile_id") val profileId: String? = null,
    val type: String? = null,
    val title: String? = null,
    val body: String? = null,
    val link: String? = null,
    @SerialName("is_read") val isRead: Boolean? = null,
    @SerialName("created_at") val createdAt: String? = null,
) {
    val displayTitle: String
        get() = title?.takeIf { it.isNotBlank() } ?: "Bildirim"

    val displayBody: String
        get() = body?.takeIf { it.isNotBlank() } ?: "Yeni bir bildiriminiz var."
}

@Serializable
data class NotificationReadUpdate(
    @SerialName("is_read") val isRead: Boolean = true,
)

// ---------- staj_entries (Staj Defteri) ----------

@Serializable
data class StajEntryDto(
    val id: String = "",
    @SerialName("application_id") val applicationId: String = "",
    @SerialName("student_id") val studentId: String = "",
    @SerialName("entry_date") val entryDate: String = "",
    @SerialName("work_done") val workDone: String = "",
    val hours: Int? = null,
    @SerialName("created_at") val createdAt: String? = null,
)

@Serializable
data class StajEntryInsert(
    @SerialName("application_id") val applicationId: String,
    @SerialName("student_id") val studentId: String,
    @SerialName("entry_date") val entryDate: String,
    @SerialName("work_done") val workDone: String,
    val hours: Int? = null,
)

@Serializable
data class StajEntryUpdate(
    @SerialName("entry_date") val entryDate: String? = null,
    @SerialName("work_done") val workDone: String? = null,
    val hours: Int? = null,
)

// ---------- RPC istekleri ----------

@Serializable
data class TrustScoreRequest(
    @SerialName("p_company_id") val companyId: String,
)

@Serializable
data class ResponseTimeRequest(
    @SerialName("p_company_id") val companyId: String,
)

@Serializable
data class NotifyEmployerRequest(
    @SerialName("p_job_id") val jobId: String,
)
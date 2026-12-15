package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ApiException
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.Brand
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.core.isUnderAge
import com.stajyeri.android.core.isValidPhone
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.JobApi
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.ApplicationDto
import com.stajyeri.android.data.remote.dto.ApplicationInsert
import com.stajyeri.android.data.remote.dto.ApplicationInsertLegacy
import com.stajyeri.android.data.remote.dto.GuardianConsentInsert
import com.stajyeri.android.data.remote.dto.NotifyEmployerRequest
import com.stajyeri.android.data.remote.dto.ProfileUpdate
import com.stajyeri.android.data.remote.dto.ProfileUpsert
import com.stajyeri.android.data.remote.dto.StudentProfileDto
import com.stajyeri.android.data.remote.dto.StudentProfileInsert
import com.stajyeri.android.data.remote.dto.StudentProfileUpdate
import java.time.Instant
import java.util.UUID

data class ApplyRequest(
    val jobId: String,
    val jobFieldName: String? = null,
    val fullName: String,
    val phone: String,
    val birthYear: Int,
    val message: String,
    val kvkkConsented: Boolean,
    val guardianName: String? = null,
    val guardianPhone: String? = null,
    val guardianRelation: String? = null,
    val fieldName: String? = null,
    val educationLevel: String? = null,
)

data class ApplyResult(
    val applicationId: String,
    val studentProfileId: String,
    val needsGuardianConsent: Boolean,
    val guardianLink: String?,
)

/**
 * API_CONTRACT.md §4.4 — başvuru akışı (sıra kritiktir):
 * 1) student_profiles yoksa oluştur
 * 2) yaş kontrolü (18 altı → veli bilgisi zorunlu)
 * 3) applications insert (kvkk_consented_at dahil, gerekirse geriye uyumlu tekrar)
 * 4) rpc/notify_employer_new_application (hata yutulur)
 * 5) 18 altı → guardian_consents + paylaşılabilir veli onay bağlantısı
 */
class ApplicationRepository(
    private val studentApi: StudentApi,
    private val jobApi: JobApi,
    private val sessionManager: SessionManager,
) {

    suspend fun getStudentProfile(): Result<StudentProfileDto?> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            val rows = studentApi.getStudentProfile(
                profileIdEq = "eq.$uid",
                select = Queries.STUDENT_PROFILE_SELECT,
            )
            Result.success(rows.firstOrNull())
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Gerekirse `profiles` + `student_profiles` kayıtlarını oluşturur (§4.4 adım 1). */
    suspend fun ensureStudentProfile(
        fieldName: String?,
        educationLevel: String?,
    ): Result<StudentProfileDto> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            // profiles upsert — kayıt akışı dışında kalan kullanıcılar için
            runCatching {
                studentApi.upsertProfile(
                    ProfileUpsert(
                        id = uid,
                        fullName = sessionManager.fullName.orEmpty(),
                        userType = AppConstants.USER_TYPE_STUDENT,
                    )
                )
            }

            val existing = studentApi.getStudentProfile(
                profileIdEq = "eq.$uid",
                select = Queries.STUDENT_PROFILE_SELECT,
            ).firstOrNull()
            if (existing != null) return Result.success(existing)

            val created = try {
                studentApi.createStudentProfile(
                    StudentProfileInsert(
                        profileId = uid,
                        fieldName = fieldName?.takeIf { it.isNotBlank() },
                        educationLevel = educationLevel?.takeIf { it.isNotBlank() },
                    )
                )
            } catch (t: Throwable) {
                val error = ErrorMapper.from(t)
                val missingColumn = error.apiCode == "PGRST204" || error.apiCode == "42703" ||
                    (error.httpCode == 400 &&
                        (error.rawMessage.orEmpty().contains("field_name") ||
                            error.rawMessage.orEmpty().contains("education_level")))
                if (!missingColumn) throw error
                // Geriye uyum: alanlar boş string ile zorlanır
                studentApi.createStudentProfile(
                    StudentProfileInsert(
                        profileId = uid,
                        fieldName = fieldName?.takeIf { it.isNotBlank() } ?: "",
                        educationLevel = educationLevel?.takeIf { it.isNotBlank() } ?: "",
                    )
                )
            }

            Result.success(
                created.firstOrNull() ?: StudentProfileDto(profileId = uid, fieldName = fieldName, educationLevel = educationLevel)
            )
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Profil + öğrenci bilgilerini günceller (Profil ekranı). */
    suspend fun updateStudentInfo(
        fullName: String?,
        phone: String?,
        fieldName: String?,
        educationLevel: String?,
        schoolName: String?,
    ): Result<Unit> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            if (!fullName.isNullOrBlank() || !phone.isNullOrBlank()) {
                studentApi.updateProfile(
                    idEq = "eq.$uid",
                    body = ProfileUpdate(
                        fullName = fullName?.trim()?.takeIf { it.isNotBlank() },
                        phone = phone?.trim()?.takeIf { it.isNotBlank() },
                    ),
                )
                sessionManager.saveProfile(
                    fullName = fullName?.trim() ?: sessionManager.fullName,
                    email = sessionManager.email,
                )
            }

            val existing = studentApi.getStudentProfile(
                profileIdEq = "eq.$uid",
                select = Queries.STUDENT_PROFILE_SELECT,
            ).firstOrNull()

            if (existing == null) {
                studentApi.createStudentProfile(
                    StudentProfileInsert(
                        profileId = uid,
                        fieldName = fieldName?.takeIf { it.isNotBlank() },
                        educationLevel = educationLevel?.takeIf { it.isNotBlank() },
                        schoolName = schoolName?.takeIf { it.isNotBlank() },
                    )
                )
            } else {
                studentApi.updateStudentProfile(
                    idEq = "eq.${existing.id}",
                    body = StudentProfileUpdate(
                        fieldName = fieldName?.takeIf { it.isNotBlank() },
                        educationLevel = educationLevel?.takeIf { it.isNotBlank() },
                        schoolName = schoolName?.takeIf { it.isNotBlank() },
                    ),
                )
            }
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun apply(request: ApplyRequest): Result<ApplyResult> {
        // KVKK onayı zorunlu
        if (!request.kvkkConsented) {
            return Result.failure(ApiException(message = Messages.KVKK_REQUIRED))
        }
        // Yaş kontrolü (§4.4 adım 2)
        val underAge = isUnderAge(request.birthYear)
        if (underAge) {
            if (request.guardianName.isNullOrBlank()) {
                return Result.failure(ApiException(message = Messages.GUARDIAN_REQUIRED))
            }
            if (!isValidPhone(request.guardianPhone)) {
                return Result.failure(ApiException(message = Messages.GUARDIAN_PHONE_INVALID))
            }
        }

        val studentProfile = ensureStudentProfile(
            fieldName = request.fieldName ?: request.jobFieldName,
            educationLevel = request.educationLevel,
        ).getOrElse { return Result.failure(it) }
        val studentId = studentProfile.id.ifBlank { studentProfile.profileId }
        if (studentId.isBlank()) {
            return Result.failure(ApiException(message = Messages.GENERIC))
        }

        // 3) Başvuru kaydı
        val applicationId = createApplicationRow(request, studentId, underAge).getOrElse {
            return Result.failure(it)
        }

        // 4) İşverene bildirim (hata yutulur)
        runCatching { jobApi.notifyEmployerNewApplication(NotifyEmployerRequest(jobId = request.jobId)) }

        // 5) Veli onayı (18 yaş altı)
        var guardianLink: String? = null
        if (underAge) {
            val consentToken = UUID.randomUUID().toString()
            val insert = GuardianConsentInsert(
                applicationId = applicationId,
                studentId = studentId,
                guardianName = request.guardianName.orEmpty(),
                guardianPhone = request.guardianPhone,
                relation = request.guardianRelation,
                studentBirthYear = request.birthYear,
                consentToken = consentToken,
                provider = "link",
            )
            val created = runCatching { studentApi.createGuardianConsent(insert) }
            if (created.isFailure) {
                return Result.failure(
                    ErrorMapper.from(created.exceptionOrNull())
                )
            }
            guardianLink = "${Brand.GUARDIAN_APPROVAL_BASE_URL}/$consentToken"
        }

        return Result.success(
            ApplyResult(
                applicationId = applicationId,
                studentProfileId = studentId,
                needsGuardianConsent = underAge,
                guardianLink = guardianLink,
            )
        )
    }

    private suspend fun createApplicationRow(
        request: ApplyRequest,
        studentId: String,
        underAge: Boolean,
    ): Result<String> {
        val insert = ApplicationInsert(
            jobId = request.jobId,
            studentId = studentId,
            status = AppConstants.STATUS_PENDING,
            phone = request.phone.trim(),
            message = request.message.trim().takeIf { it.isNotBlank() },
            birthYear = request.birthYear,
            guardianStatus = if (underAge) AppConstants.GUARDIAN_PENDING else AppConstants.GUARDIAN_NOT_REQUIRED,
            kvkkConsentedAt = Instant.now().toString(),
        )

        return try {
            val rows = studentApi.createApplication(insert)
            val id = rows.firstOrNull()?.id.orEmpty().ifBlank {
                resolveApplicationId(request.jobId, studentId)
            }
            Result.success(id)
        } catch (t: Throwable) {
            val error = ErrorMapper.from(t)
            if (error.apiCode == "23505") {
                return Result.failure(
                    ApiException(
                        httpCode = error.httpCode,
                        apiCode = "23505",
                        rawMessage = error.rawMessage,
                        message = Messages.ALREADY_APPLIED,
                        cause = t,
                    )
                )
            }
            val missingColumn = error.apiCode == "PGRST204" || error.apiCode == "42703" ||
                (error.httpCode == 400 &&
                    (error.rawMessage.orEmpty().contains("kvkk_consented_at") ||
                        error.rawMessage.orEmpty().contains("birth_year") ||
                        error.rawMessage.orEmpty().contains("guardian_status")))
            if (!missingColumn) return Result.failure(error)

            // Geriye uyum: yeni sütunlar olmadan yeniden dene (§4.4 adım 3)
            try {
                val rows = studentApi.createApplicationLegacy(
                    ApplicationInsertLegacy(
                        jobId = request.jobId,
                        studentId = studentId,
                        status = AppConstants.STATUS_PENDING,
                        phone = request.phone.trim(),
                        message = request.message.trim().takeIf { it.isNotBlank() },
                    )
                )
                val id = rows.firstOrNull()?.id.orEmpty().ifBlank {
                    resolveApplicationId(request.jobId, studentId)
                }
                Result.success(id)
            } catch (t2: Throwable) {
                val error2 = ErrorMapper.from(t2)
                if (error2.apiCode == "23505") {
                    Result.failure(
                        ApiException(
                            httpCode = error2.httpCode,
                            apiCode = "23505",
                            rawMessage = error2.rawMessage,
                            message = Messages.ALREADY_APPLIED,
                            cause = t2,
                        )
                    )
                } else {
                    Result.failure(error2)
                }
            }
        }
    }

    private suspend fun resolveApplicationId(jobId: String, studentId: String): String {
        return runCatching {
            studentApi.getApplicationIds(
                jobIdEq = "eq.$jobId",
                studentIdEq = "eq.$studentId",
                select = Queries.APPLICATION_ID_SELECT,
                limit = "1",
            ).firstOrNull()?.id.orEmpty()
        }.getOrDefault("")
    }

    /** §4.5 — Başvurularım */
    suspend fun getMyApplications(): Result<List<ApplicationDto>> {
        val studentProfile = getStudentProfile().getOrElse { return Result.failure(it) }
        val studentId = studentProfile?.id?.takeIf { it.isNotBlank() }
            ?: studentProfile?.profileId?.takeIf { it.isNotBlank() }
            ?: return Result.success(emptyList())
        return try {
            val rows = studentApi.getApplications(
                studentIdEq = "eq.$studentId",
                select = Queries.APPLICATION_SELECT,
                order = "created_at.desc",
            )
            Result.success(rows)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Tek başvuru — Staj Kalite Puanı ekranı başlık bilgisi için. */
    suspend fun getApplicationById(applicationId: String): Result<ApplicationDto?> {
        if (applicationId.isBlank()) return Result.success(null)
        return try {
            Result.success(
                studentApi.getApplicationById(
                    idEq = "eq.$applicationId",
                    select = Queries.APPLICATION_SELECT,
                ).firstOrNull()
            )
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    fun hasSession(): Boolean = sessionManager.isLoggedIn
}
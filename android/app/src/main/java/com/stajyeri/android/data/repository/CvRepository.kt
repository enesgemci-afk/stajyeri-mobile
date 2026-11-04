package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ApiException
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.StudentCvDto
import com.stajyeri.android.data.remote.dto.StudentCvUpdate
import java.time.Instant

data class CvDraft(
    val fullName: String,
    val phone: String,
    val email: String,
    val city: String,
    val educationLevel: String,
    val fieldName: String,
    val schoolName: String,
    val about: String,
    val skills: List<String>,
    val experiences: List<String>,
)

/** API_CONTRACT.md §4.7 — öğrenci CV'si (kaydet / yükle). */
class CvRepository(
    private val studentApi: StudentApi,
    private val sessionManager: SessionManager,
) {

    suspend fun getCv(): Result<StudentCvDto?> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            val rows = studentApi.getCv(profileIdEq = "eq.$uid", select = Queries.CV_SELECT)
            Result.success(rows.firstOrNull())
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Varsa PATCH, yoksa POST (upsert mantığı — §4.7). */
    suspend fun saveCv(draft: CvDraft): Result<StudentCvDto> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        val update = StudentCvUpdate(
            profileId = uid,
            fullName = draft.fullName.trim(),
            phone = draft.phone.trim(),
            email = draft.email.trim(),
            city = draft.city.trim(),
            educationLevel = draft.educationLevel.trim(),
            fieldName = draft.fieldName.trim(),
            schoolName = draft.schoolName.trim(),
            about = draft.about.trim(),
            skills = draft.skills.map { it.trim() }.filter { it.isNotBlank() },
            experiences = draft.experiences.map { it.trim() }.filter { it.isNotBlank() },
            updatedAt = Instant.now().toString(),
        )

        return try {
            val existing = studentApi.getCv(profileIdEq = "eq.$uid", select = Queries.CV_SELECT).firstOrNull()
            val saved = try {
                if (existing != null && existing.id.isNotBlank()) {
                    studentApi.updateCv(idEq = "eq.${existing.id}", body = update)
                } else {
                    studentApi.createCv(body = update)
                }
            } catch (t: Throwable) {
                val error = ErrorMapper.from(t)
                // profile_id UNIQUE → insert 23505 verirse profile_id üzerinden güncelle
                if (error.apiCode != "23505") throw error
                studentApi.updateCvByProfile(profileIdEq = "eq.$uid", body = update)
            }
            Result.success(saved.firstOrNull() ?: StudentCvDto(profileId = uid, fullName = update.fullName))
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    fun hasSession(): Boolean = sessionManager.isLoggedIn
}
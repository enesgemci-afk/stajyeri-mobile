package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.JobApi
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.FavoriteInsert
import com.stajyeri.android.data.remote.dto.JobAlertDto
import com.stajyeri.android.data.remote.dto.JobAlertInsert
import com.stajyeri.android.data.remote.dto.JobPostDto

/** API_CONTRACT.md §4.3 + §4.6 — favoriler, iş uyarıları, eşleşen ilanlar. */
class FavoritesRepository(
    private val studentApi: StudentApi,
    private val jobApi: JobApi,
    private val applicationRepository: ApplicationRepository,
) {

    suspend fun getFavoriteJobs(): Result<List<JobPostDto>> {
        return try {
            val profile = applicationRepository.getStudentProfile().getOrElse { return Result.failure(it) }
            val studentId = studentIdOf(profile?.id, profile?.profileId) ?: return Result.success(emptyList())
            val favorites = studentApi.getFavorites(
                studentIdEq = "eq.$studentId",
                select = Queries.FAVORITE_SELECT,
            )
            val ids = favorites.map { it.jobId }.filter { it.isNotBlank() }
            if (ids.isEmpty()) return Result.success(emptyList())
            jobApi.getJobsByIds(
                idIn = ids.joinToString(",", prefix = "in.(", postfix = ")"),
                select = Queries.JOB_LIST_SELECT,
                order = "created_at.desc",
            ).let { Result.success(it) }
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun isFavorite(jobId: String): Result<Boolean> {
        return try {
            val profile = applicationRepository.getStudentProfile().getOrElse { return Result.failure(it) }
            val studentId = studentIdOf(profile?.id, profile?.profileId) ?: return Result.success(false)
            val favorites = studentApi.getFavorites(
                studentIdEq = "eq.$studentId",
                select = Queries.FAVORITE_SELECT,
            )
            Result.success(favorites.any { it.jobId == jobId })
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Favori ekler/çıkarır; yeni durumu (favori mi) döndürür. */
    suspend fun toggleFavorite(jobId: String, currentlyFavorite: Boolean): Result<Boolean> {
        val profile = applicationRepository.ensureStudentProfile(
            fieldName = null,
            educationLevel = null,
        ).getOrElse { return Result.failure(it) }
        val studentId = studentIdOf(profile.id, profile.profileId)
            ?: return Result.failure(ErrorMapper.from(IllegalStateException()))

        return try {
            if (currentlyFavorite) {
                studentApi.removeFavorite(studentIdEq = "eq.$studentId", jobIdEq = "eq.$jobId")
                Result.success(false)
            } else {
                studentApi.addFavorite(FavoriteInsert(jobId = jobId, studentId = studentId))
                Result.success(true)
            }
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun getAlerts(): Result<List<JobAlertDto>> {
        return try {
            val profile = applicationRepository.getStudentProfile().getOrElse { return Result.failure(it) }
            val studentId = studentIdOf(profile?.id, profile?.profileId) ?: return Result.success(emptyList())
            Result.success(
                studentApi.getJobAlerts(studentIdEq = "eq.$studentId", select = Queries.JOB_ALERT_SELECT)
            )
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun addAlert(fieldName: String?, city: String?): Result<Unit> {
        val profile = applicationRepository.ensureStudentProfile(
            fieldName = fieldName,
            educationLevel = null,
        ).getOrElse { return Result.failure(it) }
        val studentId = studentIdOf(profile.id, profile.profileId)
            ?: return Result.failure(ErrorMapper.from(IllegalStateException()))
        val insert = JobAlertInsert(
            studentId = studentId,
            fieldName = fieldName?.takeIf { it.isNotBlank() },
            city = city?.takeIf { it.isNotBlank() },
        )
        return try {
            try {
                studentApi.createJobAlert(insert)
            } catch (t: Throwable) {
                val error = ErrorMapper.from(t)
                if (error.apiCode != "23505") throw error
                // PK = student_id → öğrenci başına tek kayıt: mevcut kayıt güncellenir
                studentApi.updateJobAlert(studentIdEq = "eq.$studentId", body = insert)
            }
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** İş uyarısı öğrenci başına tek kayıt (PK = student_id) → tamamen kaldırılır. */
    suspend fun removeAlert(): Result<Unit> {
        val profile = applicationRepository.getStudentProfile().getOrElse { return Result.failure(it) }
        val studentId = studentIdOf(profile?.id, profile?.profileId) ?: return Result.success(Unit)
        return try {
            studentApi.deleteJobAlert(studentIdEq = "eq.$studentId")
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Son 30 günün (veya seçilen aralığın) eşleşen ilanları (§4.6). */
    suspend fun getMatchingJobs(
        fieldName: String?,
        city: String?,
        days: Int = 30,
        limit: Int = 9,
    ): Result<List<JobPostDto>> {
        return try {
            val since = java.time.Instant.now()
                .minus(days.toLong(), java.time.temporal.ChronoUnit.DAYS)
                .toString()
            Result.success(
                jobApi.getRecent(
                    isActive = "eq.true",
                    createdAtGte = "gte.$since",
                    select = Queries.JOB_LIST_SELECT,
                    order = "created_at.desc",
                    limit = limit.toString(),
                    fieldNameEq = fieldName?.takeIf { it.isNotBlank() }?.let { "eq.$it" },
                    cityEq = city?.takeIf { it.isNotBlank() }?.let { "eq.$it" },
                )
            )
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    private fun studentIdOf(id: String?, profileId: String?): String? =
        id?.takeIf { it.isNotBlank() } ?: profileId?.takeIf { it.isNotBlank() }
}
package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ApiException
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.EmployerApi
import com.stajyeri.android.data.remote.dto.EmployerApplicationDto
import com.stajyeri.android.data.remote.dto.EmployerApplicationStatusUpdate
import com.stajyeri.android.data.remote.dto.EmployerCompanyDto
import com.stajyeri.android.data.remote.dto.EmployerCompanyInsert
import com.stajyeri.android.data.remote.dto.EmployerCompanyUpdate
import com.stajyeri.android.data.remote.dto.EmployerJobDto
import com.stajyeri.android.data.remote.dto.EmployerJobInsert
import com.stajyeri.android.data.remote.dto.EmployerJobUpdate
import com.stajyeri.android.data.remote.dto.EmployerProfileDto

/**
 * İşveren Paneli — iki taraflı pazaryerinin işveren tarafı.
 *
 * Rakiplerin tamamı yalnızca "öğrenci ilan arar" modelinde çalışır; burada
 * işveren mobil uygulamadan ilanını yönetir ve başvurularını görür.
 *
 * Canlı veritabanı gerçeği (2026-12-16):
 *  - `company_details` / `job_posts` → tam CRUD çalışıyor.
 *  - `applications` → SELECT çalışıyor; UPDATE politikası **yok**.
 *    Bu yüzden [updateApplicationStatus] güncellemeden sonra satırı yeniden
 *    okur; durum değişmemişse hata döner (sessizce başarılı göstermez).
 */
class EmployerRepository(
    private val employerApi: EmployerApi,
    private val sessionManager: SessionManager,
) {

    /** Oturumdaki profilin rolü. */
    suspend fun getRole(): Result<String?> = try {
        val userId = sessionManager.userId
        if (userId.isNullOrBlank()) {
            Result.success(null)
        } else {
            Result.success(
                employerApi.getProfile(
                    idEq = "eq.$userId",
                    select = "id,user_type,full_name,phone",
                ).firstOrNull()?.userType
            )
        }
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    /** Kullanıcı profili (ad, telefon). */
    suspend fun getProfile(): Result<EmployerProfileDto?> = try {
        val userId = sessionManager.userId
        if (userId.isNullOrBlank()) {
            Result.success(null)
        } else {
            Result.success(
                employerApi.getProfile(
                    idEq = "eq.$userId",
                    select = "id,user_type,full_name,phone",
                ).firstOrNull()
            )
        }
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    // ---------- Şirket profili ----------

    suspend fun getCompany(): Result<EmployerCompanyDto?> = try {
        val userId = sessionManager.userId
        if (userId.isNullOrBlank()) {
            Result.success(null)
        } else {
            Result.success(
                employerApi.getCompany(
                    profileIdEq = "eq.$userId",
                    select = COMPANY_SELECT,
                    order = "created_at.desc",
                ).firstOrNull()
            )
        }
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    suspend fun createCompany(
        companyName: String,
        city: String,
        district: String,
        taxNumber: String?,
        industrialZone: String?,
        hasMasterTrainer: Boolean,
        website: String?,
    ): Result<EmployerCompanyDto> = try {
        val userId = sessionManager.userId
        if (userId.isNullOrBlank()) {
            Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        } else {
            val created = employerApi.createCompany(
                EmployerCompanyInsert(
                    profileId = userId,
                    companyName = companyName.trim(),
                    city = city.trim(),
                    district = district.trim(),
                    taxNumber = taxNumber?.trim()?.ifEmpty { null },
                    industrialZone = industrialZone?.trim()?.ifEmpty { null },
                    hasMasterTrainer = hasMasterTrainer,
                    website = website?.trim()?.ifEmpty { null },
                )
            )
            Result.success(
                created.firstOrNull()
                    ?: EmployerCompanyDto(companyName = companyName, city = city, district = district)
            )
        }
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    suspend fun updateCompany(
        companyId: String,
        companyName: String?,
        city: String?,
        district: String?,
        taxNumber: String?,
        industrialZone: String?,
        hasMasterTrainer: Boolean?,
        website: String?,
    ): Result<EmployerCompanyDto> = try {
        val updated = employerApi.updateCompany(
            idEq = "eq.$companyId",
            body = EmployerCompanyUpdate(
                companyName = companyName?.trim()?.ifEmpty { null },
                city = city?.trim()?.ifEmpty { null },
                district = district?.trim()?.ifEmpty { null },
                taxNumber = taxNumber?.trim()?.ifEmpty { null },
                industrialZone = industrialZone?.trim()?.ifEmpty { null },
                hasMasterTrainer = hasMasterTrainer,
                website = website?.trim()?.ifEmpty { null },
            ),
        )
        Result.success(updated.firstOrNull() ?: EmployerCompanyDto(id = companyId))
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    // ---------- İlanlar ----------

    suspend fun getJobs(companyId: String): Result<List<EmployerJobDto>> = try {
        if (companyId.isBlank()) {
            Result.success(emptyList())
        } else {
            Result.success(
                employerApi.getCompanyJobs(
                    companyIdEq = "eq.$companyId",
                    select = JOB_SELECT,
                    order = "created_at.desc",
                )
            )
        }
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    suspend fun createJob(
        companyId: String,
        title: String,
        description: String,
        fieldName: String,
        programType: String,
        city: String,
        district: String,
        quota: Int,
        hasShuttle: Boolean,
        hasLunch: Boolean,
        wageInfo: String?,
        active: Boolean,
    ): Result<EmployerJobDto> = try {
        val created = employerApi.createJob(
            EmployerJobInsert(
                companyId = companyId,
                title = title.trim(),
                description = description.trim(),
                fieldName = fieldName.trim(),
                programType = programType.trim(),
                city = city.trim(),
                district = district.trim(),
                quota = quota,
                hasShuttle = hasShuttle,
                hasLunch = hasLunch,
                wageInfo = wageInfo?.trim()?.ifEmpty { null },
                isActive = active,
            )
        )
        Result.success(created.firstOrNull() ?: EmployerJobDto(title = title, companyId = companyId))
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    suspend fun updateJob(
        jobId: String,
        title: String?,
        description: String?,
        fieldName: String?,
        programType: String?,
        city: String?,
        district: String?,
        quota: Int?,
        hasShuttle: Boolean?,
        hasLunch: Boolean?,
        wageInfo: String?,
        active: Boolean?,
    ): Result<EmployerJobDto> = try {
        val updated = employerApi.updateJob(
            idEq = "eq.$jobId",
            body = EmployerJobUpdate(
                title = title?.trim()?.ifEmpty { null },
                description = description?.trim(),
                fieldName = fieldName?.trim()?.ifEmpty { null },
                programType = programType?.trim()?.ifEmpty { null },
                city = city?.trim()?.ifEmpty { null },
                district = district?.trim()?.ifEmpty { null },
                quota = quota,
                hasShuttle = hasShuttle,
                hasLunch = hasLunch,
                wageInfo = wageInfo?.trim()?.ifEmpty { null },
                isActive = active,
            ),
        )
        Result.success(updated.firstOrNull() ?: EmployerJobDto(id = jobId))
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    suspend fun deleteJob(jobId: String): Result<Unit> = try {
        employerApi.deleteJob(idEq = "eq.$jobId")
        Result.success(Unit)
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    // ---------- Başvurular ----------

    suspend fun getApplications(companyId: String): Result<List<EmployerApplicationDto>> = try {
        if (companyId.isBlank()) {
            Result.success(emptyList())
        } else {
            Result.success(
                employerApi.getCompanyApplications(
                    companyIdEq = "eq.$companyId",
                    select = APPLICATION_SELECT,
                    order = "created_at.desc",
                )
            )
        }
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    /**
     * Başvuru durumunu günceller ve **doğrular**.
     *
     * Canlı DB'de `applications` UPDATE politikası bulunmadığı için PATCH
     * hata vermez; 0 satır döner. Bu yüzden işlem sonrası satır yeniden
     * okunur ve durum değişmemişse [Messages.EMPLOYER_STATUS_FORBIDDEN]
     * hatası üretilir — kullanıcıya "güncellendi" yalanı gösterilmez.
     */
    suspend fun updateApplicationStatus(
        applicationId: String,
        status: String,
    ): Result<Unit> = try {
        if (status !in AppConstants.applicationStatusValues) {
            Result.failure(ApiException(message = Messages.GENERIC))
        } else {
            employerApi.updateApplicationStatus(
                idEq = "eq.$applicationId",
                body = EmployerApplicationStatusUpdate(status = status),
            )
            val current = employerApi.getApplication(
                idEq = "eq.$applicationId",
                select = "id,status",
            ).firstOrNull()
            if (current?.status == status) {
                Result.success(Unit)
            } else {
                Result.failure(
                    ApiException(
                        httpCode = 403,
                        apiCode = "42501",
                        rawMessage = "applications UPDATE policy yok (0 satır)",
                        message = Messages.EMPLOYER_STATUS_FORBIDDEN,
                    )
                )
            }
        }
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }

    fun hasSession(): Boolean = sessionManager.isLoggedIn

    companion object {
        const val COMPANY_SELECT =
            "id,profile_id,company_name,tax_number,industrial_zone,city,district," +
                "has_master_trainer,website,company_logo_url,created_at"

        const val JOB_SELECT =
            "id,company_id,title,description,field_name,program_type,city,district," +
                "has_shuttle,has_lunch,quota,wage_info,is_active,created_at"

        const val APPLICATION_SELECT =
            "id,status,phone,message,created_at,responded_at,student_id," +
                "job_posts!inner(id,title,field_name,program_type,city,district)," +
                "student_profiles!inner(field_name,education_level,profiles(full_name,phone))"
    }
}

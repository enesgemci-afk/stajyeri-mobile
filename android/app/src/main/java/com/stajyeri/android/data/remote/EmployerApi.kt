package com.stajyeri.android.data.remote

import com.stajyeri.android.data.remote.dto.EmployerApplicationDto
import com.stajyeri.android.data.remote.dto.EmployerApplicationStatusUpdate
import com.stajyeri.android.data.remote.dto.EmployerCompanyDto
import com.stajyeri.android.data.remote.dto.EmployerCompanyInsert
import com.stajyeri.android.data.remote.dto.EmployerCompanyUpdate
import com.stajyeri.android.data.remote.dto.EmployerJobDto
import com.stajyeri.android.data.remote.dto.EmployerJobInsert
import com.stajyeri.android.data.remote.dto.EmployerJobUpdate
import com.stajyeri.android.data.remote.dto.EmployerProfileDto
import retrofit2.http.Body
import retrofit2.http.DELETE
import retrofit2.http.GET
import retrofit2.http.Headers
import retrofit2.http.PATCH
import retrofit2.http.POST
import retrofit2.http.Query

/**
 * İşveren paneli uçları (API_CONTRACT.md §3.5).
 *
 * Canlı veritabanı gerçeği (2026-12-16):
 *  - `company_details` ve `job_posts` → INSERT/UPDATE/DELETE **çalışıyor**.
 *  - `applications` → SELECT **çalışıyor** (herkese açık), ancak UPDATE
 *    politikası canlı DB'de **yok**; durum değişikliği 0 satırla döner.
 *    Bu yüzden durum güncellemesi yapıldıktan sonra satır yeniden okunur ve
 *    değişmemişse kullanıcıya dürüst bir mesaj gösterilir.
 */
interface EmployerApi {

    // ---------- profiles (rol) ----------

    @GET("rest/v1/profiles")
    suspend fun getProfile(
        @Query("id") idEq: String,
        @Query("select") select: String,
    ): List<EmployerProfileDto>

    // ---------- company_details ----------

    @GET("rest/v1/company_details")
    suspend fun getCompany(
        @Query("profile_id") profileIdEq: String,
        @Query("select") select: String,
        @Query("order") order: String,
    ): List<EmployerCompanyDto>

    @Headers("Prefer: return=representation")
    @POST("rest/v1/company_details")
    suspend fun createCompany(@Body body: EmployerCompanyInsert): List<EmployerCompanyDto>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/company_details")
    suspend fun updateCompany(
        @Query("id") idEq: String,
        @Body body: EmployerCompanyUpdate,
    ): List<EmployerCompanyDto>

    // ---------- job_posts ----------

    @GET("rest/v1/job_posts")
    suspend fun getCompanyJobs(
        @Query("company_id") companyIdEq: String,
        @Query("select") select: String,
        @Query("order") order: String,
    ): List<EmployerJobDto>

    @Headers("Prefer: return=representation")
    @POST("rest/v1/job_posts")
    suspend fun createJob(@Body body: EmployerJobInsert): List<EmployerJobDto>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/job_posts")
    suspend fun updateJob(
        @Query("id") idEq: String,
        @Body body: EmployerJobUpdate,
    ): List<EmployerJobDto>

    @Headers("Prefer: return=representation")
    @DELETE("rest/v1/job_posts")
    suspend fun deleteJob(@Query("id") idEq: String): List<EmployerJobDto>

    // ---------- applications ----------

    /** Gömülü filtre: `job_posts.company_id` → yalnızca kendi ilanlarına başvurular. */
    @GET("rest/v1/applications")
    suspend fun getCompanyApplications(
        @Query("job_posts.company_id") companyIdEq: String,
        @Query("select") select: String,
        @Query("order") order: String,
    ): List<EmployerApplicationDto>

    /** Tek başvuru — durum güncellemesinden sonra doğrulama için. */
    @GET("rest/v1/applications")
    suspend fun getApplication(
        @Query("id") idEq: String,
        @Query("select") select: String,
    ): List<EmployerApplicationDto>

    @Headers("Prefer: return=representation")
    @PATCH("rest/v1/applications")
    suspend fun updateApplicationStatus(
        @Query("id") idEq: String,
        @Body body: EmployerApplicationStatusUpdate,
    ): List<EmployerApplicationDto>
}

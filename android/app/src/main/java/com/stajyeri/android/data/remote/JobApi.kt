package com.stajyeri.android.data.remote

import com.stajyeri.android.data.remote.dto.ApplicationJobIdDto
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.data.remote.dto.NotifyEmployerRequest
import com.stajyeri.android.data.remote.dto.ResponseTimeRequest
import com.stajyeri.android.data.remote.dto.TrustScoreRequest
import kotlinx.serialization.json.JsonElement
import retrofit2.http.Body
import retrofit2.http.GET
import retrofit2.http.POST
import retrofit2.http.Query

/** PostgREST (rest/v1) ilan + RPC uçları — API_CONTRACT.md §2, §3, §4.1, §4.2, §4.6. */
interface JobApi {

    @GET("rest/v1/job_posts")
    suspend fun getJobs(
        @Query("is_active") isActive: String,
        @Query("select") select: String,
        @Query("order") order: String,
        @Query("limit") limit: String?,
    ): List<JobPostDto>

    @GET("rest/v1/job_posts")
    suspend fun getJobById(
        @Query("id") idEq: String,
        @Query("select") select: String,
    ): List<JobPostDto>

    @GET("rest/v1/job_posts")
    suspend fun getSimilarByField(
        @Query("field_name") fieldNameEq: String,
        @Query("id") idNeq: String,
        @Query("is_active") isActive: String,
        @Query("select") select: String,
        @Query("limit") limit: String?,
    ): List<JobPostDto>

    @GET("rest/v1/job_posts")
    suspend fun getSimilarByCity(
        @Query("city") cityEq: String,
        @Query("id") idNeq: String,
        @Query("is_active") isActive: String,
        @Query("select") select: String,
        @Query("limit") limit: String?,
    ): List<JobPostDto>

    @GET("rest/v1/job_posts")
    suspend fun getRecent(
        @Query("is_active") isActive: String,
        @Query("created_at") createdAtGte: String,
        @Query("select") select: String,
        @Query("order") order: String,
        @Query("limit") limit: String?,
        @Query("field_name") fieldNameEq: String?,
        @Query("city") cityEq: String?,
    ): List<JobPostDto>

    @GET("rest/v1/job_posts")
    suspend fun getJobsByIds(
        @Query("id") idIn: String,
        @Query("select") select: String,
        @Query("order") order: String,
    ): List<JobPostDto>

    @POST("rest/v1/rpc/get_company_trust_scores")
    suspend fun getCompanyTrustScores(@Body body: TrustScoreRequest): JsonElement

    @POST("rest/v1/rpc/get_company_response_time")
    suspend fun getCompanyResponseTime(@Body body: ResponseTimeRequest): JsonElement

    @POST("rest/v1/rpc/notify_employer_new_application")
    suspend fun notifyEmployerNewApplication(@Body body: NotifyEmployerRequest)

    /**
     * Başvuru sayısı (API_CONTRACT §4.1.1) — yalnızca `job_id` seçilir.
     * Kartlardaki sosyal kanıt **gerçek** veridir (sabit metin havuzu yok).
     */
    @GET("rest/v1/applications")
    suspend fun getApplicationJobIds(
        @Query("job_id") jobIdIn: String,
        @Query("select") select: String,
    ): List<ApplicationJobIdDto>
}
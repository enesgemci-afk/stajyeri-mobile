package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.JobApi
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.data.remote.dto.NotifyEmployerRequest
import com.stajyeri.android.data.remote.dto.ResponseTimeRequest
import com.stajyeri.android.data.remote.dto.TrustScoreRequest
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.doubleOrNull

/** `get_company_trust_scores` RPC sonucunun ekrana uygun hali. */
data class TrustScore(
    val scorePercent: Int?,
    val isVerified: Boolean?,
    val details: List<Pair<String, String>>,
) {
    companion object {
        fun empty() = TrustScore(scorePercent = null, isVerified = null, details = emptyList())
    }
}

/** `get_company_response_time` RPC sonucu — ortalama yanıt süresi (saat). */
data class CompanyResponseTime(val averageHours: Double?)

/** API_CONTRACT.md §4.1, §4.2, §4.6 — ilan listesi, detay, benzer ilanlar, güven skoru. */
class JobRepository(private val jobApi: JobApi) {

    suspend fun getActiveJobs(limit: Int? = null): Result<List<JobPostDto>> = safeCall {
        jobApi.getJobs(
            isActive = "eq.true",
            select = Queries.JOB_LIST_SELECT,
            order = "created_at.desc",
            limit = limit?.toString(),
        )
    }

    suspend fun getJob(jobId: String): Result<JobPostDto?> = safeCall {
        jobApi.getJobById(idEq = "eq.$jobId", select = Queries.JOB_DETAIL_SELECT).firstOrNull()
    }

    /**
     * Benzer ilanlar (§4.2): önce aynı `field_name`, yoksa aynı `city`; `neq id`, limit 6 → ilk 3.
     */
    suspend fun getSimilarJobs(
        jobId: String,
        fieldName: String?,
        city: String?,
    ): Result<List<JobPostDto>> = safeCall {
        val byField = if (!fieldName.isNullOrBlank()) {
            runCatching {
                jobApi.getSimilarByField(
                    fieldNameEq = "eq.$fieldName",
                    idNeq = "neq.$jobId",
                    isActive = "eq.true",
                    select = Queries.JOB_LIST_SELECT,
                    limit = "6",
                )
            }.getOrNull().orEmpty()
        } else {
            emptyList()
        }

        val candidates = if (byField.isNotEmpty()) {
            byField
        } else if (!city.isNullOrBlank()) {
            runCatching {
                jobApi.getSimilarByCity(
                    cityEq = "eq.$city",
                    idNeq = "neq.$jobId",
                    isActive = "eq.true",
                    select = Queries.JOB_LIST_SELECT,
                    limit = "6",
                )
            }.getOrNull().orEmpty()
        } else {
            emptyList()
        }

        candidates.filter { it.id != jobId }.take(3)
    }

    /** Favoriler + iş uyarısı ekranı için (§4.6): son 30 günün ilanları. */
    suspend fun getRecentJobs(
        days: Int = 30,
        fieldName: String? = null,
        city: String? = null,
        limit: Int = 9,
    ): Result<List<JobPostDto>> = safeCall {
        val since = java.time.Instant.now()
            .minus(days.toLong(), java.time.temporal.ChronoUnit.DAYS)
            .toString()
        jobApi.getRecent(
            isActive = "eq.true",
            createdAtGte = "gte.$since",
            select = Queries.JOB_LIST_SELECT,
            order = "created_at.desc",
            limit = limit.toString(),
            fieldNameEq = fieldName?.takeIf { it.isNotBlank() }?.let { "eq.$it" },
            cityEq = city?.takeIf { it.isNotBlank() }?.let { "eq.$it" },
        )
    }

    suspend fun getJobsByIds(jobIds: List<String>): Result<List<JobPostDto>> = safeCall {
        if (jobIds.isEmpty()) return@safeCall emptyList()
        val encoded = jobIds.joinToString(",", prefix = "in.(", postfix = ")")
        jobApi.getJobsByIds(
            idIn = encoded,
            select = Queries.JOB_LIST_SELECT,
            order = "created_at.desc",
        )
    }

    /** Güven skoru (RPC §3). Yanıt şeması esnek olduğu için toleranslı okunur. */
    suspend fun getCompanyTrustScore(companyId: String): Result<TrustScore> = safeCall {
        if (companyId.isBlank()) return@safeCall TrustScore.empty()
        val element = runCatching {
            jobApi.getCompanyTrustScores(TrustScoreRequest(companyId = companyId))
        }.getOrNull() ?: return@safeCall TrustScore.empty()

        val row: JsonObject = when (element) {
            is JsonArray -> element.firstOrNull() as? JsonObject
            is JsonObject -> element
            else -> null
        } ?: return@safeCall TrustScore.empty()

        parseTrustScore(row)
    }

    /** İşverene başvuru bildirimi (§4.4 adım 4) — hata yutulur. */
    suspend fun notifyEmployer(jobId: String) {
        runCatching { jobApi.notifyEmployerNewApplication(NotifyEmployerRequest(jobId = jobId)) }
    }

    /** Yanıt hızı rozeti için (§3, §4.2). */
    suspend fun getCompanyResponseTime(companyId: String): Result<CompanyResponseTime> = safeCall {
        if (companyId.isBlank()) return@safeCall CompanyResponseTime(null)
        val element = runCatching {
            jobApi.getCompanyResponseTime(ResponseTimeRequest(companyId = companyId))
        }.getOrNull() ?: return@safeCall CompanyResponseTime(null)
        parseResponseTime(element)
    }

    private fun parseResponseTime(element: JsonElement): CompanyResponseTime {
        val row: JsonObject? = when (element) {
            is JsonArray -> element.firstOrNull() as? JsonObject
            is JsonObject -> element
            else -> null
        }
        if (row != null) {
            val hours = listOf(
                "avg_response_hours",
                "average_response_hours",
                "response_time_hours",
                "response_hours",
                "avg_hours",
                "hours",
                "avg_response_time",
                "response_time",
            ).mapNotNull { key -> (row[key] as? JsonPrimitive)?.doubleOrNull }
                .firstOrNull()
            return CompanyResponseTime(hours)
        }
        return CompanyResponseTime((element as? JsonPrimitive)?.doubleOrNull)
    }

    private fun parseTrustScore(row: JsonObject): TrustScore {
        val labels = linkedMapOf(
            "score" to "Güven skoru",
            "trust_score" to "Güven skoru",
            "guven_skoru" to "Güven skoru",
            "avg_rating" to "Puan",
            "rating" to "Puan",
            "total_applications" to "Toplam başvuru",
            "application_count" to "Toplam başvuru",
            "accepted_count" to "Onaylı başvuru",
            "response_rate" to "Yanıt oranı",
            "avg_response_days" to "Ortalama yanıt süresi",
            "is_verified" to "Doğrulanmış işletme",
            "verified" to "Doğrulanmış işletme",
            "level" to "Seviye",
            "label" to "Durum",
        )

        val usedLabels = mutableSetOf<String>()
        val details = mutableListOf<Pair<String, String>>()
        labels.forEach { (key, label) ->
            val primitive = row[key] as? JsonPrimitive ?: return@forEach
            if (!usedLabels.add(label)) return@forEach
            val value = when {
                primitive.isString -> primitive.contentOrNull?.takeIf { it.isNotBlank() }
                primitive.booleanOrNull != null -> if (primitive.booleanOrNull == true) "Evet" else "Hayır"
                else -> primitive.contentOrNull?.takeIf { it.isNotBlank() }
            } ?: return@forEach
            details.add(label to value)
        }

        val rawScore = listOf("score", "trust_score", "guven_skoru", "avg_rating", "rating")
            .mapNotNull { key -> (row[key] as? JsonPrimitive)?.doubleOrNull }
            .firstOrNull()

        val scorePercent = rawScore?.let {
            when {
                it <= 1.0 -> Math.round(it * 100).toInt()
                it <= 100.0 -> Math.round(it).toInt()
                else -> null
            }
        }

        val verified = listOf("is_verified", "verified")
            .mapNotNull { key -> (row[key] as? JsonPrimitive)?.booleanOrNull }
            .firstOrNull()

        return TrustScore(scorePercent = scorePercent, isVerified = verified, details = details)
    }

    private suspend fun <T> safeCall(block: suspend () -> T): Result<T> = try {
        Result.success(block())
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }
}
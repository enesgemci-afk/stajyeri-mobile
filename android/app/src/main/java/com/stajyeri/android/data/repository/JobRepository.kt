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
import kotlinx.serialization.json.intOrNull

/**
 * `get_company_trust_scores` rozeti (RPC §3).
 *
 * Canlı şema doğrulandı: `trust_score` 0-5 ölçeği, `rating_count` int,
 * `badge` ∈ {none, bronze, silver, gold}. Ölçek en az 3 değerlendirme gerektirir.
 */
enum class TrustBadge {
    NONE, BRONZE, SILVER, GOLD;

    val label: String
        get() = when (this) {
            NONE -> "Değerlendirme bekleniyor"
            BRONZE -> "Bronz İşletme"
            SILVER -> "Gümüş İşletme"
            GOLD -> "Altın İşletme"
        }

    companion object {
        fun from(raw: String?): TrustBadge = when (raw?.trim()?.lowercase()) {
            "gold" -> GOLD
            "silver" -> SILVER
            "bronze" -> BRONZE
            else -> NONE
        }
    }
}

/** `get_company_trust_scores` RPC sonucunun ekrana uygun hali. */
data class TrustScore(
    /** 0-5 ölçeğindeki ortalama (null → henüz değerlendirme yok). */
    val score: Double?,
    /** 0-100 yüzde karşılığı (0-5 ölçeğinden). */
    val scorePercent: Int?,
    /** Değerlendiren öğrenci sayısı. */
    val ratingCount: Int,
    /** Rozet seviyesi. */
    val badge: TrustBadge,
    val isVerified: Boolean?,
    val details: List<Pair<String, String>>,
) {
    val hasRatings: Boolean get() = ratingCount > 0

    companion object {
        fun empty() = TrustScore(
            score = null,
            scorePercent = null,
            ratingCount = 0,
            badge = TrustBadge.NONE,
            isVerified = null,
            details = emptyList(),
        )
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

    /**
     * Gerçek başvuru sayısı (API_CONTRACT §4.1.1).
     *
     * Kartlardaki sosyal kanıt **gerçek** veridir: `applications` tablosundan
     * yalnızca `job_id` kolonu okunur (telefon/mesaj/doğum yılı asla seçilmez).
     * Görünen ilanların id'leri tek toplu istekte gönderilir.
     *
     * Hata veya boş yanıt → boş harita (kart sayı satırı gösterilmez).
     */
    suspend fun getApplicantCounts(jobIds: List<String>): Result<Map<String, Int>> = safeCall {
        if (jobIds.isEmpty()) return@safeCall emptyMap()
        val encoded = jobIds.joinToString(",", prefix = "in.(", postfix = ")")
        val rows = runCatching {
            jobApi.getApplicationJobIds(
                jobIdIn = encoded,
                select = Queries.APPLICATION_JOB_ID_SELECT,
            )
        }.getOrNull().orEmpty()

        rows.mapNotNull { it.jobId?.takeIf { id -> id.isNotBlank() } }
            .groupingBy { it }
            .eachCount()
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

    /**
     * RPC yanıtını çözer.
     *
     * ÖNEMLİ: `trust_score` 0-5 ölçeğindedir (canlı API ile doğrulandı).
     * Ölçek yüzdeye çevrilirken ×20 uygulanır; eski kod ×1 alıp "%4" gösteriyordu.
     * `rating_count` ve `badge` alanları da okunur — aksi halde rozet hiç görünmüyordu.
     */
    private fun parseTrustScore(row: JsonObject): TrustScore {
        val rawScore = (row["trust_score"] as? JsonPrimitive)?.doubleOrNull
            ?: listOf("score", "guven_skoru", "avg_rating", "rating")
                .mapNotNull { key -> (row[key] as? JsonPrimitive)?.doubleOrNull }
                .firstOrNull()

        val ratingCount = (row["rating_count"] as? JsonPrimitive)?.intOrNull
            ?: listOf("total_ratings", "rating_count", "reviews")
                .mapNotNull { key -> (row[key] as? JsonPrimitive)?.intOrNull }
                .firstOrNull()
            ?: 0

        val badge = TrustBadge.from((row["badge"] as? JsonPrimitive)?.contentOrNull)

        val scorePercent = rawScore?.let {
            when {
                it <= 0.0 -> 0
                it <= 5.0 -> Math.round(it * 20f).toInt()
                it <= 100.0 -> Math.round(it).toInt()
                else -> null
            }
        }

        val verified = listOf("is_verified", "verified")
            .mapNotNull { key -> (row[key] as? JsonPrimitive)?.booleanOrNull }
            .firstOrNull()
            ?: (badge == TrustBadge.GOLD || badge == TrustBadge.SILVER).takeIf { badge != TrustBadge.NONE }

        val details = buildList {
            if (ratingCount > 0) add("Değerlendiren öğrenci" to ratingCount.toString())
            rawScore?.let { add("Güven skoru" to formatScore(it)) }
            if (badge != TrustBadge.NONE) add("Rozet" to badge.label)
        }

        return TrustScore(
            score = rawScore,
            scorePercent = scorePercent,
            ratingCount = ratingCount,
            badge = badge,
            isVerified = verified,
            details = details,
        )
    }

    /** 4.0 → "4.0" (Türkçe locale'de ondalık ayırıcı virgül olmasın). */
    private fun formatScore(value: Double): String =
        String.format(java.util.Locale.US, "%.1f", value)

    private suspend fun <T> safeCall(block: suspend () -> T): Result<T> = try {
        Result.success(block())
    } catch (t: Throwable) {
        Result.failure(ErrorMapper.from(t))
    }
}
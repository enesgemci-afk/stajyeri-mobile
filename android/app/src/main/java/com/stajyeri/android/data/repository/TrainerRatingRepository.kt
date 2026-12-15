package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ApiException
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.TrainerRatingDto
import com.stajyeri.android.data.remote.dto.TrainerRatingInsert

/**
 * Dört kalite boyutunun ortalama dökümü.
 *
 * Gizlilik: yalnızca sayısal boyutlar toplanır. Yorum, öğrenci adı ve usta adı
 * ASLA toplulaştırılmaz — başka öğrencilere gösterilmez.
 */
data class QualityBreakdown(
    val safety: Double? = null,
    val educationQuality: Double? = null,
    val respect: Double? = null,
    val wageOrder: Double? = null,
    val recommendRatio: Double? = null,
    val count: Int = 0,
) {
    val hasData: Boolean get() = count > 0
}

/**
 * Staj Kalite Puanı (trainer_ratings).
 *
 * Akış: onaylanmış staj → öğrenci 4 boyutta 1-5 puan verir + yorum/tavsiye yazar
 * → `get_company_trust_scores` RPC'si bunları işletme güven skoruna dönüştürür.
 * Rakiplerin tamamı "başvuru"da durur; bu döngü staj bittikten sonra başlar.
 */
class TrainerRatingRepository(
    private val studentApi: StudentApi,
    private val sessionManager: SessionManager,
) {

    /** İşletmenin boyut dökümü (üye erişimi — RLS anon'a kapalı). */
    suspend fun getCompanyBreakdown(companyId: String): Result<QualityBreakdown> {
        if (companyId.isBlank()) return Result.success(QualityBreakdown())
        return try {
            val rows = studentApi.getCompanyRatings(
                companyIdEq = "eq.$companyId",
                select = Queries.TRAINER_RATING_DIMENSIONS_SELECT,
            )
            Result.success(breakdownOf(rows))
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Bu başvuru için mevcut değerlendirme (kendi kaydı). */
    suspend fun getMyRating(applicationId: String): Result<TrainerRatingDto?> {
        if (applicationId.isBlank()) return Result.success(null)
        return try {
            Result.success(
                studentApi.getRatingByApplication(
                    applicationIdEq = "eq.$applicationId",
                    select = Queries.MY_TRAINER_RATING_SELECT,
                ).firstOrNull()
            )
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Değerlendirmeyi kaydet. `application_id` UNIQUE → ikinci kayıt 23505. */
    suspend fun submit(rating: TrainerRatingInsert): Result<TrainerRatingDto> {
        return try {
            val created = studentApi.createTrainerRating(rating)
            Result.success(
                created.firstOrNull()
                    ?: TrainerRatingDto(
                        applicationId = rating.applicationId,
                        companyId = rating.companyId,
                        studentId = rating.studentId,
                        trainerName = rating.trainerName,
                        educationQuality = rating.educationQuality,
                        safety = rating.safety,
                        respect = rating.respect,
                        wageOrder = rating.wageOrder,
                        comment = rating.comment,
                        wouldRecommend = rating.wouldRecommend,
                    )
            )
        } catch (t: Throwable) {
            Result.failure(mapRatingError(t))
        }
    }

    private fun mapRatingError(t: Throwable): ApiException {
        val error = ErrorMapper.from(t)
        return when {
            error.apiCode == "23505" ->
                ApiException(
                    httpCode = error.httpCode,
                    apiCode = error.apiCode,
                    rawMessage = error.rawMessage,
                    message = Messages.RATING_ALREADY_EXISTS,
                    cause = t,
                )
            error.apiCode == "42501" || error.rawMessage.orEmpty().contains("row-level security") ->
                ApiException(
                    httpCode = error.httpCode,
                    apiCode = error.apiCode,
                    rawMessage = error.rawMessage,
                    message = Messages.RATING_ONLY_APPROVED,
                    cause = t,
                )
            else -> error
        }
    }

    private fun breakdownOf(rows: List<TrainerRatingDto>): QualityBreakdown {
        if (rows.isEmpty()) return QualityBreakdown()

        fun average(selector: (TrainerRatingDto) -> Int?): Double? {
            val values = rows.mapNotNull(selector)
            if (values.isEmpty()) return null
            return values.average()
        }

        val recommendCount = rows.count { it.wouldRecommend == true }
        return QualityBreakdown(
            safety = average { it.safety },
            educationQuality = average { it.educationQuality },
            respect = average { it.respect },
            wageOrder = average { it.wageOrder },
            recommendRatio = recommendCount.toDouble() / rows.size,
            count = rows.size,
        )
    }

    fun hasSession(): Boolean = sessionManager.isLoggedIn
}

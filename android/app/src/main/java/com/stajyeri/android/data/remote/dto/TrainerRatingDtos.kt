package com.stajyeri.android.data.remote.dto

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

/**
 * trainer_ratings satırı — Staj Kalite Puanı (API_CONTRACT.md §2).
 *
 * Şema (canlı API ile doğrulandı):
 * `id`, `application_id` (UNIQUE), `company_id`, `student_id`, `trainer_name`,
 * `safety` (int 1-5), `education_quality` (int 1-5), `respect` (int 1-5),
 * `wage_order` (int 1-5), `would_recommend` (bool), `comment`, `created_at`
 *
 * Dört boyut bilinçli olarak 3308 sayılı Kanun ekseninde seçildi:
 * güvenlik, öğretim kalitesi, saygı ve ücret düzeni.
 */
@Serializable
data class TrainerRatingDto(
    val id: String = "",
    @SerialName("application_id") val applicationId: String = "",
    @SerialName("company_id") val companyId: String = "",
    @SerialName("student_id") val studentId: String = "",
    @SerialName("trainer_name") val trainerName: String? = null,
    @SerialName("education_quality") val educationQuality: Int? = null,
    val safety: Int? = null,
    val respect: Int? = null,
    @SerialName("wage_order") val wageOrder: Int? = null,
    val comment: String? = null,
    @SerialName("would_recommend") val wouldRecommend: Boolean? = null,
    @SerialName("created_at") val createdAt: String? = null,
)

/** Yeni değerlendirme gövdesi — dört boyut zorunlu (NOT NULL). */
@Serializable
data class TrainerRatingInsert(
    @SerialName("application_id") val applicationId: String,
    @SerialName("company_id") val companyId: String,
    @SerialName("student_id") val studentId: String,
    @SerialName("trainer_name") val trainerName: String? = null,
    @SerialName("education_quality") val educationQuality: Int,
    val safety: Int,
    val respect: Int,
    @SerialName("wage_order") val wageOrder: Int,
    val comment: String? = null,
    @SerialName("would_recommend") val wouldRecommend: Boolean,
)

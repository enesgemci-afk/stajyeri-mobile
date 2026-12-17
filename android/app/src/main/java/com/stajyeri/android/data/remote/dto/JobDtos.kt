package com.stajyeri.android.data.remote.dto

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

/**
 * job_posts satırı (ilişkili company_details ile).
 * API_CONTRACT.md §2 / §4.1 / §4.2 select alanlarını kapsar.
 */
@Serializable
data class JobPostDto(
    val id: String = "",
    val title: String = "",
    val description: String? = null,
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("program_type") val programType: String? = null,
    val city: String? = null,
    val district: String? = null,
    @SerialName("has_shuttle") val hasShuttle: Boolean? = null,
    @SerialName("has_lunch") val hasLunch: Boolean? = null,
    val quota: Int? = null,
    @SerialName("wage_info") val wageInfo: String? = null,
    @SerialName("is_active") val isActive: Boolean? = null,
    @SerialName("created_at") val createdAt: String? = null,
    @SerialName("company_details") val company: CompanyDetailsDto? = null,
)

@Serializable
data class CompanyDetailsDto(
    val id: String? = null,
    @SerialName("company_name") val companyName: String? = null,
    @SerialName("has_master_trainer") val hasMasterTrainer: Boolean? = null,
    @SerialName("company_logo_url") val companyLogoUrl: String? = null,
    @SerialName("logo_url") val logoUrl: String? = null,
    @SerialName("logo_color") val logoColor: String? = null,
) {
    /** Logo için öncelikli görsel adresi (company_logo_url → logo_url). */
    val resolvedLogoUrl: String?
        get() = listOf(companyLogoUrl, logoUrl).firstOrNull { !it.isNullOrBlank() }
}

/** applications içinden gelen gömülü ilan (§4.5 select'i ile). */
@Serializable
data class JobPostNestedDto(
    val id: String = "",
    val title: String = "",
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("program_type") val programType: String? = null,
    val city: String? = null,
    val district: String? = null,
    @SerialName("created_at") val createdAt: String? = null,
    @SerialName("company_details") val company: CompanyDetailsDto? = null,
)

/**
 * Başvuru sayısı için `applications` satırının **yalnızca** `job_id` kolonu.
 * API_CONTRACT.md §4.1.1 — telefon/mesaj/doğum yılı hiçbir zaman okunmaz.
 */
@Serializable
data class ApplicationJobIdDto(
    @SerialName("job_id") val jobId: String? = null,
)
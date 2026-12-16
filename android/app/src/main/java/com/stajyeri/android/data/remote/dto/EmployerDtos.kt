package com.stajyeri.android.data.remote.dto

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// ---------- profiles (rol kontrolü) ----------

/** İşveren paneli için profil satırı — yalnızca rol ve iletişim alanları. */
@Serializable
data class EmployerProfileDto(
    val id: String = "",
    @SerialName("user_type") val userType: String? = null,
    @SerialName("full_name") val fullName: String? = null,
    val phone: String? = null,
)

// ---------- company_details ----------

@Serializable
data class EmployerCompanyDto(
    val id: String = "",
    @SerialName("profile_id") val profileId: String = "",
    @SerialName("company_name") val companyName: String? = null,
    @SerialName("tax_number") val taxNumber: String? = null,
    @SerialName("industrial_zone") val industrialZone: String? = null,
    val city: String? = null,
    val district: String? = null,
    @SerialName("has_master_trainer") val hasMasterTrainer: Boolean? = null,
    val website: String? = null,
    @SerialName("company_logo_url") val companyLogoUrl: String? = null,
    @SerialName("created_at") val createdAt: String? = null,
)

@Serializable
data class EmployerCompanyInsert(
    @SerialName("profile_id") val profileId: String,
    @SerialName("company_name") val companyName: String,
    val city: String,
    val district: String,
    @SerialName("tax_number") val taxNumber: String? = null,
    @SerialName("industrial_zone") val industrialZone: String? = null,
    @SerialName("has_master_trainer") val hasMasterTrainer: Boolean? = null,
    val website: String? = null,
)

@Serializable
data class EmployerCompanyUpdate(
    @SerialName("company_name") val companyName: String? = null,
    val city: String? = null,
    val district: String? = null,
    @SerialName("tax_number") val taxNumber: String? = null,
    @SerialName("industrial_zone") val industrialZone: String? = null,
    @SerialName("has_master_trainer") val hasMasterTrainer: Boolean? = null,
    val website: String? = null,
)

// ---------- job_posts (işverenin kendi ilanları) ----------

@Serializable
data class EmployerJobDto(
    val id: String = "",
    @SerialName("company_id") val companyId: String = "",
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
)

@Serializable
data class EmployerJobInsert(
    @SerialName("company_id") val companyId: String,
    val title: String,
    val description: String,
    @SerialName("field_name") val fieldName: String,
    @SerialName("program_type") val programType: String,
    val city: String,
    val district: String,
    val quota: Int,
    @SerialName("has_shuttle") val hasShuttle: Boolean,
    @SerialName("has_lunch") val hasLunch: Boolean,
    @SerialName("wage_info") val wageInfo: String? = null,
    @SerialName("is_active") val isActive: Boolean = true,
)

@Serializable
data class EmployerJobUpdate(
    val title: String? = null,
    val description: String? = null,
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("program_type") val programType: String? = null,
    val city: String? = null,
    val district: String? = null,
    val quota: Int? = null,
    @SerialName("has_shuttle") val hasShuttle: Boolean? = null,
    @SerialName("has_lunch") val hasLunch: Boolean? = null,
    @SerialName("wage_info") val wageInfo: String? = null,
    @SerialName("is_active") val isActive: Boolean? = null,
)

// ---------- applications (işverenin başvuruları) ----------

/** Başvuru içinden gömülü ilan. */
@Serializable
data class EmployerApplicationJobDto(
    val id: String = "",
    val title: String = "",
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("program_type") val programType: String? = null,
    val city: String? = null,
    val district: String? = null,
)

/** Başvuru içinden gömülü öğrenci profili. */
@Serializable
data class EmployerApplicationStudentDto(
    @SerialName("field_name") val fieldName: String? = null,
    @SerialName("education_level") val educationLevel: String? = null,
    val profiles: EmployerStudentProfileDto? = null,
)

@Serializable
data class EmployerStudentProfileDto(
    @SerialName("full_name") val fullName: String? = null,
    val phone: String? = null,
)

@Serializable
data class EmployerApplicationDto(
    val id: String = "",
    val status: String? = null,
    val phone: String? = null,
    val message: String? = null,
    @SerialName("created_at") val createdAt: String? = null,
    @SerialName("responded_at") val respondedAt: String? = null,
    @SerialName("student_id") val studentId: String? = null,
    @SerialName("job_posts") val job: EmployerApplicationJobDto? = null,
    @SerialName("student_profiles") val student: EmployerApplicationStudentDto? = null,
)

/** Başvuru durum güncelleme gövdesi. */
@Serializable
data class EmployerApplicationStatusUpdate(
    val status: String,
    @SerialName("responded_at") val respondedAt: String? = null,
)

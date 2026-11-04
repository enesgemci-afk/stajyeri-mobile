package com.stajyeri.android.data.remote.dto

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

// ---------- GoTrue (auth/v1) ----------

@Serializable
data class SignupData(
    @SerialName("full_name") val fullName: String = "",
)

@Serializable
data class SignupRequest(
    val email: String,
    val password: String,
    val data: SignupData = SignupData(),
)

@Serializable
data class LoginRequest(
    val email: String,
    val password: String,
)

@Serializable
data class RefreshRequest(
    @SerialName("refresh_token") val refreshToken: String,
)

@Serializable
data class RecoverRequest(
    val email: String,
    @SerialName("redirect_to") val redirectTo: String? = null,
)

@Serializable
data class AuthUserDto(
    val id: String = "",
    val email: String? = null,
    @SerialName("user_metadata") val userMetadata: UserMetadataDto? = null,
    @SerialName("created_at") val createdAt: String? = null,
)

@Serializable
data class UserMetadataDto(
    @SerialName("full_name") val fullName: String? = null,
)

@Serializable
data class AuthSessionResponse(
    @SerialName("access_token") val accessToken: String? = null,
    @SerialName("refresh_token") val refreshToken: String? = null,
    @SerialName("expires_in") val expiresIn: Long? = null,
    @SerialName("token_type") val tokenType: String? = null,
    val user: AuthUserDto? = null,
)

// ---------- profiles ----------

@Serializable
data class ProfileUpsert(
    val id: String,
    @SerialName("full_name") val fullName: String = "",
    @SerialName("user_type") val userType: String = "student",
    val phone: String? = null,
)

@Serializable
data class ProfileUpdate(
    @SerialName("full_name") val fullName: String? = null,
    val phone: String? = null,
)

@Serializable
data class ProfileDto(
    val id: String = "",
    @SerialName("full_name") val fullName: String? = null,
    val phone: String? = null,
    @SerialName("user_type") val userType: String? = null,
    @SerialName("avatar_url") val avatarUrl: String? = null,
    @SerialName("created_at") val createdAt: String? = null,
    @SerialName("is_admin") val isAdmin: Boolean? = null,
    @SerialName("premium_until") val premiumUntil: String? = null,
)
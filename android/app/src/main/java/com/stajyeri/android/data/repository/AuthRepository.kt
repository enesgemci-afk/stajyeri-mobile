package com.stajyeri.android.data.repository

import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.ApiException
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.AuthApi
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.AuthUserDto
import com.stajyeri.android.data.remote.dto.LoginRequest
import com.stajyeri.android.data.remote.dto.ProfileUpsert
import com.stajyeri.android.data.remote.dto.RecoverRequest
import com.stajyeri.android.data.remote.dto.SignupData
import com.stajyeri.android.data.remote.dto.SignupRequest
import com.stajyeri.android.data.remote.dto.StudentProfileInsert
import com.stajyeri.android.data.remote.dto.StudentProfileUpdate

data class SignupResult(
    val userId: String,
    val needsEmailConfirmation: Boolean,
)

/** API_CONTRACT.md §1 — GoTrue akışları + kayıt sonrası profil tamamlama. */
class AuthRepository(
    private val authApi: AuthApi,
    private val studentApi: StudentApi,
    private val sessionManager: SessionManager,
) {

    val isLoggedIn: Boolean get() = sessionManager.isLoggedIn

    val uid: String?
        get() = sessionManager.uid

    val storedEmail: String? get() = sessionManager.email

    val storedFullName: String? get() = sessionManager.fullName

    suspend fun login(email: String, password: String): Result<AuthUserDto> {
        return try {
            val response = authApi.login(LoginRequest(email = email.trim(), password = password))
            val token = response.accessToken?.takeIf { it.isNotBlank() }
            if (token == null) {
                return Result.failure(
                    ApiException(message = Messages.EMAIL_NOT_CONFIRMED)
                )
            }
            val userId = response.user?.id.orEmpty()
            sessionManager.saveSession(
                accessToken = token,
                refreshToken = response.refreshToken,
                uid = userId.ifBlank { null },
                email = response.user?.email ?: email.trim(),
                fullName = response.user?.userMetadata?.fullName,
            )
            Result.success(response.user ?: AuthUserDto(id = userId))
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun signup(
        fullName: String,
        email: String,
        password: String,
        schoolName: String? = null,
    ): Result<SignupResult> {
        return try {
            val response = authApi.signup(
                SignupRequest(
                    email = email.trim(),
                    password = password,
                    data = SignupData(fullName = fullName.trim()),
                )
            )
            val userId = response.user?.id.orEmpty()
            val token = response.accessToken?.takeIf { it.isNotBlank() }

            if (token == null || userId.isBlank()) {
                // E-posta doğrulaması gerekiyor: oturum açılmadı.
                return Result.success(SignupResult(userId = userId, needsEmailConfirmation = true))
            }

            sessionManager.saveSession(
                accessToken = token,
                refreshToken = response.refreshToken,
                uid = userId,
                email = email.trim(),
                fullName = fullName.trim(),
            )

            // Kayıt sonrası profil tamamlama (API_CONTRACT.md §1)
            runCatching {
                studentApi.upsertProfile(
                    ProfileUpsert(
                        id = userId,
                        fullName = fullName.trim(),
                        userType = AppConstants.USER_TYPE_STUDENT,
                    )
                )
            }

            // Okul adı → student_profiles.school_name (kayıt formundan)
            val school = schoolName?.trim().orEmpty()
            if (school.isNotBlank()) {
                runCatching {
                    val existing = studentApi.getStudentProfile(
                        profileIdEq = "eq.$userId",
                        select = Queries.STUDENT_PROFILE_SELECT,
                    ).firstOrNull()
                    if (existing == null) {
                        studentApi.createStudentProfile(
                            StudentProfileInsert(
                                profileId = userId,
                                fieldName = null,
                                educationLevel = null,
                                schoolName = school,
                            )
                        )
                    } else {
                        studentApi.updateStudentProfile(
                            idEq = "eq.${existing.id}",
                            body = StudentProfileUpdate(schoolName = school),
                        )
                    }
                }
            }

            Result.success(SignupResult(userId = userId, needsEmailConfirmation = false))
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun recover(email: String): Result<Unit> {
        return try {
            authApi.recover(RecoverRequest(email = email.trim(), redirectTo = null))
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun logout(): Result<Unit> {
        return try {
            runCatching { authApi.logout() }
            sessionManager.clear()
            Result.success(Unit)
        } catch (t: Throwable) {
            sessionManager.clear()
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Giriş yapılmış kullanıcı için profiles kaydını garantiye alır. */
    suspend fun ensureProfile(fullName: String? = null): Result<Unit> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            studentApi.upsertProfile(
                ProfileUpsert(
                    id = uid,
                    fullName = fullName ?: sessionManager.fullName.orEmpty(),
                    userType = AppConstants.USER_TYPE_STUDENT,
                )
            )
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    fun clearSession() {
        sessionManager.clear()
    }
}
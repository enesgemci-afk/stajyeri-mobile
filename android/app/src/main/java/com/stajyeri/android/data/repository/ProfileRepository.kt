package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ApiException
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.ProfileDto
import com.stajyeri.android.data.remote.dto.ProfileUpdate

/** Kullanıcı profili (profiles) işlemleri. */
class ProfileRepository(
    private val studentApi: StudentApi,
    private val sessionManager: SessionManager,
) {

    suspend fun getProfile(): Result<ProfileDto?> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            val rows = studentApi.getProfile(idEq = "eq.$uid", select = Queries.PROFILE_SELECT)
            Result.success(rows.firstOrNull())
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun updateProfile(fullName: String?, phone: String?): Result<Unit> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            studentApi.updateProfile(
                idEq = "eq.$uid",
                body = ProfileUpdate(
                    fullName = fullName?.trim()?.takeIf { it.isNotBlank() },
                    phone = phone?.trim()?.takeIf { it.isNotBlank() },
                ),
            )
            if (!fullName.isNullOrBlank() || !phone.isNullOrBlank()) {
                sessionManager.saveProfile(
                    fullName = fullName?.trim() ?: sessionManager.fullName,
                    email = sessionManager.email,
                )
            }
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    val fullName: String? get() = sessionManager.fullName
    val email: String? get() = sessionManager.email
}
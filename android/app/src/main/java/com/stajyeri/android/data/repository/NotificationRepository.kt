package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.core.ApiException
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.NotificationDto
import com.stajyeri.android.data.remote.dto.NotificationReadUpdate

/** API_CONTRACT.md §4.8 — bildirimler. */
class NotificationRepository(
    private val studentApi: StudentApi,
    private val sessionManager: SessionManager,
) {

    suspend fun getNotifications(): Result<List<NotificationDto>> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            Result.success(
                studentApi.getNotifications(
                    profileIdEq = "eq.$uid",
                    select = Queries.NOTIFICATION_SELECT,
                    order = "created_at.desc",
                )
            )
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Okunmamış bildirim sayısı (HEAD + `Prefer: count=exact`, §4.8). */
    suspend fun getUnreadCount(): Result<Int> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            val response = studentApi.getUnreadCount(
                profileIdEq = "eq.$uid",
                select = Queries.NOTIFICATION_COUNT_SELECT,
                isReadEq = "eq.false",
                head = "true",
                prefer = "count=exact",
            )
            val total = response.headers()["content-range"]
                ?.substringAfterLast("/")
                ?.trim()
                ?.toIntOrNull()
            if (total != null) {
                Result.success(total)
            } else {
                val bodyCount = response.body()?.size ?: 0
                Result.success(bodyCount)
            }
        } catch (t: Throwable) {
            // Yedek yol: liste üzerinden say
            runCatching {
                studentApi.getNotifications(
                    profileIdEq = "eq.$uid",
                    select = Queries.NOTIFICATION_SELECT,
                    order = "created_at.desc",
                ).count { it.isRead != true }
            }.fold(
                onSuccess = { Result.success(it) },
                onFailure = { Result.failure(ErrorMapper.from(t)) },
            )
        }
    }

    suspend fun markRead(id: String): Result<Unit> {
        return try {
            studentApi.markNotificationRead(
                idEq = "eq.$id",
                body = NotificationReadUpdate(isRead = true),
            )
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun markAllRead(): Result<Unit> {
        val uid = sessionManager.uid ?: return Result.failure(ApiException(message = Messages.SESSION_REQUIRED))
        return try {
            studentApi.markAllNotificationsRead(
                profileIdEq = "eq.$uid",
                isReadEq = "eq.false",
                body = NotificationReadUpdate(isRead = true),
            )
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    fun hasSession(): Boolean = sessionManager.isLoggedIn
}
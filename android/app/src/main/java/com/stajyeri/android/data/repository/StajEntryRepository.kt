package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ApiException
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.StudentApi
import com.stajyeri.android.data.remote.dto.StajEntryDto
import com.stajyeri.android.data.remote.dto.StajEntryInsert
import com.stajyeri.android.data.remote.dto.StajEntryUpdate
import java.time.LocalDate

/**
 * Staj Defteri (staj_entries).
 *
 * `UNIQUE(application_id, entry_date)` → aynı güne ikinci kayıt 23505.
 * INSERT yalnızca başvuru `status = 'approved'` iken çalışır (RLS).
 */
class StajEntryRepository(
    private val studentApi: StudentApi,
    private val sessionManager: SessionManager,
) {

    suspend fun getEntries(applicationId: String): Result<List<StajEntryDto>> {
        if (applicationId.isBlank()) return Result.success(emptyList())
        return try {
            Result.success(
                studentApi.getStajEntries(
                    applicationIdEq = "eq.$applicationId",
                    select = Queries.STAJ_ENTRY_SELECT,
                    order = "entry_date.desc",
                )
            )
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    suspend fun addEntry(
        applicationId: String,
        studentId: String,
        entryDate: String,
        workDone: String,
        hours: Int?,
    ): Result<StajEntryDto> {
        if (workDone.isBlank()) {
            return Result.failure(ApiException(message = Messages.STAJ_ENTRY_WORK_REQUIRED))
        }
        val normalizedDate = normalizeDate(entryDate)
            ?: return Result.failure(ApiException(message = Messages.STAJ_ENTRY_DATE_REQUIRED))

        return try {
            val created = studentApi.createStajEntry(
                StajEntryInsert(
                    applicationId = applicationId,
                    studentId = studentId,
                    entryDate = normalizedDate,
                    workDone = workDone.trim(),
                    hours = hours,
                )
            )
            Result.success(
                created.firstOrNull()
                    ?: StajEntryDto(
                        applicationId = applicationId,
                        studentId = studentId,
                        entryDate = normalizedDate,
                        workDone = workDone.trim(),
                        hours = hours,
                    )
            )
        } catch (t: Throwable) {
            Result.failure(mapEntryError(t))
        }
    }

    suspend fun updateEntry(
        entryId: String,
        entryDate: String?,
        workDone: String?,
        hours: Int?,
    ): Result<StajEntryDto> {
        if (workDone != null && workDone.isBlank()) {
            return Result.failure(ApiException(message = Messages.STAJ_ENTRY_WORK_REQUIRED))
        }
        val normalizedDate = entryDate?.let { normalizeDate(it) }
        if (entryDate != null && normalizedDate == null) {
            return Result.failure(ApiException(message = Messages.STAJ_ENTRY_DATE_REQUIRED))
        }
        return try {
            val updated = studentApi.updateStajEntry(
                idEq = "eq.$entryId",
                body = StajEntryUpdate(
                    entryDate = normalizedDate,
                    workDone = workDone?.trim(),
                    hours = hours,
                ),
            )
            Result.success(updated.firstOrNull() ?: StajEntryDto(id = entryId))
        } catch (t: Throwable) {
            Result.failure(mapEntryError(t))
        }
    }

    suspend fun deleteEntry(entryId: String): Result<Unit> {
        return try {
            studentApi.deleteStajEntry(idEq = "eq.$entryId")
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    private fun mapEntryError(t: Throwable): ApiException {
        val error = ErrorMapper.from(t)
        return when {
            error.apiCode == "23505" ->
                ApiException(
                    httpCode = error.httpCode,
                    apiCode = error.apiCode,
                    rawMessage = error.rawMessage,
                    message = Messages.STAJ_ENTRY_DUPLICATE,
                    cause = t,
                )
            error.apiCode == "42501" || error.rawMessage.orEmpty().contains("row-level security") ->
                ApiException(
                    httpCode = error.httpCode,
                    apiCode = error.apiCode,
                    rawMessage = error.rawMessage,
                    message = Messages.STAJ_ENTRY_ONLY_APPROVED,
                    cause = t,
                )
            else -> error
        }
    }

    /** YYYY-MM-DD biçimini doğrular (date kolonu). */
    private fun normalizeDate(value: String): String? = try {
        LocalDate.parse(value.trim()).toString()
    } catch (e: Exception) {
        null
    }

    fun hasSession(): Boolean = sessionManager.isLoggedIn
}
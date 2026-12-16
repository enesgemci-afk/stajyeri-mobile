package com.stajyeri.android.data.repository

import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.local.LocalFavoritesStore
import com.stajyeri.android.data.local.LocalJobAlert
import com.stajyeri.android.data.remote.JobApi
import com.stajyeri.android.data.remote.Queries
import com.stajyeri.android.data.remote.dto.JobPostDto

/**
 * Favoriler + iş uyarısı — **local-first** (API_CONTRACT.md §4.3, §4.6, §8).
 *
 * Canlı veritabanı gerçeği (2026-12-16): `favorites` ve `job_alerts`
 * tabloları **yok** (PostgREST 404 / PGRST205). Önceki sürüm bu tablolara
 * yazıyordu ve üretimde hata ekranı gösteriyordu. Artık:
 *  - favori ilan id'leri ve iş uyarısı **cihazda** saklanır
 *    (`LocalFavoritesStore` → SharedPreferences),
 *  - ilan detayleri yine de canlı `job_posts` tablosundan okunur.
 *
 * Böylece özellik hem çevrimiçi hem çevrimdışı çalışır ve sessizce bozulmaz.
 */
class FavoritesRepository(
    private val jobApi: JobApi,
    private val localStore: LocalFavoritesStore,
    private val sessionManager: SessionManager,
) {

    /** Oturum kapsamı: `profiles.id`; giriş yoksa misafir kapsamı. */
    private fun scope(): String {
        val scope = sessionManager.userId?.takeIf { it.isNotBlank() }
            ?: LocalFavoritesStore.GUEST_SCOPE
        localStore.mergeGuestInto(scope)
        return scope
    }

    /** Favori ilanların tam listesi (detaylar `job_posts`'tan okunur). */
    suspend fun getFavoriteJobs(): Result<List<JobPostDto>> {
        return try {
            val ids = localStore.favoriteJobIds(scope())
            if (ids.isEmpty()) {
                Result.success(emptyList())
            } else {
                val jobs = jobApi.getJobsByIds(
                    idIn = ids.joinToString(",", prefix = "in.(", postfix = ")"),
                    select = Queries.JOB_LIST_SELECT,
                    order = "created_at.desc",
                )
                Result.success(jobs)
            }
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** İlan favorilerde mi? */
    suspend fun isFavorite(jobId: String): Result<Boolean> {
        return try {
            Result.success(localStore.favoriteJobIds(scope()).contains(jobId))
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Favori ekler/çıkarır; yeni durumu (favori mi) döndürür. */
    suspend fun toggleFavorite(jobId: String, currentlyFavorite: Boolean): Result<Boolean> {
        return try {
            val next = !currentlyFavorite
            localStore.setFavorite(scope(), jobId, next)
            Result.success(next)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Kayıtlı iş uyarısı (en fazla 1 kayıt). */
    suspend fun getAlerts(): Result<List<LocalJobAlert>> {
        return try {
            val alert = localStore.alert(scope())
            Result.success(if (alert != null) listOf(alert) else emptyList())
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /**
     * İş uyarısını kaydeder. Alan ve şehir boşsa uyarı kaldırılır
     * (uyarıyı kapatmakla aynı davranış).
     */
    suspend fun addAlert(fieldName: String?, city: String?): Result<Unit> {
        return try {
            val field = fieldName?.trim()?.takeIf { it.isNotEmpty() }
            val selectedCity = city?.trim()?.takeIf { it.isNotEmpty() }
            val scope = scope()
            if (field == null && selectedCity == null) {
                localStore.removeAlert(scope)
            } else {
                localStore.saveAlert(scope, field, selectedCity)
            }
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** İş uyarısını kaldırır. */
    suspend fun removeAlert(): Result<Unit> {
        return try {
            localStore.removeAlert(scope())
            Result.success(Unit)
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }

    /** Son 30 günün (veya seçilen aralığın) eşleşen ilanları (§4.6). */
    suspend fun getMatchingJobs(
        fieldName: String?,
        city: String?,
        days: Int = 30,
        limit: Int = 9,
    ): Result<List<JobPostDto>> {
        return try {
            val since = java.time.Instant.now()
                .minus(days.toLong(), java.time.temporal.ChronoUnit.DAYS)
                .toString()
            Result.success(
                jobApi.getRecent(
                    isActive = "eq.true",
                    createdAtGte = "gte.$since",
                    select = Queries.JOB_LIST_SELECT,
                    order = "created_at.desc",
                    limit = limit.toString(),
                    fieldNameEq = fieldName?.takeIf { it.isNotBlank() }?.let { "eq.$it" },
                    cityEq = city?.takeIf { it.isNotBlank() }?.let { "eq.$it" },
                )
            )
        } catch (t: Throwable) {
            Result.failure(ErrorMapper.from(t))
        }
    }
}

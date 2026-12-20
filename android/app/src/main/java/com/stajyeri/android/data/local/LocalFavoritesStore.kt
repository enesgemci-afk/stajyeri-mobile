package com.stajyeri.android.data.local

import android.content.Context
import org.json.JSONArray

/**
 * Cihazda saklanan favoriler + iş uyarısı (local-first).
 *
 * Canlı veritabanı gerçeği (2026-12-16): `favorites` ve `job_alerts`
 * tabloları **yok** (PostgREST 404 / PGRST205). Bu yüzden favoriler ve iş
 * uyarısı cihazda saklanır; ilan detayları yine de `job_posts` tablosundan
 * okunur (API_CONTRACT.md §4.3, §4.6, §8).
 *
 * Kapsam (scope): oturumdaki `profiles.id`; giriş yoksa [GUEST_SCOPE].
 * Giriş yapıldığında misafir kapsamındaki favoriler otomatik birleştirilir.
 */
class LocalFavoritesStore(context: Context) {

    private val prefs: android.content.SharedPreferences = context.applicationContext
        .getSharedPreferences(PREFS_NAME, android.content.Context.MODE_PRIVATE)

    // ---------- Favoriler ----------

    /** Favori ilan id'leri (en yeni en başta). */
    fun favoriteJobIds(scope: String): List<String> {
        val raw = prefs.getString(keyIds(scope), null) ?: return emptyList()
        return runCatching {
            val array = JSONArray(raw)
            (0 until array.length())
                .map { array.getString(it) }
                .filter { it.isNotBlank() }
        }.getOrDefault(emptyList())
    }

    /** Favori ekler/çıkarır. */
    fun setFavorite(scope: String, jobId: String, isFavorite: Boolean) {
        val ids = favoriteJobIds(scope).toMutableList()
        if (isFavorite) {
            if (!ids.contains(jobId)) ids.add(0, jobId)
        } else {
            ids.remove(jobId)
        }
        writeIds(scope, ids)
    }

    // ---------- İş uyarısı ----------

    /** Kayıtlı iş uyarısı (varsa). */
    fun alert(scope: String): LocalJobAlert? {
        val field = prefs.getString(keyAlertField(scope), null)
        val city = prefs.getString(keyAlertCity(scope), null)
        if (field.isNullOrBlank() && city.isNullOrBlank()) return null
        return LocalJobAlert(
            fieldName = field?.ifBlank { null },
            city = city?.ifBlank { null },
        )
    }

    /** İş uyarısını kaydeder (alan/şehir boşsa uyarı kapalı sayılır). */
    fun saveAlert(scope: String, fieldName: String?, city: String?) {
        prefs.edit()
            .putString(keyAlertField(scope), fieldName?.trim().orEmpty())
            .putString(keyAlertCity(scope), city?.trim().orEmpty())
            .apply()
    }

    /** İş uyarısını kaldırır. */
    fun removeAlert(scope: String) {
        prefs.edit()
            .remove(keyAlertField(scope))
            .remove(keyAlertCity(scope))
            .apply()
    }

    // ---------- Misafir → hesap geçişinde birleştirme ----------

    /**
     * Giriş yapılmadan kaydedilen (misafir kapsamındaki) favoriler ve iş
     * uyarısını, giriş yapılan hesabın kapsamına taşır.
     */
    fun mergeGuestInto(scope: String) {
        if (scope == GUEST_SCOPE) return
        val guestIds = favoriteJobIds(GUEST_SCOPE)
        if (guestIds.isNotEmpty()) {
            val merged = (favoriteJobIds(scope) + guestIds).distinct()
            writeIds(scope, merged)
            writeIds(GUEST_SCOPE, emptyList())
        }
        val guestAlert = alert(GUEST_SCOPE)
        if (guestAlert != null && alert(scope) == null) {
            saveAlert(scope, guestAlert.fieldName, guestAlert.city)
            removeAlert(GUEST_SCOPE)
        }
    }

    private fun writeIds(scope: String, ids: List<String>) {
        val array = JSONArray()
        ids.forEach { array.put(it) }
        prefs.edit().putString(keyIds(scope), array.toString()).apply()
    }

    private fun keyIds(scope: String) = "fav_ids_$scope"
    private fun keyAlertField(scope: String) = "alert_field_$scope"
    private fun keyAlertCity(scope: String) = "alert_city_$scope"

    /**
     * Tüm favorileri ve iş uyarılarını siler — hesap silme akışında
     * çağrılır (Apple 5.1.1(v)). Tüm kapsamlar (misafir dahil) temizlenir.
     */
    fun clearAll() {
        prefs.edit().clear().apply()
    }

    companion object {
        private const val PREFS_NAME = "stajyeri_local_favorites"

        /** Giriş yapılmamış kullanıcılar için kapsam anahtarı. */
        const val GUEST_SCOPE = "guest"
    }
}

/** Cihazda saklanan iş uyarısı. */
data class LocalJobAlert(
    val fieldName: String? = null,
    val city: String? = null,
)

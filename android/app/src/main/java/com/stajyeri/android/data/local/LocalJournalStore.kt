package com.stajyeri.android.data.local

import android.content.Context
import org.json.JSONArray

/**
 * Staj Defteri cihaz ayarları — **local-first**.
 *
 * Canlı veritabanı gerçeği (2026-12-17): `staj_entries` tablosu **var**
 * (günlük kayıtlar sunucuda), ancak "izin günü" ve "hedef saat" kavramları
 * **yok**. Bu iki ayar cihazda saklanır — favorilerle aynı desen
 * (`LocalFavoritesStore`), kapsam = `application_id`.
 *
 * İzin günü: "bu gün çalışmadım" — eksik gün listesinden işaretlenir ve
 * listeden çıkar. Hedef saat: öğrencinin okulundan öğrendiği süre; uygulama
 * kanuni sayı uydurmaz.
 *
 * Sözleşme: `shared/JOURNAL_RULES.md` §4.
 */
class LocalJournalStore(context: Context) {

    private val prefs: android.content.SharedPreferences = context.applicationContext
        .getSharedPreferences(PREFS_NAME, android.content.Context.MODE_PRIVATE)

    // ---------- İzin günleri ----------

    /** İzin günleri (YYYY-MM-DD). */
    fun excusedDates(scope: String): List<String> {
        val raw = prefs.getString(keyExcused(scope), null) ?: return emptyList()
        return runCatching {
            val array = JSONArray(raw)
            (0 until array.length())
                .map { array.getString(it) }
                .filter { it.isNotBlank() }
        }.getOrDefault(emptyList())
    }

    /** Bir günü izin günü olarak işaretler / işareti kaldırır. */
    fun setExcused(scope: String, date: String, excused: Boolean) {
        val days = excusedDates(scope).toMutableList()
        if (excused) {
            if (!days.contains(date)) days.add(date)
        } else {
            days.remove(date)
        }
        writeExcused(scope, days)
    }

    // ---------- Hedef saat ----------

    /** Hedef saat (null = belirlenmemiş). */
    fun targetHours(scope: String): Int? {
        if (!prefs.contains(keyTarget(scope))) return null
        val value = prefs.getInt(keyTarget(scope), 0)
        return if (value > 0) value else null
    }

    /** Hedef saati kaydeder (null → hedefi siler). */
    fun setTargetHours(scope: String, hours: Int?) {
        prefs.edit().apply {
            if (hours == null || hours <= 0) remove(keyTarget(scope)) else putInt(keyTarget(scope), hours)
        }.apply()
    }

    private fun writeExcused(scope: String, days: List<String>) {
        val array = JSONArray()
        days.forEach { array.put(it) }
        prefs.edit().putString(keyExcused(scope), array.toString()).apply()
    }

    private fun keyExcused(scope: String) = "journal_excused_$scope"
    private fun keyTarget(scope: String) = "journal_target_$scope"

    /**
     * Tüm defter ayarlarını (izin günleri + hedef saat) siler — hesap
     * silme akışında çağrılır (Apple 5.1.1(v)).
     */
    fun clearAll() {
        prefs.edit().clear().apply()
    }

    companion object {
        private const val PREFS_NAME = "stajyeri_local_journal"

        /** Geçerli hedef saat aralığı (okul programına göre makul sınır). */
        const val MIN_TARGET_HOURS = 1
        const val MAX_TARGET_HOURS = 2000
    }
}

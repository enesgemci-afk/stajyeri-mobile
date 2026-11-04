package com.stajyeri.android.data

import android.content.Context
import android.content.SharedPreferences
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey

/**
 * Oturum token'ları EncryptedSharedPreferences içinde saklanır.
 * Token'lar ASLA log'lanmaz.
 */
class SessionManager(context: Context) {

    private val masterKey: MasterKey = MasterKey.Builder(context.applicationContext)
        .setKeyScheme(MasterKey.KeyScheme.AES256_GCM)
        .build()

    private val prefs: SharedPreferences = EncryptedSharedPreferences.create(
        context.applicationContext,
        PREFS_NAME,
        masterKey,
        EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
        EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM,
    )

    var accessToken: String?
        get() = prefs.getString(KEY_ACCESS_TOKEN, null)?.takeIf { it.isNotBlank() }
        private set(value) = prefs.edit().putString(KEY_ACCESS_TOKEN, value).apply()

    var refreshToken: String?
        get() = prefs.getString(KEY_REFRESH_TOKEN, null)?.takeIf { it.isNotBlank() }
        private set(value) = prefs.edit().putString(KEY_REFRESH_TOKEN, value).apply()

    var uid: String?
        get() = prefs.getString(KEY_UID, null)?.takeIf { it.isNotBlank() }
        private set(value) = prefs.edit().putString(KEY_UID, value).apply()

    var email: String?
        get() = prefs.getString(KEY_EMAIL, null)?.takeIf { it.isNotBlank() }
        private set(value) = prefs.edit().putString(KEY_EMAIL, value).apply()

    var fullName: String?
        get() = prefs.getString(KEY_FULL_NAME, null)?.takeIf { it.isNotBlank() }
        private set(value) = prefs.edit().putString(KEY_FULL_NAME, value).apply()

    val isLoggedIn: Boolean
        get() = !accessToken.isNullOrBlank() && !refreshToken.isNullOrBlank()

    fun saveSession(
        accessToken: String?,
        refreshToken: String?,
        uid: String?,
        email: String? = null,
        fullName: String? = null,
    ) {
        prefs.edit()
            .putString(KEY_ACCESS_TOKEN, accessToken)
            .putString(KEY_REFRESH_TOKEN, refreshToken)
            .putString(KEY_UID, uid)
            .apply()
        if (email != null) this.email = email
        if (fullName != null) this.fullName = fullName
    }

    fun saveTokens(accessToken: String?, refreshToken: String?) {
        prefs.edit()
            .putString(KEY_ACCESS_TOKEN, accessToken)
            .putString(KEY_REFRESH_TOKEN, refreshToken)
            .apply()
    }

    fun saveProfile(fullName: String?, email: String?) {
        prefs.edit()
            .putString(KEY_FULL_NAME, fullName)
            .putString(KEY_EMAIL, email)
            .apply()
    }

    fun clear() {
        prefs.edit().clear().apply()
    }

    private companion object {
        const val PREFS_NAME = "stajyeri_secure_session"
        const val KEY_ACCESS_TOKEN = "access_token"
        const val KEY_REFRESH_TOKEN = "refresh_token"
        const val KEY_UID = "uid"
        const val KEY_EMAIL = "email"
        const val KEY_FULL_NAME = "full_name"
    }
}
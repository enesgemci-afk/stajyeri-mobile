package com.stajyeri.android.data.remote

import com.stajyeri.android.BuildConfig
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.remote.dto.RefreshRequest
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.Json
import okhttp3.Interceptor
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Response
import okhttp3.Route
import retrofit2.Retrofit
import retrofit2.converter.kotlinx.serialization.asConverterFactory
import java.util.concurrent.TimeUnit

/**
 * Supabase (PostgREST + GoTrue) istemcisi.
 *
 * Her isteğe otomatik eklenen başlıklar: `apikey`, `Authorization`, `Accept-Profile: public`.
 * Şifre/token ASLA log'lanmaz (logging interceptor bilinçli olarak yoktur).
 */
class SupabaseClient(private val sessionManager: SessionManager) {

    val configErrorMessage: String? = when {
        BuildConfig.SUPABASE_URL.isBlank() -> Messages.CONFIG_ERROR
        BuildConfig.SUPABASE_ANON_KEY.isBlank() -> Messages.CONFIG_ERROR
        else -> null
    }

    val json: Json = Json {
        ignoreUnknownKeys = true
        isLenient = true
        coerceInputValues = true
        encodeDefaults = true
        explicitNulls = false
    }

    private val baseUrl: String = BuildConfig.SUPABASE_URL.trim().trimEnd('/') + "/"

    val authApi: AuthApi by lazy { createService(AuthApi::class.java) }
    val jobApi: JobApi by lazy { createService(JobApi::class.java) }
    val studentApi: StudentApi by lazy { createService(StudentApi::class.java) }
    val employerApi: EmployerApi by lazy { createService(EmployerApi::class.java) }

    val okHttpClient: OkHttpClient by lazy {
        OkHttpClient.Builder()
            .connectTimeout(30, TimeUnit.SECONDS)
            .readTimeout(30, TimeUnit.SECONDS)
            .writeTimeout(60, TimeUnit.SECONDS)
            .addInterceptor(SupabaseHeadersInterceptor(sessionManager))
            .authenticator(SupabaseTokenAuthenticator(sessionManager) { authApi })
            .build()
    }

    val retrofit: Retrofit by lazy {
        Retrofit.Builder()
            .baseUrl(baseUrl)
            .client(okHttpClient)
            .addConverterFactory(json.asConverterFactory("application/json".toMediaType()))
            .build()
    }

    fun <T> createService(service: Class<T>): T = retrofit.create(service)
}

/** apikey + Authorization + Accept-Profile başlıklarını her isteğe ekler. */
private class SupabaseHeadersInterceptor(
    private val sessionManager: SessionManager,
) : Interceptor {

    override fun intercept(chain: Interceptor.Chain): Response {
        val original = chain.request()
        val token = sessionManager.accessToken?.takeIf { it.isNotBlank() }
            ?: BuildConfig.SUPABASE_ANON_KEY
        val request = original.newBuilder()
            .header("apikey", BuildConfig.SUPABASE_ANON_KEY)
            .header("Authorization", "Bearer $token")
            .header("Accept-Profile", "public")
            .header("Accept", "application/json")
            .build()
        return chain.proceed(request)
    }
}

/**
 * 401 durumunda refresh_token ile oturumu yeniler ve isteği tekrar dener.
 * Giriş/şifre istekleri (anon key ile) buraya girmez.
 */
private class SupabaseTokenAuthenticator(
    private val sessionManager: SessionManager,
    private val authApiProvider: () -> AuthApi,
) : okhttp3.Authenticator {

    private val lock = Any()

    override fun authenticate(route: Route?, response: Response): okhttp3.Request? {
        if (responseCount(response) >= 2) return null

        val requestToken = response.request.header("Authorization")?.removePrefix("Bearer ")?.trim()
        // Auth uçlarına yapılan isteklerde yenileme yapılmaz (yanlış şifre vs.).
        if (requestToken.isNullOrBlank() || requestToken == BuildConfig.SUPABASE_ANON_KEY) return null

        synchronized(lock) {
            val currentToken = sessionManager.accessToken
            if (!currentToken.isNullOrBlank() && currentToken != requestToken) {
                return response.request.newBuilder()
                    .header("Authorization", "Bearer $currentToken")
                    .build()
            }

            val refreshToken = sessionManager.refreshToken ?: return null
            val refreshed = runBlocking {
                runCatching {
                    authApiProvider().refresh(RefreshRequest(refreshToken = refreshToken))
                }.getOrNull()
            } ?: return null

            val newAccess = refreshed.accessToken?.takeIf { it.isNotBlank() } ?: return null
            val newRefresh = refreshed.refreshToken?.takeIf { it.isNotBlank() } ?: refreshToken
            sessionManager.saveTokens(newAccess, newRefresh)

            return response.request.newBuilder()
                .header("Authorization", "Bearer $newAccess")
                .build()
        }
    }

    private fun responseCount(response: Response): Int {
        var count = 1
        var prior = response.priorResponse
        while (prior != null) {
            count++
            prior = prior.priorResponse
        }
        return count
    }
}
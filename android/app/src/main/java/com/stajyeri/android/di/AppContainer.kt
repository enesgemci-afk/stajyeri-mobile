package com.stajyeri.android.di

import android.content.Context
import com.stajyeri.android.data.SessionManager
import com.stajyeri.android.data.local.LocalFavoritesStore
import com.stajyeri.android.data.local.LocalJournalStore
import com.stajyeri.android.data.remote.SupabaseClient
import com.stajyeri.android.data.repository.AccountRepository
import com.stajyeri.android.data.repository.ApplicationRepository
import com.stajyeri.android.data.repository.AuthRepository
import com.stajyeri.android.data.repository.CvRepository
import com.stajyeri.android.data.repository.FavoritesRepository
import com.stajyeri.android.data.repository.JobRepository
import com.stajyeri.android.data.repository.NotificationRepository
import com.stajyeri.android.data.repository.ProfileRepository
import com.stajyeri.android.data.repository.StajEntryRepository
import com.stajyeri.android.data.repository.TrainerRatingRepository

/**
 * Basit bağımlılık konteyneri (Hilt yerine manuel DI).
 * Repository'ler lazy oluşturulur; yapılandırma eksikse uygulama açılışta çökmez.
 */
class AppContainer(context: Context) {

    private val appContext: Context = context.applicationContext

    val sessionManager: SessionManager by lazy { SessionManager(appContext) }

    val supabaseClient: SupabaseClient by lazy { SupabaseClient(sessionManager) }

    val configErrorMessage: String?
        get() = try {
            supabaseClient.configErrorMessage
        } catch (t: Throwable) {
            com.stajyeri.android.core.Messages.CONFIG_ERROR
        }

    val authRepository: AuthRepository by lazy {
        AuthRepository(
            authApi = supabaseClient.authApi,
            studentApi = supabaseClient.studentApi,
            sessionManager = sessionManager,
        )
    }

    val jobRepository: JobRepository by lazy { JobRepository(jobApi = supabaseClient.jobApi) }

    val applicationRepository: ApplicationRepository by lazy {
        ApplicationRepository(
            studentApi = supabaseClient.studentApi,
            jobApi = supabaseClient.jobApi,
            sessionManager = sessionManager,
        )
    }

    /**
     * Favoriler + iş uyarısı **cihazda** saklanır (canlı DB'de `favorites`
     * ve `job_alerts` tabloları yok — API_CONTRACT.md §8).
     */
    val localFavoritesStore by lazy { LocalFavoritesStore(appContext) }

    val favoritesRepository: FavoritesRepository by lazy {
        FavoritesRepository(
            jobApi = supabaseClient.jobApi,
            localStore = localFavoritesStore,
            sessionManager = sessionManager,
        )
    }

    val notificationRepository: NotificationRepository by lazy {
        NotificationRepository(
            studentApi = supabaseClient.studentApi,
            sessionManager = sessionManager,
        )
    }

    val cvRepository: CvRepository by lazy {
        CvRepository(studentApi = supabaseClient.studentApi, sessionManager = sessionManager)
    }

    val profileRepository: ProfileRepository by lazy {
        ProfileRepository(studentApi = supabaseClient.studentApi, sessionManager = sessionManager)
    }

    val stajEntryRepository: StajEntryRepository by lazy {
        StajEntryRepository(studentApi = supabaseClient.studentApi, sessionManager = sessionManager)
    }

    /**
     * Staj Defteri cihaz ayarları — **local-first**.
     * Canlı DB'de "izin günü" ve "hedef saat" kavramları yok; bu ikisi
     * cihazda saklanır (API_CONTRACT.md §4.9).
     */
    val localJournalStore by lazy { LocalJournalStore(appContext) }

    val trainerRatingRepository: TrainerRatingRepository by lazy {
        TrainerRatingRepository(studentApi = supabaseClient.studentApi, sessionManager = sessionManager)
    }

    /**
     * Hesap silme (Apple App Store 5.1.1(v)) — tüm kişisel veriyi
     * adım adım siler, dürüst rapor döner.
     */
    val accountRepository: AccountRepository by lazy {
        AccountRepository(studentApi = supabaseClient.studentApi, sessionManager = sessionManager)
    }

    // NOT: İşveren Paneli (employerRepository) ve İMEP talep deposu
    // (imepRepository) kaldırıldı — uygulama öğrenci odaklıdır; işveren
    // yönetimi web'de (www.stajyeri.net).
}
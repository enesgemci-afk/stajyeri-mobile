package com.stajyeri.android.ui.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.data.remote.dto.StudentCvDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

sealed interface HomeUiState {
    data object Loading : HomeUiState

    /** [jobs] TÜM aktif ilanları tutar (sadece 6 değil). */
    data class Success(
        val jobs: List<JobPostDto>,
    ) : HomeUiState

    data class Error(val message: String) : HomeUiState
}

/**
 * Üye bilgileri (misafirde varsayılan değerlerde kalır).
 * - [studentField] öğrencinin meslek alanı ("Sana Özel" listesi + kişisel hero)
 * - [cvProgress] özgeçmiş tamamlanma oranı (0..1)
 */
data class HomeInsights(
    val isMember: Boolean = false,
    val fullName: String? = null,
    val studentField: String? = null,
    val matchingNewCount: Int = 0,
    val cvProgress: Float = 0f,
    val cvHint: String = "Özgeçmişini oluşturunca hızlı başvuru açılır.",
)

/** Anasayfa: tüm aktif ilanlar + üye kişiselleştirmesi. */
class HomeViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<HomeUiState>(HomeUiState.Loading)
    val uiState: StateFlow<HomeUiState> = _uiState.asStateFlow()

    private val _insights = MutableStateFlow(HomeInsights())
    val insights: StateFlow<HomeInsights> = _insights.asStateFlow()

    /**
     * Gerçek başvuru sayıları (API_CONTRACT §4.1.1) — kartlardaki sosyal kanıt.
     * Sabit metin havuzu **kullanılmaz**; sayı 0 ise kartta gösterilmez.
     */
    private val _applicantCounts = MutableStateFlow<Map<String, Int>>(emptyMap())
    val applicantCounts: StateFlow<Map<String, Int>> = _applicantCounts.asStateFlow()

    /** İstek yarışı koruması: yeni yükleme eskisini iptal eder. */
    private var loadJob: Job? = null
    private var insightsJob: Job? = null

    /**
     * Üye kişiselleştirmesi bir kez yüklenir (iOS `didLoadInsights` ile aynı).
     * Oturum değişince (giriş/çıkış) HOME kaydı tamamen yeniden oluşturulduğu
     * için yeni ViewModel → bayrak sıfırdan başlar.
     */
    private var didLoadInsights = false

    init {
        load()
    }

    fun load() {
        _uiState.value = HomeUiState.Loading

        // İlanlar
        loadJob?.cancel()
        loadJob = viewModelScope.launch {
            // NOT: limit yok → TÜM aktif ilanlar. Ana sayfadaki meslek karuseli
            // alan bazlı ilan sayısını buradan hesaplar (ekstra ağ isteği yok).
            val jobs = container.jobRepository.getActiveJobs(limit = null)

            jobs.fold(
                onSuccess = { list ->
                    // İptal edilmiş bir yükleme hata durumu yazmamalı.
                    if (isActive) _uiState.value = HomeUiState.Success(jobs = list)
                    // Gerçek başvuru sayıları — kartlardaki sosyal kanıt (§4.1.1).
                    loadApplicantCounts(list)
                },
                onFailure = {
                    if (isActive) _uiState.value = HomeUiState.Error(ErrorMapper.toUserMessage(it))
                },
            )
        }

        // Okunmamış bildirim sayısı — ana sayfa rozeti canlı (iOS session.unreadNotificationCount).
        viewModelScope.launch {
            container.notificationRepository.refreshUnreadCount()
        }

        // Üye kişiselleştirmesi ilan yüklemesinden BAĞIMSIZ çalışır.
        // (iOS: `await loadIfNeeded(); await loadInsights()` — ilan hatası
        //  kişiselleştirilmiş hero'yu düşürmez.)
        loadInsights()
    }

    /** Görünen ilanların gerçek başvuru sayıları — tek toplu istek. */
    private suspend fun loadApplicantCounts(jobs: List<JobPostDto>) {
        if (jobs.isEmpty()) {
            _applicantCounts.value = emptyMap()
            return
        }
        val counts = container.jobRepository
            .getApplicantCounts(jobs.map { it.id })
            .getOrDefault(emptyMap())
        _applicantCounts.value = counts
    }

    /** Öğrenci alanı, son 30 gündeki eşleşen ilan sayısı ve CV doluluk oranı. */
    private fun loadInsights() {
        val session = container.sessionManager
        if (!session.isLoggedIn) {
            _insights.value = HomeInsights(isMember = false)
            return
        }
        if (didLoadInsights) return
        didLoadInsights = true

        insightsJob?.cancel()
        insightsJob = viewModelScope.launch {
            val fullName = session.fullName
            val studentProfile = runCatching {
                container.applicationRepository.getStudentProfile().getOrNull()
            }.getOrNull()
            val field = studentProfile?.fieldName?.takeIf { it.isNotBlank() }

            // Son 30 günde, öğrencinin alanına uygun ilan sayısı
            val matchingNewCount = runCatching {
                container.jobRepository.getRecentJobs(
                    days = 30,
                    fieldName = field,
                    limit = 100,
                ).getOrDefault(emptyList()).size
            }.getOrDefault(0)

            // Özgeçmiş tamamlanma oranı (student_cvs → 10 alan)
            val cv = runCatching { container.cvRepository.getCv().getOrNull() }.getOrNull()
            val progress = cvProgress(cv)

            _insights.value = HomeInsights(
                isMember = true,
                fullName = fullName,
                studentField = field,
                matchingNewCount = matchingNewCount,
                cvProgress = progress.first,
                cvHint = progress.second,
            )
        }
    }

    /** CV'deki 10 alanın kaçı dolu → (oran, ipucu metni). */
    private fun cvProgress(cv: StudentCvDto?): Pair<Float, String> {
        if (cv == null) return 0f to "Özgeçmişini oluşturunca hızlı başvuru açılır."

        var filled = 0
        val missing = mutableListOf<String>()

        fun check(isFilled: Boolean, label: String) {
            if (isFilled) filled++ else missing.add(label)
        }

        check(!cv.fullName.isNullOrBlank(), "Ad Soyad")
        check(!cv.phone.isNullOrBlank(), "Telefon")
        check(!cv.email.isNullOrBlank(), "E-posta")
        check(!cv.city.isNullOrBlank(), "Şehir")
        check(!cv.educationLevel.isNullOrBlank(), "Eğitim Seviyesi")
        check(!cv.fieldName.isNullOrBlank(), "Alan")
        check(!cv.schoolName.isNullOrBlank(), "Okul")
        check(!cv.about.isNullOrBlank(), "Hakkımda")
        check(!cv.skills.isNullOrEmpty(), "Yetenekler")
        check(!cv.experiences.isNullOrEmpty(), "Deneyimler")

        val hint = when {
            missing.isEmpty() -> "Özgeçmişin tamamlandı — hızlı başvuru açık."
            "Deneyimler" in missing ->
                "${missing.size} alan eksik. Deneyim alanını doldurunca hızlı başvuru açılır."
            else -> "${missing.size} alan eksik: ${missing.joinToString(", ")}"
        }
        return (filled / 10f) to hint
    }
}

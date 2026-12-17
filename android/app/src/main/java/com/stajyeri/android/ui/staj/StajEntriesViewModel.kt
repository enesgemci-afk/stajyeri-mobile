package com.stajyeri.android.ui.staj

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.JournalAnalysis
import com.stajyeri.android.core.JournalAnalysisEngine
import com.stajyeri.android.core.JournalDay
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.remote.dto.StajEntryDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import java.time.LocalDate

sealed interface StajEntriesUiState {
    data object Loading : StajEntriesUiState
    data class Success(
        val entries: List<StajEntryDto>,
        val notice: String? = null,
        val errorMessage: String? = null,
        /** Defter analizi — eksik gün, ilerleme, seri (saf motor). */
        val analysis: JournalAnalysis = JournalAnalysis(),
        /** Rapor başlığı için işletme adı. */
        val companyName: String = "",
        /** Rapor başlığı için ilan başlığı. */
        val jobTitle: String = "",
        /** Hero kartı için işletme logosu. */
        val logoUrl: String? = null,
        /** Hero kartı için logo renk anahtarı. */
        val logoColor: String? = null,
        /** Rapor başlığı için öğrenci adı. */
        val studentName: String = "",
        /** Rapor başlığı için okul adı (profilden). */
        val schoolName: String? = null,
    ) : StajEntriesUiState

    data class Error(val message: String) : StajEntriesUiState
}

/**
 * Staj Defteri (staj_entries) — **Kontrol Merkezi**.
 *
 * INSERT yalnızca başvuru `approved` iken çalışır; aynı güne ikinci kayıt 23505 verir.
 *
 * Analiz motoru saf fonksiyondur (`core/JournalAnalysis.kt`); izin günleri ve
 * hedef saat **cihazda** saklanır (`data/local/LocalJournalStore.kt`) —
 * canlı DB'de bu kavramlar yok. Sözleşme: `shared/JOURNAL_RULES.md`.
 */
class StajEntriesViewModel(
    private val container: AppContainer,
    private val applicationId: String,
    private val studentId: String,
) : ViewModel() {

    private val _uiState = MutableStateFlow<StajEntriesUiState>(StajEntriesUiState.Loading)
    val uiState: StateFlow<StajEntriesUiState> = _uiState.asStateFlow()

    /** Cihaz ayarlarının kapsamı — her başvuru (staj) kendi hedefini tutar. */
    private val scope: String get() = applicationId

    private var entries: List<StajEntryDto> = emptyList()
    private var companyName: String = ""
    private var jobTitle: String = ""
    private var logoUrl: String? = null
    private var logoColor: String? = null
    private var studentName: String = ""
    private var schoolName: String? = null
    private var pendingNotice: String? = null
    private var pendingError: String? = null
    private var metaLoaded = false

    init {
        load()
    }

    fun load() {
        _uiState.value = StajEntriesUiState.Loading
        viewModelScope.launch {
            container.stajEntryRepository.getEntries(applicationId)
                .onSuccess {
                    entries = it
                    loadMeta()
                    publish()
                }
                .onFailure {
                    _uiState.value = StajEntriesUiState.Error(ErrorMapper.toUserMessage(it))
                }
        }
    }

    /**
     * Rapor başlığı için işletme / ilan / öğrenci / okul bilgisi.
     * Bu veriler yalnızca **rapor başlığını** zenginleştirir; alınamazsa
     * rapor "-" ile üretilir — defter akışı bu bilgiye bağımlı değildir.
     */
    private suspend fun loadMeta() {
        if (metaLoaded) return
        metaLoaded = true

        val application = container.applicationRepository.getApplicationById(applicationId).getOrNull()
        companyName = application?.job?.company?.companyName.orEmpty()
        jobTitle = application?.job?.title.orEmpty()
        logoUrl = application?.job?.company?.resolvedLogoUrl
        logoColor = application?.job?.company?.logoColor

        val profile = container.applicationRepository.getStudentProfile().getOrNull()
        schoolName = profile?.schoolName
        studentName = container.sessionManager.fullName.orEmpty()
    }

    // ---------- Defter kayıtları ----------

    fun addEntry(entryDate: String, workDone: String, hours: Int?) {
        viewModelScope.launch {
            container.stajEntryRepository.addEntry(
                applicationId = applicationId,
                studentId = studentId,
                entryDate = entryDate,
                workDone = workDone,
                hours = hours,
            ).onSuccess {
                pendingNotice = Messages.STAJ_ENTRY_SAVED
                load()
            }.onFailure { error ->
                setError(ErrorMapper.toUserMessage(error))
            }
        }
    }

    fun updateEntry(entryId: String, entryDate: String, workDone: String, hours: Int?) {
        viewModelScope.launch {
            container.stajEntryRepository.updateEntry(
                entryId = entryId,
                entryDate = entryDate,
                workDone = workDone,
                hours = hours,
            ).onSuccess {
                pendingNotice = Messages.STAJ_ENTRY_UPDATED
                load()
            }.onFailure { error ->
                setError(ErrorMapper.toUserMessage(error))
            }
        }
    }

    fun deleteEntry(entryId: String) {
        viewModelScope.launch {
            container.stajEntryRepository.deleteEntry(entryId)
                .onSuccess {
                    pendingNotice = Messages.STAJ_ENTRY_DELETED
                    load()
                }
                .onFailure { error ->
                    setError(ErrorMapper.toUserMessage(error))
                }
        }
    }

    // ---------- Cihaz ayarları (local-first) ----------

    /** Eksik günü izin günü olarak işaretler / işareti kaldırır. */
    fun toggleExcused(date: LocalDate) {
        val key = date.toString()
        val store = container.localJournalStore
        val currentlyExcused = store.excusedDates(scope).contains(key)
        store.setExcused(scope, key, !currentlyExcused)
        publish()
    }

    /** Hedef saati kaydeder (null → hedefi siler). */
    fun setTargetHours(hours: Int?) {
        container.localJournalStore.setTargetHours(scope, hours)
        publish()
    }

    /** Kaydedilmiş hedef saat (cihazda saklanır). */
    val savedTargetHours: Int?
        get() = container.localJournalStore.targetHours(scope)

    // ---------- Raporlar ----------

    /** Haftalık özet — panoya kopyalanır. */
    fun buildWeeklyReport(): String {
        val state = _uiState.value as? StajEntriesUiState.Success ?: return ""
        return JournalAnalysisEngine.weeklyReport(
            entries = journalDays(),
            analysis = state.analysis,
            companyName = state.companyName,
        )
    }

    /** Tam defter — okula teslim edilebilir belge. */
    fun buildFullReport(): String {
        val state = _uiState.value as? StajEntriesUiState.Success ?: return ""
        return JournalAnalysisEngine.fullReport(
            entries = journalDays(),
            analysis = state.analysis,
            studentName = state.studentName,
            schoolName = state.schoolName,
            companyName = state.companyName,
            jobTitle = state.jobTitle,
        )
    }

    // MARK: - Dahili

    private fun journalDays(): List<JournalDay> =
        entries.mapNotNull { entry ->
            val date = runCatching { LocalDate.parse(entry.entryDate) }.getOrNull()
                ?: return@mapNotNull null
            JournalDay(date = date, hours = entry.hours, work = entry.workDone)
        }

    private fun excusedDates(): Set<LocalDate> =
        container.localJournalStore.excusedDates(scope)
            .mapNotNull { runCatching { LocalDate.parse(it) }.getOrNull() }
            .toSet()

    private fun publish() {
        val analysis = JournalAnalysisEngine.analyze(
            entries = journalDays(),
            excusedDates = excusedDates(),
            today = LocalDate.now(),
            targetHours = container.localJournalStore.targetHours(scope),
        )
        _uiState.value = StajEntriesUiState.Success(
            entries = entries,
            notice = pendingNotice,
            errorMessage = pendingError,
            analysis = analysis,
            companyName = companyName,
            jobTitle = jobTitle,
            logoUrl = logoUrl,
            logoColor = logoColor,
            studentName = studentName,
            schoolName = schoolName,
        )
        pendingNotice = null
        pendingError = null
    }

    private fun setError(message: String) {
        pendingError = message
        publish()
    }

    fun clearError() {
        pendingError = null
        publish()
    }
}

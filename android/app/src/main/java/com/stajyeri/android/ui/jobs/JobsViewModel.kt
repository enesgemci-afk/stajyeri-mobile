package com.stajyeri.android.ui.jobs

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.containsTr
import com.stajyeri.android.core.parseInstant
import com.stajyeri.android.core.trLower
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import java.time.Instant
import java.time.temporal.ChronoUnit

enum class DateRange(val label: String) {
    ALL("Tümü"),
    TODAY("Bugün"),
    LAST_7("Son 7 gün"),
    LAST_30("Son 30 gün"),
}

enum class SortOrder(val label: String) {
    NEWEST("En Yeni"),
    OLDEST("En Eski"),
}

/** İstemci tarafı filtreler (API_CONTRACT.md §4.1). */
data class JobFilter(
    val query: String = "",
    val fields: Set<String> = emptySet(),
    val programTypes: Set<String> = emptySet(),
    val city: String? = null,
    val district: String? = null,
    val dateRange: DateRange = DateRange.ALL,
    val sort: SortOrder = SortOrder.NEWEST,
) {
    val hasActiveFilters: Boolean
        get() = query.isNotBlank() ||
            fields.isNotEmpty() ||
            programTypes.isNotEmpty() ||
            city != null ||
            district != null ||
            dateRange != DateRange.ALL ||
            sort != SortOrder.NEWEST
}

sealed interface JobsUiState {
    data object Loading : JobsUiState
    data class Success(
        val jobs: List<JobPostDto>,
        val totalCount: Int,
    ) : JobsUiState

    data class Error(val message: String) : JobsUiState
}

class JobsViewModel(private val container: AppContainer) : ViewModel() {

    private val allJobs = MutableStateFlow<List<JobPostDto>>(emptyList())

    private val _filter = MutableStateFlow(JobFilter())
    val filter: StateFlow<JobFilter> = _filter.asStateFlow()

    private val _uiState = MutableStateFlow<JobsUiState>(JobsUiState.Loading)
    val uiState: StateFlow<JobsUiState> = _uiState.asStateFlow()

    private val _districts = MutableStateFlow<List<String>>(emptyList())
    val districts: StateFlow<List<String>> = _districts.asStateFlow()

    /**
     * Gerçek başvuru sayıları (API_CONTRACT §4.1.1) — kartlardaki sosyal kanıt.
     * Hata/boş yanıt → boş harita; kart sayı satırı gösterilmez.
     */
    private val _applicantCounts = MutableStateFlow<Map<String, Int>>(emptyMap())
    val applicantCounts: StateFlow<Map<String, Int>> = _applicantCounts.asStateFlow()

    init {
        load()
    }

    fun load() {
        _uiState.value = JobsUiState.Loading
        viewModelScope.launch {
            container.jobRepository.getActiveJobs()
                .onSuccess { jobs ->
                    allJobs.value = jobs
                    recompute()
                    loadApplicantCounts(jobs)
                }
                .onFailure {
                    _uiState.value = JobsUiState.Error(ErrorMapper.toUserMessage(it))
                }
        }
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

    fun updateFilter(transform: (JobFilter) -> JobFilter) {
        _filter.value = transform(_filter.value)
        recompute()
    }

    /**
     * Tüm filtreleri sıfırlar (arama metni dahil).
     *
     * Not: Arama metni de temizlenir — "Sonuç bulunamadı" ekranındaki
     * "Filtreleri Temizle" eylemi aksi halde sonucu değiştirmezdi.
     * iOS'taki `JobFilter.reset()` ile birebir aynı davranış.
     */
    fun clearFilters() {
        _filter.value = JobFilter()
        recompute()
    }

    private fun recompute() {
        val currentFilter = _filter.value
        val filtered = allJobs.value
            .filter { matches(it, currentFilter) }
            .let { list ->
                when (currentFilter.sort) {
                    SortOrder.NEWEST -> list.sortedByDescending { parseInstant(it.createdAt) ?: Instant.EPOCH }
                    SortOrder.OLDEST -> list.sortedBy { parseInstant(it.createdAt) ?: Instant.EPOCH }
                }
            }

        _districts.value = allJobs.value
            .filter { job ->
                currentFilter.city.isNullOrBlank() ||
                    job.city.orEmpty().containsTr(currentFilter.city)
            }
            .mapNotNull { it.district?.takeIf { d -> d.isNotBlank() } }
            .distinct()
            .sorted()

        _uiState.value = JobsUiState.Success(jobs = filtered, totalCount = allJobs.value.size)
    }

    private fun matches(job: JobPostDto, filter: JobFilter): Boolean {
        // Serbest metin: title, description, field_name, city, district, company_details.company_name
        if (filter.query.isNotBlank()) {
            val haystack = listOf(
                job.title,
                job.description.orEmpty(),
                job.fieldName.orEmpty(),
                job.city.orEmpty(),
                job.district.orEmpty(),
                job.company?.companyName.orEmpty(),
            ).joinToString(" ")
            if (!haystack.containsTr(filter.query)) return false
        }

        if (filter.fields.isNotEmpty()) {
            val field = job.fieldName.orEmpty()
            if (filter.fields.none { it.trLower() == field.trLower() }) return false
        }

        if (filter.programTypes.isNotEmpty()) {
            if (job.programType !in filter.programTypes) return false
        }

        if (!filter.city.isNullOrBlank()) {
            if (!job.city.orEmpty().containsTr(filter.city)) return false
        }

        if (!filter.district.isNullOrBlank()) {
            if (!job.district.orEmpty().containsTr(filter.district)) return false
        }

        when (filter.dateRange) {
            DateRange.ALL -> Unit
            else -> {
                val created = parseInstant(job.createdAt) ?: return false
                val now = Instant.now()
                val window = when (filter.dateRange) {
                    DateRange.TODAY -> 1L
                    DateRange.LAST_7 -> 7L
                    DateRange.LAST_30 -> 30L
                    DateRange.ALL -> 0L
                }
                if (created.isBefore(now.minus(window, ChronoUnit.DAYS))) return false
            }
        }

        return true
    }
}
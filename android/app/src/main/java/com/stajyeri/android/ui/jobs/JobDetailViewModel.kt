package com.stajyeri.android.ui.jobs

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.data.repository.CompanyResponseTime
import com.stajyeri.android.data.repository.QualityBreakdown
import com.stajyeri.android.data.repository.TrustScore
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface JobDetailUiState {
    data object Loading : JobDetailUiState
    data class Success(
        val job: JobPostDto,
        val trustScore: TrustScore?,
        val qualityBreakdown: QualityBreakdown?,
        val responseTime: CompanyResponseTime?,
        val similar: List<JobPostDto>,
        val isFavorite: Boolean,
        val favoriteBusy: Boolean = false,
        val notice: String? = null,
    ) : JobDetailUiState

    data class Error(val message: String) : JobDetailUiState
}

class JobDetailViewModel(
    private val container: AppContainer,
    private val jobId: String,
) : ViewModel() {

    private val _uiState = MutableStateFlow<JobDetailUiState>(JobDetailUiState.Loading)
    val uiState: StateFlow<JobDetailUiState> = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        _uiState.value = JobDetailUiState.Loading
        viewModelScope.launch {
            val jobResult = container.jobRepository.getJob(jobId)
            val job = jobResult.getOrNull()
            if (job == null) {
                _uiState.value = JobDetailUiState.Error(
                    ErrorMapper.toUserMessage(jobResult.exceptionOrNull())
                )
                return@launch
            }

            val trustScore = job.company?.id?.let { companyId ->
                container.jobRepository.getCompanyTrustScore(companyId).getOrNull()
            }
            // Boyut dökümü yalnızca üye erişimine açıktır (RLS anon'a kapalı).
            val breakdown = job.company?.id?.takeIf { container.trainerRatingRepository.hasSession() }?.let { companyId ->
                container.trainerRatingRepository.getCompanyBreakdown(companyId).getOrNull()
            }
            val responseTime = job.company?.id?.let { companyId ->
                container.jobRepository.getCompanyResponseTime(companyId).getOrNull()
            }
            val similar = container.jobRepository.getSimilarJobs(
                jobId = jobId,
                fieldName = job.fieldName,
                city = job.city,
            ).getOrDefault(emptyList())
            val favorite = container.favoritesRepository.isFavorite(jobId).getOrDefault(false)

            _uiState.value = JobDetailUiState.Success(
                job = job,
                trustScore = trustScore,
                qualityBreakdown = breakdown,
                responseTime = responseTime,
                similar = similar,
                isFavorite = favorite,
            )
        }
    }

    fun toggleFavorite() {
        val current = _uiState.value as? JobDetailUiState.Success ?: return
        if (current.favoriteBusy) return
        _uiState.value = current.copy(favoriteBusy = true, notice = null)
        viewModelScope.launch {
            container.favoritesRepository.toggleFavorite(jobId, current.isFavorite)
                .onSuccess { nowFavorite ->
                    _uiState.value = ( _uiState.value as? JobDetailUiState.Success)?.copy(
                        isFavorite = nowFavorite,
                        favoriteBusy = false,
                        notice = if (nowFavorite) "İlan favorilerine eklendi." else "İlan favorilerinden çıkarıldı.",
                    ) ?: JobDetailUiState.Success(
                        job = current.job,
                        trustScore = current.trustScore,
                        qualityBreakdown = current.qualityBreakdown,
                        responseTime = current.responseTime,
                        similar = current.similar,
                        isFavorite = nowFavorite,
                    )
                }
                .onFailure { error ->
                    _uiState.value = ( _uiState.value as? JobDetailUiState.Success)?.copy(
                        favoriteBusy = false,
                        notice = ErrorMapper.toUserMessage(error),
                    ) ?: current.copy(favoriteBusy = false, notice = ErrorMapper.toUserMessage(error))
                }
        }
    }

    fun clearNotice() {
        _uiState.value = (_uiState.value as? JobDetailUiState.Success)?.copy(notice = null)
            ?: _uiState.value
    }
}
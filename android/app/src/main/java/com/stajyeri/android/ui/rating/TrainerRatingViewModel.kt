package com.stajyeri.android.ui.rating

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.remote.dto.TrainerRatingDto
import com.stajyeri.android.data.remote.dto.TrainerRatingInsert
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface TrainerRatingUiState {
    data object Loading : TrainerRatingUiState

    data class Success(
        val companyName: String,
        val jobTitle: String,
        val existing: TrainerRatingDto?,
        val safety: Int,
        val educationQuality: Int,
        val respect: Int,
        val wageOrder: Int,
        val trainerName: String,
        val comment: String,
        val wouldRecommend: Boolean,
        val submitting: Boolean = false,
        val error: String? = null,
        val saved: Boolean = false,
    ) : TrainerRatingUiState

    data class Error(val message: String) : TrainerRatingUiState
}

/**
 * Staj Kalite Puanı — onaylı bir stajın ardından işletmeyi ve usta öğreticiyi
 * dört boyutta değerlendirme.
 *
 * Bu, rakiplerin durduğu "başvuru" adımından sonraki katmandır: değerlendirme
 * yapıldığında işletmenin herkese açık güven rozeti güncellenir.
 */
class TrainerRatingViewModel(
    private val container: AppContainer,
    private val applicationId: String,
    private val companyId: String,
    private val studentId: String,
) : ViewModel() {

    private val _uiState = MutableStateFlow<TrainerRatingUiState>(TrainerRatingUiState.Loading)
    val uiState: StateFlow<TrainerRatingUiState> = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        _uiState.value = TrainerRatingUiState.Loading
        viewModelScope.launch {
            val application = container.applicationRepository.getApplicationById(applicationId).getOrNull()
            val existing = container.trainerRatingRepository.getMyRating(applicationId).getOrNull()

            _uiState.value = TrainerRatingUiState.Success(
                companyName = application?.job?.company?.companyName?.takeIf { it.isNotBlank() }
                    ?: "İşletme",
                jobTitle = application?.job?.title?.takeIf { it.isNotBlank() } ?: "Staj",
                existing = existing,
                safety = existing?.safety ?: 0,
                educationQuality = existing?.educationQuality ?: 0,
                respect = existing?.respect ?: 0,
                wageOrder = existing?.wageOrder ?: 0,
                trainerName = existing?.trainerName.orEmpty(),
                comment = existing?.comment.orEmpty(),
                wouldRecommend = existing?.wouldRecommend ?: true,
            )
        }
    }

    fun setSafety(value: Int) = update { it.copy(safety = value, error = null) }

    fun setEducationQuality(value: Int) = update { it.copy(educationQuality = value, error = null) }

    fun setRespect(value: Int) = update { it.copy(respect = value, error = null) }

    fun setWageOrder(value: Int) = update { it.copy(wageOrder = value, error = null) }

    fun setTrainerName(value: String) = update { it.copy(trainerName = value, error = null) }

    fun setComment(value: String) = update { it.copy(comment = value, error = null) }

    fun setWouldRecommend(value: Boolean) = update { it.copy(wouldRecommend = value, error = null) }

    fun submit() {
        val current = _uiState.value as? TrainerRatingUiState.Success ?: return
        if (current.submitting) return
        if (current.existing != null) {
            update { it.copy(error = Messages.RATING_ALREADY_EXISTS) }
            return
        }
        if (
            current.safety <= 0 || current.educationQuality <= 0 ||
            current.respect <= 0 || current.wageOrder <= 0
        ) {
            update { it.copy(error = Messages.RATING_DIMS_REQUIRED) }
            return
        }
        if (current.trainerName.isBlank()) {
            update { it.copy(error = Messages.RATING_TRAINER_NAME_REQUIRED) }
            return
        }

        update { it.copy(submitting = true, error = null) }
        viewModelScope.launch {
            val body = TrainerRatingInsert(
                applicationId = applicationId,
                companyId = companyId,
                studentId = studentId,
                trainerName = current.trainerName.trim(),
                educationQuality = current.educationQuality,
                safety = current.safety,
                respect = current.respect,
                wageOrder = current.wageOrder,
                comment = current.comment.trim().ifBlank { null },
                wouldRecommend = current.wouldRecommend,
            )
            container.trainerRatingRepository.submit(body)
                .onSuccess { rating ->
                    _uiState.value = current.copy(
                        submitting = false,
                        existing = rating,
                        saved = true,
                        error = null,
                    )
                }
                .onFailure { error ->
                    _uiState.value = current.copy(
                        submitting = false,
                        error = ErrorMapper.toUserMessage(error),
                    )
                }
        }
    }

    fun clearSaved() = update { it.copy(saved = false) }

    private fun update(transform: (TrainerRatingUiState.Success) -> TrainerRatingUiState.Success) {
        _uiState.value = (_uiState.value as? TrainerRatingUiState.Success)
            ?.let(transform)
            ?: _uiState.value
    }
}

package com.stajyeri.android.ui.favorites

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.dto.JobAlertDto
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface FavoritesUiState {
    data object Loading : FavoritesUiState
    data class Success(
        val favorites: List<JobPostDto>,
        val alerts: List<JobAlertDto>,
        val matching: List<JobPostDto>,
        val notice: String? = null,
    ) : FavoritesUiState

    data class Error(val message: String) : FavoritesUiState
}

class FavoritesViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<FavoritesUiState>(FavoritesUiState.Loading)
    val uiState: StateFlow<FavoritesUiState> = _uiState.asStateFlow()

    private var pendingNotice: String? = null

    init {
        load()
    }

    fun load() {
        _uiState.value = FavoritesUiState.Loading
        viewModelScope.launch {
            val favorites = container.favoritesRepository.getFavoriteJobs()
            if (favorites.isFailure) {
                _uiState.value = FavoritesUiState.Error(
                    ErrorMapper.toUserMessage(favorites.exceptionOrNull())
                )
                return@launch
            }
            val alerts = container.favoritesRepository.getAlerts().getOrDefault(emptyList())
            val alert = alerts.firstOrNull()
            val matching = container.favoritesRepository.getMatchingJobs(
                fieldName = alert?.fieldName,
                city = alert?.city,
                days = 30,
                limit = 9,
            ).getOrDefault(emptyList())

            _uiState.value = FavoritesUiState.Success(
                favorites = favorites.getOrDefault(emptyList()),
                alerts = alerts,
                matching = matching,
                notice = pendingNotice,
            )
            pendingNotice = null
        }
    }

    fun saveAlert(fieldName: String?, city: String?) {
        viewModelScope.launch {
            container.favoritesRepository.addAlert(fieldName = fieldName, city = city)
                .onSuccess {
                    pendingNotice = "İş uyarınız kaydedildi."
                    load()
                }
                .onFailure {
                    val current = _uiState.value as? FavoritesUiState.Success
                    _uiState.value = current?.copy(notice = ErrorMapper.toUserMessage(it))
                        ?: FavoritesUiState.Error(ErrorMapper.toUserMessage(it))
                }
        }
    }

    fun removeAlert() {
        viewModelScope.launch {
            container.favoritesRepository.removeAlert()
                .onSuccess {
                    pendingNotice = "İş uyarınız kaldırıldı."
                    load()
                }
                .onFailure {
                    val current = _uiState.value as? FavoritesUiState.Success
                    _uiState.value = current?.copy(notice = ErrorMapper.toUserMessage(it))
                        ?: FavoritesUiState.Error(ErrorMapper.toUserMessage(it))
                }
        }
    }

    fun clearNotice() {
        _uiState.value = (_uiState.value as? FavoritesUiState.Success)?.copy(notice = null)
            ?: _uiState.value
    }
}
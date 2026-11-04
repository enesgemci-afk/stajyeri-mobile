package com.stajyeri.android.ui.applications

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.dto.ApplicationDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface ApplicationsUiState {
    data object Loading : ApplicationsUiState
    data class Success(val applications: List<ApplicationDto>) : ApplicationsUiState
    data class Error(val message: String) : ApplicationsUiState
}

class ApplicationsViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<ApplicationsUiState>(ApplicationsUiState.Loading)
    val uiState: StateFlow<ApplicationsUiState> = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        _uiState.value = ApplicationsUiState.Loading
        viewModelScope.launch {
            container.applicationRepository.getMyApplications()
                .onSuccess { _uiState.value = ApplicationsUiState.Success(it) }
                .onFailure {
                    _uiState.value = ApplicationsUiState.Error(ErrorMapper.toUserMessage(it))
                }
        }
    }
}
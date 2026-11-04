package com.stajyeri.android.ui.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface HomeUiState {
    data object Loading : HomeUiState
    data class Success(
        val featured: List<JobPostDto>,
        val unreadNotifications: Int,
    ) : HomeUiState

    data class Error(val message: String) : HomeUiState
}

/** Anasayfa: son 6 ilan + okunmamış bildirim sayısı. */
class HomeViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<HomeUiState>(HomeUiState.Loading)
    val uiState: StateFlow<HomeUiState> = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        _uiState.value = HomeUiState.Loading
        viewModelScope.launch {
            val jobs = container.jobRepository.getActiveJobs(limit = 6)
            val unread = runCatching {
                container.notificationRepository.getUnreadCount().getOrDefault(0)
            }.getOrDefault(0)

            jobs.fold(
                onSuccess = {
                    _uiState.value = HomeUiState.Success(featured = it, unreadNotifications = unread)
                },
                onFailure = {
                    _uiState.value = HomeUiState.Error(ErrorMapper.toUserMessage(it))
                },
            )
        }
    }
}
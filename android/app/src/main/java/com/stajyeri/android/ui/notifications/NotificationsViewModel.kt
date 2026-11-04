package com.stajyeri.android.ui.notifications

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.dto.NotificationDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface NotificationsUiState {
    data object Loading : NotificationsUiState
    data class Success(
        val notifications: List<NotificationDto>,
        val unreadCount: Int,
        val notice: String? = null,
    ) : NotificationsUiState

    data class Error(val message: String) : NotificationsUiState
}

class NotificationsViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<NotificationsUiState>(NotificationsUiState.Loading)
    val uiState: StateFlow<NotificationsUiState> = _uiState.asStateFlow()

    private var pendingNotice: String? = null

    init {
        load()
    }

    fun load() {
        _uiState.value = NotificationsUiState.Loading
        viewModelScope.launch {
            val result = container.notificationRepository.getNotifications()
            result.fold(
                onSuccess = { list ->
                    _uiState.value = NotificationsUiState.Success(
                        notifications = list,
                        unreadCount = list.count { it.isRead != true },
                        notice = pendingNotice,
                    )
                    pendingNotice = null
                },
                onFailure = {
                    _uiState.value = NotificationsUiState.Error(ErrorMapper.toUserMessage(it))
                },
            )
        }
    }

    fun markRead(id: String) {
        viewModelScope.launch {
            container.notificationRepository.markRead(id)
                .onSuccess {
                    val current = _uiState.value as? NotificationsUiState.Success ?: return@launch
                    _uiState.value = current.copy(
                        notifications = current.notifications.map {
                            if (it.id == id) it.copy(isRead = true) else it
                        },
                        unreadCount = current.notifications.count { n -> n.isRead != true && n.id != id },
                    )
                }
                .onFailure {
                    pendingNotice = ErrorMapper.toUserMessage(it)
                    load()
                }
        }
    }

    fun markAllRead() {
        viewModelScope.launch {
            container.notificationRepository.markAllRead()
                .onSuccess {
                    pendingNotice = "Tüm bildirimler okundu olarak işaretlendi."
                    load()
                }
                .onFailure {
                    pendingNotice = ErrorMapper.toUserMessage(it)
                    load()
                }
        }
    }
}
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
                    val unread = list.count { it.isRead != true }
                    _uiState.value = NotificationsUiState.Success(
                        notifications = list,
                        unreadCount = unread,
                        notice = pendingNotice,
                    )
                    // Ana sayfa rozeti canlı kalsın (iOS session.unreadNotificationCount gibi).
                    container.notificationRepository.setUnreadCount(unread)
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
                    val notifications = current.notifications.map {
                        if (it.id == id) it.copy(isRead = true) else it
                    }
                    val unread = notifications.count { n -> n.isRead != true }
                    _uiState.value = current.copy(
                        notifications = notifications,
                        unreadCount = unread,
                    )
                    container.notificationRepository.setUnreadCount(unread)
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
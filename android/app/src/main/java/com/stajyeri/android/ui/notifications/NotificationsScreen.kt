package com.stajyeri.android.ui.notifications

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.Notifications
import androidx.compose.material.icons.rounded.Warning
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.formatRelativeDate
import com.stajyeri.android.data.remote.dto.NotificationDto
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.LoadingState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun NotificationsScreen(onBack: () -> Unit) {
    val container = rememberAppContainer()
    val viewModel: NotificationsViewModel = viewModel(
        factory = viewModelFactory { initializer { NotificationsViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = "Bildirimler",
                onBack = onBack,
                actions = {
                    val current = state as? NotificationsUiState.Success
                    if (current != null && current.unreadCount > 0) {
                        TextButton(onClick = { viewModel.markAllRead() }) {
                            Text("Tümünü oku", color = Primary)
                        }
                    }
                },
            )
        },
    ) { padding ->
        when (val current = state) {
            is NotificationsUiState.Loading -> LoadingState(modifier = Modifier.padding(padding))

            is NotificationsUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is NotificationsUiState.Success -> {
                LazyColumn(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(padding),
                    contentPadding = androidx.compose.foundation.layout.PaddingValues(
                        start = 16.dp,
                        end = 16.dp,
                        top = 12.dp,
                        bottom = 24.dp,
                    ),
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    current.notice?.let { notice ->
                        item { NoticeCard(text = notice, icon = Icons.Rounded.Info) }
                    }

                    if (current.notifications.isEmpty()) {
                        item {
                            EmptyState(
                                icon = Icons.Rounded.Notifications,
                                title = "Bildirimin yok",
                                description = "Başvurularınla ilgili gelişmeler burada görünecek.",
                            )
                        }
                    } else {
                        items(items = current.notifications, key = { it.id }) { notification ->
                            NotificationCard(
                                notification = notification,
                                onClick = {
                                    if (notification.isRead != true) {
                                        viewModel.markRead(notification.id)
                                    }
                                },
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun NotificationCard(
    notification: NotificationDto,
    onClick: () -> Unit,
) {
    val style = when (notification.type) {
        "success" -> Triple(SuccessSoft, Success, Icons.Rounded.CheckCircle)
        "warning" -> Triple(AccentSoft, Accent, Icons.Rounded.Warning)
        "error" -> Triple(DangerSoft, Danger, Icons.Rounded.Warning)
        else -> Triple(
            com.stajyeri.android.ui.theme.PrimarySoft,
            Primary,
            Icons.Rounded.Info,
        )
    }

    StajyeriCard(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() },
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                modifier = Modifier
                    .size(40.dp)
                    .background(style.first, RoundedCornerShape(12.dp)),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    style.third,
                    contentDescription = null,
                    tint = style.second,
                    modifier = Modifier.size(20.dp),
                )
            }
            Spacer(Modifier.width(12.dp))
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = notification.displayTitle,
                    style = MaterialTheme.typography.titleSmall,
                    color = Navy,
                )
                Spacer(Modifier.height(2.dp))
                Text(
                    text = notification.displayBody,
                    style = MaterialTheme.typography.bodySmall,
                    color = TextStrong,
                )
                Spacer(Modifier.height(4.dp))
                Text(
                    text = formatRelativeDate(notification.createdAt),
                    style = MaterialTheme.typography.labelMedium,
                    color = TextSoft,
                )
            }
            if (notification.isRead != true) {
                Spacer(Modifier.width(8.dp))
                Box(
                    modifier = Modifier
                        .size(10.dp)
                        .background(Accent, CircleShape),
                )
            }
        }
    }
}
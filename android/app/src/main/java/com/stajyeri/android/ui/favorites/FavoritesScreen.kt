package com.stajyeri.android.ui.favorites

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.FavoriteBorder
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.NotificationsActive
import androidx.compose.material.icons.rounded.TrendingUp
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.FieldPickerField
import com.stajyeri.android.ui.components.JobCard
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.SectionHeader
import com.stajyeri.android.ui.components.SkeletonBox
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.TextSoft

@Composable
fun FavoritesScreen(
    onOpenJob: (String) -> Unit,
    onOpenJobs: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: FavoritesViewModel = viewModel(
        factory = viewModelFactory { initializer { FavoritesViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()

    // Gerçek başvuru sayıları (§4.1.1) — kartlardaki sosyal kanıt.
    val applicantCounts by viewModel.applicantCounts.collectAsState()

    var alertField by remember { mutableStateOf<String?>(null) }
    var alertCity by remember { mutableStateOf<String?>(null) }
    var initialized by remember { mutableStateOf(false) }

    LaunchedEffect(state) {
        val current = state as? FavoritesUiState.Success ?: return@LaunchedEffect
        if (!initialized) {
            initialized = true
            val alert = current.alerts.firstOrNull()
            alertField = alert?.fieldName
            alertCity = alert?.city
        }
    }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Favorilerim") },
    ) { padding ->
        when (val current = state) {
            is FavoritesUiState.Loading -> LazyColumn(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(padding),
                contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                items(4) { SkeletonBox() }
            }

            is FavoritesUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is FavoritesUiState.Success -> {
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
                    verticalArrangement = Arrangement.spacedBy(16.dp),
                ) {
                    current.notice?.let { notice ->
                        item {
                            NoticeCard(
                                text = notice,
                                icon = Icons.Rounded.Info,
                                containerColor = AccentSoft,
                                contentColor = Accent,
                            )
                        }
                    }

                    // ---------- İş uyarısı ----------
                    item {
                        StajyeriCard {
                            SectionHeader(title = "İş Uyarısı")
                            Text(
                                text = "Alan ve şehir seç; sana uygun yeni ilanlar geldiğinde " +
                                    "burada listelensin.",
                                style = MaterialTheme.typography.bodySmall,
                                color = TextSoft,
                            )
                            Spacer(Modifier.height(6.dp))
                            Text(
                                text = "Favorilerin ve iş uyarın bu cihazda saklanır.",
                                style = MaterialTheme.typography.labelSmall,
                                color = TextSoft,
                            )
                            Spacer(Modifier.height(12.dp))

                            FieldPickerField(
                                label = "Meslek Alanı",
                                value = alertField,
                                onValueChange = { alertField = it },
                            )
                            Spacer(Modifier.height(12.dp))
                            PickerField(
                                label = "Şehir",
                                value = alertCity,
                                options = AppConstants.turkeyCities,
                                onValueChange = { alertCity = it },
                            )
                            Spacer(Modifier.height(14.dp))
                            PrimaryButton(
                                text = "Uyarıyı Kaydet",
                                onClick = { viewModel.saveAlert(alertField, alertCity) },
                                leadingIcon = Icons.Rounded.NotificationsActive,
                            )
                            if (current.alerts.isNotEmpty()) {
                                Spacer(Modifier.height(8.dp))
                                SecondaryButton(
                                    text = "Uyarıyı Kaldır",
                                    onClick = { viewModel.removeAlert() },
                                )
                            }
                        }
                    }

                    // ---------- Favori ilanlar ----------
                    item {
                        SectionHeader(title = "Favori İlanlar (${current.favorites.size})")
                    }
                    if (current.favorites.isEmpty()) {
                        item {
                            EmptyState(
                                icon = Icons.Rounded.FavoriteBorder,
                                title = "Henüz favorin yok",
                                description = "Beğendiğın ilanları kalp simgesiyle favorilerine ekleyebilirsin.",
                                actionText = "İlanları Keşfet",
                                onAction = onOpenJobs,
                            )
                        }
                    } else {
                        items(items = current.favorites, key = { it.id }) { job ->
                            JobCard(
                                job = job,
                                onClick = { onOpenJob(job.id) },
                                applicantCount = applicantCounts[job.id],
                            )
                        }
                    }

                    // ---------- Eşleşen ilanlar (son 30 gün) ----------
                    item {
                        SectionHeader(title = "Son 30 Günün Eşleşen İlanları")
                    }
                    if (current.matching.isEmpty()) {
                        item {
                            Text(
                                text = "Şu an eşleşen yeni ilan yok. İş uyarını kaydedersen " +
                                    "yenilerini burada göreceksin.",
                                style = MaterialTheme.typography.bodySmall,
                                color = TextSoft,
                            )
                        }
                    } else {
                        items(items = current.matching, key = { "m_${it.id}" }) { job ->
                            JobCard(
                                job = job,
                                onClick = { onOpenJob(job.id) },
                                applicantCount = applicantCounts[job.id],
                            )
                        }
                    }
                }
            }
        }
    }
}
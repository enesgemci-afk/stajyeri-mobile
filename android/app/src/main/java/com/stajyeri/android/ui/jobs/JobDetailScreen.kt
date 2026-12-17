package com.stajyeri.android.ui.jobs

import androidx.compose.foundation.background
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
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.AccessTime
import androidx.compose.material.icons.rounded.DirectionsBus
import androidx.compose.material.icons.rounded.Favorite
import androidx.compose.material.icons.rounded.FavoriteBorder
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.LocationOn
import androidx.compose.material.icons.rounded.Restaurant
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.People
import androidx.compose.material.icons.rounded.Verified
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.formatRelativeDate
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.CompanyLogo
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.Haptics
import com.stajyeri.android.ui.components.InfoRow
import com.stajyeri.android.ui.components.JobCompactCard
import com.stajyeri.android.ui.components.LoadingState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.QualityBreakdownBlock
import com.stajyeri.android.ui.components.SectionHeader
import com.stajyeri.android.ui.components.SoftBadge
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.components.ThinDivider
import com.stajyeri.android.ui.components.TrustScoreHeader
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.Surface as SurfaceColor
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun JobDetailScreen(
    jobId: String,
    onBack: () -> Unit,
    onApply: (String) -> Unit,
    onOpenJob: (String) -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: JobDetailViewModel = viewModel(
        factory = viewModelFactory {
            initializer { JobDetailViewModel(container, jobId) }
        }
    )
    val state by viewModel.uiState.collectAsState()
    val haptic = LocalHapticFeedback.current

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = "İlan Detayı",
                onBack = onBack,
                actions = {
                    val current = state as? JobDetailUiState.Success
                    IconButton(
                        onClick = {
                            // Dokunsal geri bildirim — favoriye eklendi/çıkarıldı (iOS ile aynı)
                            Haptics.light(haptic)
                            viewModel.toggleFavorite()
                        },
                        modifier = Modifier.size(48.dp),
                    ) {
                        Icon(
                            imageVector = if (current?.isFavorite == true) {
                                Icons.Rounded.Favorite
                            } else {
                                Icons.Rounded.FavoriteBorder
                            },
                            contentDescription = if (current?.isFavorite == true) {
                                "Favorilerden çıkar"
                            } else {
                                "Favorilere ekle"
                            },
                            tint = if (current?.isFavorite == true) Accent else Navy,
                        )
                    }
                },
            )
        },
        bottomBar = {
            val current = state as? JobDetailUiState.Success
            if (current != null) {
                Surface(
                    color = SurfaceColor,
                    shadowElevation = 8.dp,
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    PrimaryButton(
                        text = "Başvur",
                        onClick = { onApply(current.job.id) },
                        modifier = Modifier.padding(16.dp),
                    )
                }
            }
        },
    ) { padding ->
        when (val current = state) {
            is JobDetailUiState.Loading -> LoadingState()

            is JobDetailUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is JobDetailUiState.Success -> {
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
                    val job = current.job

                    item {
                        current.notice?.let { notice ->
                            NoticeCard(text = notice, icon = Icons.Rounded.Info)
                            Spacer(Modifier.height(12.dp))
                        }

                        StajyeriCard {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                CompanyLogo(
                                    logoUrl = job.company?.resolvedLogoUrl,
                                    logoColor = job.company?.logoColor,
                                    companyName = job.company?.companyName,
                                    size = 56,
                                )
                                Spacer(Modifier.width(12.dp))
                                Column {
                                    Text(
                                        text = job.company?.companyName ?: "İşletme",
                                        style = MaterialTheme.typography.titleSmall,
                                        color = Navy,
                                    )
                                    if (job.company?.hasMasterTrainer == true) {
                                        Spacer(Modifier.height(4.dp))
                                        SoftBadge(
                                            text = "Usta Öğretici Mevcut",
                                            containerColor = com.stajyeri.android.ui.theme.SuccessSoft,
                                            contentColor = Success,
                                            borderColor = Success,
                                        )
                                    }
                                }
                            }

                            Spacer(Modifier.height(14.dp))

                            Text(
                                text = job.title.ifBlank { "İlan" },
                                style = MaterialTheme.typography.headlineSmall,
                                color = Navy,
                            )

                            Spacer(Modifier.height(10.dp))

                            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                SoftBadge(
                                    text = job.fieldName?.takeIf { it.isNotBlank() }
                                        ?: "Alan belirtilmemiş",
                                )
                                SoftBadge(
                                    text = AppConstants.programLabel(job.programType),
                                    containerColor = com.stajyeri.android.ui.theme.AccentSoft,
                                    contentColor = Accent,
                                    borderColor = com.stajyeri.android.ui.theme.AccentSoft,
                                )
                            }

                            Spacer(Modifier.height(6.dp))

                            Text(
                                text = "Yayın: ${formatRelativeDate(job.createdAt)}",
                                style = MaterialTheme.typography.bodySmall,
                                color = TextSoft,
                            )
                        }
                    }

                    // ---------- Bilgiler ----------
                    item {
                        StajyeriCard {
                            SectionHeader(title = "İlan Bilgileri")
                            InfoRow(
                                icon = Icons.Rounded.LocationOn,
                                label = "Konum",
                                value = listOfNotNull(job.city, job.district)
                                    .filter { it.isNotBlank() }
                                    .joinToString(" / ")
                                    .ifBlank { "-" },
                            )
                            InfoRow(
                                icon = Icons.Rounded.People,
                                label = "Kota",
                                value = job.quota?.let { "$it kişi" } ?: "-",
                            )
                            InfoRow(
                                icon = Icons.Rounded.Wallet,
                                label = "Ücret",
                                value = job.wageInfo?.takeIf { it.isNotBlank() } ?: "Belirtilmemiş",
                            )
                            InfoRow(
                                icon = Icons.Rounded.Schedule,
                                label = "Program",
                                value = AppConstants.programLabel(job.programType),
                            )
                            Row(
                                modifier = Modifier.padding(top = 8.dp),
                                horizontalArrangement = Arrangement.spacedBy(16.dp),
                            ) {
                                ServiceFlag(
                                    icon = Icons.Rounded.DirectionsBus,
                                    label = "Servis",
                                    active = job.hasShuttle == true,
                                )
                                ServiceFlag(
                                    icon = Icons.Rounded.Restaurant,
                                    label = "Yemek",
                                    active = job.hasLunch == true,
                                )
                            }
                        }
                    }

                    // ---------- Açıklama ----------
                    if (!job.description.isNullOrBlank()) {
                        item {
                            StajyeriCard {
                                SectionHeader(title = "İş Tanımı")
                                Spacer(Modifier.height(4.dp))
                                Text(
                                    text = job.description,
                                    style = MaterialTheme.typography.bodyLarge,
                                    color = TextStrong,
                                )
                            }
                        }
                    }

                    // ---------- İşletme Güven Skoru (Staj Kalite Puanı) ----------
                    item {
                        StajyeriCard {
                            SectionHeader(title = "İşletme Güven Skoru")
                            val trust = current.trustScore
                            if (trust == null || !trust.hasRatings) {
                                Text(
                                    text = "Bu işletme henüz öğrenci tarafından değerlendirilmedi. " +
                                        "Stajını tamamlayan öğrenciler puanlarıyla buradaki rozeti oluşturur.",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = TextSoft,
                                )
                            } else {
                                TrustScoreHeader(
                                    score = trust.score,
                                    ratingCount = trust.ratingCount,
                                    badge = trust.badge,
                                )
                                trust.scorePercent?.let { percent ->
                                    Spacer(Modifier.height(10.dp))
                                    LinearProgressIndicator(
                                        progress = { (percent / 100f).coerceIn(0f, 1f) },
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .height(8.dp),
                                        color = Primary,
                                        trackColor = PrimarySoft,
                                    )
                                }
                            }

                            // Boyut dökümü — yalnızca üye erişimine açık (RLS).
                            current.qualityBreakdown?.let { breakdown ->
                                if (breakdown.hasData) {
                                    Spacer(Modifier.height(16.dp))
                                    ThinDivider()
                                    Spacer(Modifier.height(14.dp))
                                    Text(
                                        text = "Öğrencilerin puanları",
                                        style = MaterialTheme.typography.titleSmall,
                                        color = TextStrong,
                                    )
                                    Spacer(Modifier.height(12.dp))
                                    QualityBreakdownBlock(breakdown = breakdown)
                                }
                            }

                            current.responseTime?.averageHours?.let { hours ->
                                Spacer(Modifier.height(14.dp))
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Icon(
                                        Icons.Rounded.AccessTime,
                                        contentDescription = null,
                                        tint = Accent,
                                        modifier = Modifier.size(18.dp),
                                    )
                                    Spacer(Modifier.width(6.dp))
                                    Text(
                                        text = "Ortalama yanıt süresi: ~${hours.toInt()} saat",
                                        style = MaterialTheme.typography.bodySmall,
                                        color = TextStrong,
                                    )
                                }
                            }
                        }
                    }

                    // ---------- Benzer ilanlar ----------
                    if (current.similar.isNotEmpty()) {
                        item {
                            SectionHeader(title = "Benzer İlanlar")
                        }
                        item {
                            LazyRow(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                                items(items = current.similar, key = { it.id }) { similarJob ->
                                    // Karuselde kompakt kart (iOS `JobCardView` ile eşleşir).
                                    JobCompactCard(
                                        job = similarJob,
                                        onClick = { onOpenJob(similarJob.id) },
                                        modifier = Modifier.width(300.dp),
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ServiceFlag(
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    label: String,
    active: Boolean,
) {
    Row(
        verticalAlignment = Alignment.CenterVertically,
        modifier = Modifier
            .background(
                if (active) PrimarySoft else Color(0xFFF1F5F9),
                RoundedCornerShape(Dimens.radiusSm),
            )
            .padding(horizontal = 10.dp, vertical = 6.dp),
    ) {
        Icon(
            icon,
            contentDescription = null,
            tint = if (active) Primary else TextSoft,
            modifier = Modifier.size(16.dp),
        )
        Spacer(Modifier.width(6.dp))
        Text(
            text = if (active) label else "$label yok",
            style = MaterialTheme.typography.bodySmall,
            color = if (active) TextStrong else TextSoft,
        )
    }
}
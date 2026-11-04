package com.stajyeri.android.ui.home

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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.KeyboardArrowRight
import androidx.compose.material.icons.rounded.Notifications
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.TrendingUp
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.Brand
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.CountBadge
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.JobCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SearchField
import com.stajyeri.android.ui.components.SectionHeader
import com.stajyeri.android.ui.components.SkeletonBox
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentLight
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Cyan
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun HomeScreen(
    onOpenJob: (String) -> Unit,
    onOpenJobs: (String) -> Unit,
    onOpenNotifications: () -> Unit,
    onOpenWageCalculator: () -> Unit,
    onOpenFieldTest: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: HomeViewModel = viewModel(
        factory = viewModelFactory { initializer { HomeViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()
    var query by remember { mutableStateOf("") }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = Brand.NAME,
                actions = {
                    Box {
                        IconButton(onClick = onOpenNotifications, modifier = Modifier.size(48.dp)) {
                            Icon(
                                Icons.Rounded.Notifications,
                                contentDescription = "Bildirimler",
                                tint = Navy,
                            )
                        }
                        val unread = (state as? HomeUiState.Success)?.unreadNotifications ?: 0
                        if (unread > 0) {
                            CountBadge(
                                count = unread,
                                modifier = Modifier
                                    .align(Alignment.TopEnd)
                                    .padding(top = 6.dp, end = 6.dp),
                            )
                        }
                    }
                },
            )
        },
    ) { padding ->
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
            // ---------- Hero ----------
            item {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .background(
                            brush = Brush.horizontalGradient(listOf(Navy, Navy.copy(alpha = 0.88f))),
                            shape = RoundedCornerShape(24.dp),
                        )
                        .padding(20.dp),
                ) {
                    Column {
                        Text(
                            text = "Doğru Stajı Keşfet",
                            style = MaterialTheme.typography.displayLarge.copy(fontSize = 30.sp),
                            color = Surface,
                        )
                        Spacer(Modifier.height(6.dp))
                        Text(
                            text = "MESEM ve meslek lisesi öğrencilerine özel staj ilanları.",
                            style = MaterialTheme.typography.bodyMedium,
                            color = Cyan,
                        )
                        Spacer(Modifier.height(14.dp))
                        SearchField(
                            value = query,
                            onValueChange = { query = it },
                            placeholder = "İlan, işletme veya şehir ara",
                        )
                        Spacer(Modifier.height(12.dp))
                        PrimaryButton(
                            text = "Staj Bul",
                            onClick = { onOpenJobs(query) },
                            leadingIcon = Icons.Rounded.Search,
                        )
                    }
                }
            }

            // ---------- Araçlar ----------
            item {
                SectionHeader(title = "Araçlar")
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    ToolCard(
                        icon = Icons.Rounded.Wallet,
                        title = "Staj Ücretleri",
                        subtitle = "3308 sayılı Kanun'a göre aylık tahmini ücret",
                        onClick = onOpenWageCalculator,
                        modifier = Modifier.weight(1f),
                    )
                    ToolCard(
                        icon = Icons.Rounded.Assignment,
                        title = "Alan Seçim Testi",
                        subtitle = "Sana uygun meslek alanını 6 soruda keşfet",
                        onClick = onOpenFieldTest,
                        modifier = Modifier.weight(1f),
                    )
                }
            }

            // ---------- Öne çıkan ilanlar ----------
            item {
                SectionHeader(
                    title = "Öne Çıkan İlanlar",
                    actionText = "Tümünü Gör",
                    onAction = { onOpenJobs("") },
                )
            }

            when (val current = state) {
                is HomeUiState.Loading -> {
                    items(3) { SkeletonBox() }
                }

                is HomeUiState.Error -> {
                    item {
                        ErrorState(message = current.message, onRetry = { viewModel.load() })
                    }
                }

                is HomeUiState.Success -> {
                    if (current.featured.isEmpty()) {
                        item {
                            EmptyState(
                                icon = Icons.Rounded.TrendingUp,
                                title = "Henüz ilan yok",
                                description = "Yeni ilanlar eklendiğinde burada göreceksin.",
                                actionText = "İlanları Keşfet",
                                onAction = { onOpenJobs("") },
                            )
                        }
                    } else {
                        items(items = current.featured, key = { it.id }) { job ->
                            JobCard(job = job, onClick = { onOpenJob(job.id) })
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ToolCard(
    icon: ImageVector,
    title: String,
    subtitle: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    StajyeriCard(modifier = modifier, onClick = onClick) {
        Box(
            modifier = Modifier
                .size(40.dp)
                .background(
                    Brush.horizontalGradient(listOf(Accent, AccentLight)),
                    RoundedCornerShape(12.dp),
                ),
            contentAlignment = Alignment.Center,
        ) {
            Icon(icon, contentDescription = null, tint = Surface, modifier = Modifier.size(22.dp))
        }
        Spacer(Modifier.height(10.dp))
        Text(
            text = title,
            style = MaterialTheme.typography.titleSmall,
            color = Navy,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = subtitle,
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )
        Spacer(Modifier.height(8.dp))
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = "Aç",
                style = MaterialTheme.typography.bodySmall,
                color = Primary,
            )
            Icon(
                Icons.Rounded.KeyboardArrowRight,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(16.dp),
            )
        }
    }
}
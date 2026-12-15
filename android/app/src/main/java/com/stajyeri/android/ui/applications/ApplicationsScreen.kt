package com.stajyeri.android.ui.applications

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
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
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.LocationOn
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.formatDate
import com.stajyeri.android.core.formatRelativeDate
import com.stajyeri.android.data.remote.dto.ApplicationDto
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.ApplicationStatusBadge
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.LoadingState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.SoftBadge
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun ApplicationsScreen(
    onOpenJob: (String) -> Unit,
    onOpenJournal: (String, String) -> Unit,
    onOpenRating: (String, String, String) -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: ApplicationsViewModel = viewModel(
        factory = viewModelFactory { initializer { ApplicationsViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Başvurularım") },
    ) { padding ->
        when (val current = state) {
            is ApplicationsUiState.Loading -> LoadingState(modifier = Modifier.padding(padding))

            is ApplicationsUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is ApplicationsUiState.Success -> {
                if (current.applications.isEmpty()) {
                    EmptyState(
                        icon = Icons.Rounded.Assignment,
                        title = "Henüz başvurun yok",
                        description = "İlanlara göz atıp sana uygun olanlara başvurabilirsin.",
                        modifier = Modifier.padding(padding),
                    )
                } else {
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
                        verticalArrangement = Arrangement.spacedBy(12.dp),
                    ) {
                        items(items = current.applications, key = { it.id }) { application ->
                            ApplicationCard(
                                application = application,
                                onOpenJob = onOpenJob,
                                onOpenJournal = onOpenJournal,
                                onOpenRating = onOpenRating,
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ApplicationCard(
    application: ApplicationDto,
    onOpenJob: (String) -> Unit,
    onOpenJournal: (String, String) -> Unit,
    onOpenRating: (String, String, String) -> Unit,
) {
    val job = application.job

    StajyeriCard {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = job?.title ?: "İlan",
                style = MaterialTheme.typography.titleSmall,
                color = Navy,
                modifier = Modifier.weight(1f),
            )
            ApplicationStatusBadge(status = application.status)
        }

        Spacer(Modifier.height(6.dp))

        Text(
            text = job?.company?.companyName ?: "İşletme",
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )

        Spacer(Modifier.height(8.dp))

        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                Icons.Rounded.LocationOn,
                contentDescription = null,
                tint = TextSoft,
                modifier = Modifier.size(16.dp),
            )
            Spacer(Modifier.width(4.dp))
            Text(
                text = listOfNotNull(job?.city, job?.district)
                    .filter { it.isNotBlank() }
                    .joinToString(" / ")
                    .ifBlank { "-" },
                style = MaterialTheme.typography.bodySmall,
                color = TextStrong,
            )
            Spacer(Modifier.width(12.dp))
            Icon(
                Icons.Rounded.Schedule,
                contentDescription = null,
                tint = TextSoft,
                modifier = Modifier.size(16.dp),
            )
            Spacer(Modifier.width(4.dp))
            Text(
                text = "Başvuru: ${formatRelativeDate(application.createdAt)}",
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }

        Spacer(Modifier.height(8.dp))

        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            job?.programType?.let {
                SoftBadge(text = AppConstants.programLabel(it))
            }
            if (application.guardianStatus == AppConstants.GUARDIAN_PENDING) {
                SoftBadge(
                    text = "Veli onayı bekleniyor",
                    containerColor = AccentSoft,
                    contentColor = Accent,
                    borderColor = AccentSoft,
                )
            }
        }

        // İşveren yanıtı
        if (application.respondedAt != null) {
            Spacer(Modifier.height(10.dp))
            NoticeCard(
                text = "İşveren yanıt verdi · ${formatDate(application.respondedAt)}",
                icon = Icons.Rounded.CheckCircle,
                containerColor = SuccessSoft,
                contentColor = Success,
            )
        }

        Spacer(Modifier.height(12.dp))

        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            SecondaryButton(
                text = "İlanı Gör",
                onClick = { job?.id?.let(onOpenJob) },
                modifier = Modifier.weight(1f),
            )
            if (application.status == AppConstants.STATUS_APPROVED) {
                PrimaryButton(
                    text = "Defteri Aç",
                    onClick = {
                        onOpenJournal(application.id, application.studentId)
                    },
                    leadingIcon = Icons.Rounded.MenuBook,
                    modifier = Modifier.weight(1f),
                )
            }
        }

        // Staj Kalite Puanı — rakiplerin durduğu "başvuru" adımından sonraki katman.
        val companyId = job?.company?.id
        if (application.status == AppConstants.STATUS_APPROVED && !companyId.isNullOrBlank()) {
            Spacer(Modifier.height(10.dp))
            RatingCtaButton(
                onClick = { onOpenRating(application.id, companyId, application.studentId) },
            )
        }
    }
}

/**
 * "Stajı Değerlendir" çağrısı — onaylı staj sonrası işletmeyi puanlama.
 * Kart içi eylem satırından ayrı tutulur: öğrenciye yeni bir değer sunar,
 * mevcut iki eylemi (ilan/defter) bozmaz.
 */
@Composable
private fun RatingCtaButton(onClick: () -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(PrimarySoft, RoundedCornerShape(Dimens.radiusMd))
            .border(1.dp, Primary, RoundedCornerShape(Dimens.radiusMd))
            .clickable { onClick() }
            .padding(horizontal = 14.dp, vertical = 13.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            imageVector = Icons.Rounded.Star,
            contentDescription = null,
            tint = Primary,
            modifier = Modifier.size(20.dp),
        )
        Spacer(Modifier.width(10.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = "Stajı Değerlendir",
                style = MaterialTheme.typography.titleSmall,
                color = TextStrong,
            )
            Text(
                text = "Puanın diğer öğrencilere yardımcı olur",
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
        Icon(
            imageVector = Icons.Rounded.ChevronRight,
            contentDescription = null,
            tint = Primary,
            modifier = Modifier.size(20.dp),
        )
    }
}
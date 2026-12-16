package com.stajyeri.android.ui.employer

import androidx.compose.foundation.background
import androidx.compose.foundation.border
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
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.Business
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.Phone
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.formatDate
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.ApplicationStatusBadge
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.SkeletonBox
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Info
import com.stajyeri.android.ui.theme.InfoSoft
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

/**
 * İşveren Paneli — iki taraflı pazaryerinin işveren tarafı.
 *
 * Sekmeler: İlanlar · Başvurular · Şirket.
 * Ekran aksiyon kuralı (3-4) korunur: her sekmede tek birincil eylem vardır.
 */
@Composable
fun EmployerPanelScreen(
    onBack: () -> Unit,
    onCreateJob: () -> Unit,
    onEditJob: (String) -> Unit,
    onOpenLink: (String) -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: EmployerViewModel = viewModel(
        factory = viewModelFactory { initializer { EmployerViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()
    var tab by rememberSaveable { mutableStateOf(EmployerTab.JOBS.name) }
    val currentTab = EmployerTab.valueOf(tab)

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = "İşveren Paneli",
                onBack = onBack,
                actions = {
                    Icon(
                        Icons.Rounded.Add,
                        contentDescription = "Yeni ilan",
                        tint = Primary,
                        modifier = Modifier
                            .size(22.dp)
                            .clickable { onCreateJob() },
                    )
                },
            )
        },
    ) { padding ->
        when (val current = state) {
            is EmployerUiState.Loading -> Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(padding)
                    .padding(horizontal = Dimens.screenPadding, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                repeat(4) { SkeletonBox() }
            }

            is EmployerUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is EmployerUiState.Ready -> LazyColumn(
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
                current.notice?.let { notice ->
                    item {
                        NoticeCard(
                            text = notice,
                            icon = Icons.Rounded.Info,
                            containerColor = InfoSoft,
                            contentColor = Info,
                        )
                    }
                }

                viewModel.roleWarning(current.role)?.let { warning ->
                    item {
                        NoticeCard(
                            text = warning,
                            icon = Icons.Rounded.Info,
                            containerColor = AccentSoft,
                            contentColor = Accent,
                        )
                    }
                }

                item {
                    EmployerTabs(
                        selected = currentTab,
                        onSelect = { tab = it.name },
                    )
                }

                when (currentTab) {
                    EmployerTab.JOBS -> jobsSection(
                        current = current,
                        onCreateJob = onCreateJob,
                        onEditJob = onEditJob,
                        onDeleteJob = { viewModel.deleteJob(it) },
                    )

                    EmployerTab.APPLICATIONS -> applicationsSection(
                        current = current,
                        onSetStatus = { id, status -> viewModel.setApplicationStatus(id, status) },
                        onOpenLink = onOpenLink,
                    )

                    EmployerTab.COMPANY -> companySection(
                        current = current,
                        onSave = { name, city, district, tax, zone, master, site ->
                            viewModel.saveCompany(name, city, district, tax, zone, master, site)
                        },
                    )
                }
            }
        }
    }
}

// ---------- Sekmeler ----------

@Composable
private fun EmployerTabs(
    selected: EmployerTab,
    onSelect: (EmployerTab) -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(Surface, RoundedCornerShape(Dimens.radiusMd))
            .border(1.dp, Border, RoundedCornerShape(Dimens.radiusMd))
            .padding(4.dp),
        horizontalArrangement = Arrangement.spacedBy(4.dp),
    ) {
        EmployerTab.values().forEach { entry ->
            val active = entry == selected
            Box(
                modifier = Modifier
                    .weight(1f)
                    .background(if (active) PrimarySoft else Surface, RoundedCornerShape(Dimens.radiusSm))
                    .clickable { onSelect(entry) }
                    .padding(vertical = 10.dp),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = entry.label,
                    style = MaterialTheme.typography.labelLarge.copy(
                        fontWeight = if (active) FontWeight.Black else FontWeight.Medium,
                    ),
                    color = if (active) Primary else TextSoft,
                )
            }
        }
    }
}

// ---------- İlanlar sekmesi ----------

private fun androidx.compose.foundation.lazy.LazyListScope.jobsSection(
    current: EmployerUiState.Ready,
    onCreateJob: () -> Unit,
    onEditJob: (String) -> Unit,
    onDeleteJob: (String) -> Unit,
) {
    if (current.company == null) {
        item {
            StajyeriCard {
                Text(
                    text = "Önce şirket bilgilerini kaydedin",
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                )
                Spacer(Modifier.height(6.dp))
                Text(
                    text = "İlan yayınlamak için şirket adı, il ve ilçe bilgisi gerekir.",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
            }
        }
        return
    }

    if (current.jobs.isEmpty()) {
        item {
            EmptyState(
                icon = Icons.Rounded.Business,
                title = "Henüz ilanınız yok",
                description = "İlk staj ilanınızı yayınlayın — öğrenciler sizi görsün.",
                actionText = "İlan ver",
                onAction = onCreateJob,
            )
        }
        return
    }

    items(current.jobs, key = { it.id }) { job ->
        StajyeriCard {
            Row(verticalAlignment = Alignment.Top) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = job.title,
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Black),
                        color = TextStrong,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                    Spacer(Modifier.height(4.dp))
                    Text(
                        text = "${job.city.orEmpty()} / ${job.district.orEmpty()} · ${AppConstants.programLabel(job.programType)}",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
                Spacer(Modifier.width(8.dp))
                Box(
                    modifier = Modifier
                        .background(if (job.isActive != false) SuccessSoft else Surface, RoundedCornerShape(Dimens.radiusFull))
                        .padding(horizontal = 10.dp, vertical = 4.dp),
                ) {
                    Text(
                        text = if (job.isActive != false) "Yayında" else "Pasif",
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                        color = if (job.isActive != false) Success else TextSoft,
                    )
                }
            }
            Spacer(Modifier.height(10.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                MiniInfo("Kontenjan", "${job.quota ?: 1}")
                MiniInfo("Servis", if (job.hasShuttle == true) "Var" else "Yok")
                MiniInfo("Yemek", if (job.hasLunch == true) "Var" else "Yok")
            }
            job.wageInfo?.takeIf { it.isNotBlank() }?.let { wage ->
                Spacer(Modifier.height(8.dp))
                Text(
                    text = "Ücret: $wage",
                    style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                    color = Primary,
                )
            }
            Spacer(Modifier.height(12.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                SmallAction(
                    icon = Icons.Rounded.Edit,
                    label = "Düzenle",
                    onClick = { onEditJob(job.id) },
                    modifier = Modifier.weight(1f),
                )
                SmallAction(
                    icon = Icons.Rounded.Delete,
                    label = "Sil",
                    tint = Danger,
                    container = DangerSoft,
                    onClick = { onDeleteJob(job.id) },
                    modifier = Modifier.weight(1f),
                )
            }
        }
    }

    item {
        Spacer(Modifier.height(4.dp))
        PrimaryButton(
            text = "Yeni ilan ver",
            onClick = onCreateJob,
            leadingIcon = Icons.Rounded.Add,
        )
    }
}

// ---------- Başvurular sekmesi ----------

private fun androidx.compose.foundation.lazy.LazyListScope.applicationsSection(
    current: EmployerUiState.Ready,
    onSetStatus: (String, String) -> Unit,
    onOpenLink: (String) -> Unit,
) {
    if (current.company == null) {
        item {
            NoticeCard(
                text = "Başvuruları görmek için önce şirket bilgilerini kaydedin.",
                icon = Icons.Rounded.Info,
                containerColor = InfoSoft,
                contentColor = Info,
            )
        }
        return
    }

    if (current.applications.isEmpty()) {
        item {
            EmptyState(
                icon = Icons.Rounded.Phone,
                title = "Henüz başvuru yok",
                description = "İlanınız yayınlandığında başvurular burada görünecek.",
            )
        }
        return
    }

    item {
        NoticeCard(
            text = "Başvuru durumunu güncellemek için işveren paneli web üzerinden kullanılır; bu cihazda durum değişikliği veritabanı yetkisi olmadığı için uygulanamaz.",
            icon = Icons.Rounded.Info,
            containerColor = AccentSoft,
            contentColor = Accent,
        )
    }

    items(current.applications, key = { it.id }) { application ->
        StajyeriCard {
            Row(verticalAlignment = Alignment.Top) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = application.student?.profiles?.fullName ?: "Öğrenci",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Black),
                        color = TextStrong,
                    )
                    Spacer(Modifier.height(2.dp))
                    Text(
                        text = application.job?.title.orEmpty(),
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
                Spacer(Modifier.width(8.dp))
                ApplicationStatusBadge(application.status)
            }
            Spacer(Modifier.height(8.dp))
            Text(
                text = "${application.student?.fieldName.orEmpty()} · ${application.student?.educationLevel.orEmpty()}",
                style = MaterialTheme.typography.bodySmall,
                color = TextMuted,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
            )
            application.phone?.takeIf { it.isNotBlank() }?.let { phone ->
                Spacer(Modifier.height(6.dp))
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        Icons.Rounded.Phone,
                        contentDescription = null,
                        tint = Primary,
                        modifier = Modifier.size(14.dp),
                    )
                    Spacer(Modifier.width(6.dp))
                    Text(
                        text = phone,
                        style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                        color = Primary,
                    )
                }
            }
            application.message?.takeIf { it.isNotBlank() }?.let { message ->
                Spacer(Modifier.height(8.dp))
                Text(
                    text = message,
                    style = MaterialTheme.typography.bodySmall,
                    color = TextMuted,
                    maxLines = 3,
                    overflow = TextOverflow.Ellipsis,
                )
            }
            Spacer(Modifier.height(8.dp))
            Text(
                text = application.createdAt?.let { formatDate(it) } ?: "",
                style = MaterialTheme.typography.labelSmall,
                color = TextSoft,
            )
            Spacer(Modifier.height(12.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                SmallAction(
                    icon = Icons.Rounded.CheckCircle,
                    label = "Olumlu",
                    tint = Success,
                    container = SuccessSoft,
                    onClick = { onSetStatus(application.id, AppConstants.STATUS_APPROVED) },
                    modifier = Modifier.weight(1f),
                )
                SmallAction(
                    icon = Icons.Rounded.Close,
                    label = "Olumsuz",
                    tint = Danger,
                    container = DangerSoft,
                    onClick = { onSetStatus(application.id, AppConstants.STATUS_REJECTED) },
                    modifier = Modifier.weight(1f),
                )
            }
            Spacer(Modifier.height(8.dp))
            SecondaryButton(
                text = "Web işveren panelinde aç",
                onClick = { onOpenLink("/isveren/basvurular") },
            )
        }
    }
}

// ---------- Şirket sekmesi ----------

private fun androidx.compose.foundation.lazy.LazyListScope.companySection(
    current: EmployerUiState.Ready,
    onSave: (
        name: String,
        city: String,
        district: String,
        tax: String?,
        zone: String?,
        master: Boolean,
        site: String?,
    ) -> Unit,
) {
    val company = current.company

    item {
        // Compose state yalnızca @Composable bağlamda tutulabilir.
        var name by rememberSaveable(company?.id) { mutableStateOf(company?.companyName.orEmpty()) }
        var city by rememberSaveable(company?.id) { mutableStateOf(company?.city.orEmpty()) }
        var district by rememberSaveable(company?.id) { mutableStateOf(company?.district.orEmpty()) }
        var tax by rememberSaveable(company?.id) { mutableStateOf(company?.taxNumber.orEmpty()) }
        var zone by rememberSaveable(company?.id) { mutableStateOf(company?.industrialZone.orEmpty()) }
        var master by rememberSaveable(company?.id) { mutableStateOf(company?.hasMasterTrainer == true) }
        var site by rememberSaveable(company?.id) { mutableStateOf(company?.website.orEmpty()) }

        StajyeriCard {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    Icons.Rounded.Business,
                    contentDescription = null,
                    tint = Primary,
                    modifier = Modifier.size(18.dp),
                )
                Spacer(Modifier.width(8.dp))
                Text(
                    text = if (company == null) "Şirket profili oluştur" else "Şirket profili",
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                )
            }
            Spacer(Modifier.height(12.dp))
            StajyeriTextField(
                value = name,
                onValueChange = { name = it },
                label = "Şirket adı *",
                placeholder = "Örn: Eren Otomotiv Ltd. Şti.",
            )
            Spacer(Modifier.height(10.dp))
            StajyeriTextField(
                value = city,
                onValueChange = { city = it },
                label = "İl *",
                placeholder = "İstanbul",
            )
            Spacer(Modifier.height(10.dp))
            StajyeriTextField(
                value = district,
                onValueChange = { district = it },
                label = "İlçe *",
                placeholder = "Kadıköy",
            )
            Spacer(Modifier.height(10.dp))
            StajyeriTextField(
                value = tax,
                onValueChange = { tax = it },
                label = "Vergi numarası (opsiyonel)",
                placeholder = "1234567890",
            )
            Spacer(Modifier.height(10.dp))
            StajyeriTextField(
                value = zone,
                onValueChange = { zone = it },
                label = "Sanayi bölgesi (opsiyonel)",
                placeholder = "Örn: Gebze OSB",
            )
            Spacer(Modifier.height(10.dp))
            StajyeriTextField(
                value = site,
                onValueChange = { site = it },
                label = "Web sitesi (opsiyonel)",
                placeholder = "örn: www.sirketiniz.com",
            )
            Spacer(Modifier.height(12.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "Usta öğretici",
                        style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Bold),
                        color = TextStrong,
                    )
                    Text(
                        text = "İşletmede eğitim verecek usta öğretici mevcut",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                    )
                }
                Switch(
                    checked = master,
                    onCheckedChange = { master = it },
                    colors = SwitchDefaults.colors(
                        checkedThumbColor = Primary,
                        checkedTrackColor = PrimarySoft,
                    ),
                )
            }
            Spacer(Modifier.height(14.dp))
            PrimaryButton(
                text = if (company == null) "Şirket bilgilerini kaydet" else "Şirket bilgilerini güncelle",
                onClick = {
                    onSave(
                        name,
                        city,
                        district,
                        tax.ifBlank { null },
                        zone.ifBlank { null },
                        master,
                        site.ifBlank { null },
                    )
                },
            )
        }
    }
}

// ---------- Küçük bileşenler ----------

@Composable
private fun MiniInfo(label: String, value: String) {
    Column {
        Text(
            text = label,
            style = MaterialTheme.typography.labelSmall,
            color = TextSoft,
        )
        Text(
            text = value,
            style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Black),
            color = TextStrong,
        )
    }
}

@Composable
private fun SmallAction(
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    label: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    tint: androidx.compose.ui.graphics.Color = Primary,
    container: androidx.compose.ui.graphics.Color = PrimarySoft,
) {
    Row(
        modifier = modifier
            .background(container, RoundedCornerShape(Dimens.radiusMd))
            .clickable { onClick() }
            .padding(vertical = 10.dp),
        horizontalArrangement = Arrangement.Center,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            icon,
            contentDescription = null,
            tint = tint,
            modifier = Modifier.size(16.dp),
        )
        Spacer(Modifier.width(6.dp))
        Text(
            text = label,
            style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold),
            color = tint,
        )
    }
}

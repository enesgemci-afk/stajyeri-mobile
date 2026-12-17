package com.stajyeri.android.ui.staj

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material.icons.rounded.Event
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material.icons.rounded.Warning
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.remote.dto.StajEntryDto
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.ApplicationStatusBadge
import com.stajyeri.android.ui.components.CompanyLogo
import com.stajyeri.android.ui.components.ConfirmDialog
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.LoadingState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong
import kotlinx.coroutines.delay
import java.time.LocalDate

/**
 * Staj Defteri — **Kontrol Merkezi**.
 *
 * Ekranda 3–4 aksiyon kuralı:
 *   • alt sabit çubuk → "Yeni Gün Ekle"
 *   • kontrol kartı   → "Bu günü yaz" (yalnızca eksikse), "Haftayı Kopyala", "Defteri Paylaş"
 *
 * Eksik gün satırındaki "İzin" bağlamsal bir satır kontrolüdür; eylem sayısına
 * girmez. Sözleşme: `shared/JOURNAL_RULES.md`.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun StajEntriesScreen(
    applicationId: String,
    studentId: String,
    applicationStatus: String,
    onBack: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: StajEntriesViewModel = viewModel(
        factory = viewModelFactory {
            initializer { StajEntriesViewModel(container, applicationId, studentId) }
        }
    )
    val state by viewModel.uiState.collectAsState()
    val context = LocalContext.current

    var dateField by remember { mutableStateOf(LocalDate.now().toString()) }
    var workField by remember { mutableStateOf("") }
    var hoursField by remember { mutableStateOf("") }
    var editingId by remember { mutableStateOf<String?>(null) }
    var deleteTarget by remember { mutableStateOf<StajEntryDto?>(null) }
    var showEditor by remember { mutableStateOf(false) }
    var toastMessage by remember { mutableStateOf<String?>(null) }
    var targetInput by remember { mutableStateOf(viewModel.savedTargetHours?.toString().orEmpty()) }

    // Hedef saat — yazarken kaydedilir (debounce).
    LaunchedEffect(targetInput) {
        delay(500)
        viewModel.setTargetHours(targetInput.trim().toIntOrNull())
    }

    // Geçici bilgi (kopyalandı gibi) — kendiliğinden kapanır.
    LaunchedEffect(toastMessage) {
        if (toastMessage != null) {
            delay(2600)
            toastMessage = null
        }
    }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = "Staj Defteri",
                onBack = onBack,
            )
        },
        bottomBar = {
            JournalBottomBar(
                enabled = applicationStatus == AppConstants.STATUS_APPROVED,
                onNewEntry = {
                    editingId = null
                    dateField = LocalDate.now().toString()
                    workField = ""
                    hoursField = ""
                    showEditor = true
                },
            )
        },
    ) { padding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding),
        ) {
        when (val current = state) {
            is StajEntriesUiState.Loading -> LoadingState()

            is StajEntriesUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
            )

            is StajEntriesUiState.Success -> {
                LazyColumn(
                    modifier = Modifier.fillMaxSize(),
                    contentPadding = androidx.compose.foundation.layout.PaddingValues(
                        start = 16.dp,
                        end = 16.dp,
                        top = 12.dp,
                        bottom = 24.dp,
                    ),
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    // ---------- Hero (şirket + durum) ----------
                    item {
                        JournalHero(
                            jobTitle = current.jobTitle,
                            companyName = current.companyName,
                            logoUrl = current.logoUrl,
                            logoColor = current.logoColor,
                            status = applicationStatus,
                        )
                    }

                    // ---------- Kontrol merkezi ----------
                    item {
                        JournalControlCard(
                            analysis = current.analysis,
                            targetInput = targetInput,
                            onTargetInputChange = { targetInput = it },
                            onWriteDay = { day ->
                                editingId = null
                                dateField = day.toString()
                                workField = ""
                                hoursField = ""
                                showEditor = true
                            },
                            onWriteToday = {
                                editingId = null
                                dateField = LocalDate.now().toString()
                                workField = ""
                                hoursField = ""
                                showEditor = true
                            },
                            onToggleExcused = { day -> viewModel.toggleExcused(day) },
                            onCopyWeek = {
                                val report = viewModel.buildWeeklyReport()
                                if (report.isBlank()) {
                                    toastMessage = "Bu haftanın özeti için kayıt yok."
                                } else {
                                    copyToClipboard(context, report)
                                    toastMessage = "Haftalık özet panoya kopyalandı."
                                }
                            },
                            onShareAll = {
                                val report = viewModel.buildFullReport()
                                if (report.isBlank()) {
                                    toastMessage = "Paylaşılacak defter kaydı yok."
                                } else {
                                    shareText(context, report)
                                }
                            },
                        )
                    }

                    current.errorMessage?.let { error ->
                        item {
                            NoticeCard(
                                text = error,
                                containerColor = DangerSoft,
                                contentColor = Danger,
                            )
                        }
                    }

                    current.notice?.let { notice ->
                        item {
                            NoticeCard(text = notice, icon = Icons.Rounded.MenuBook)
                        }
                    }

                    item {
                        NoticeCard(
                            text = Messages.STAJ_ENTRY_DAILY_NOTICE,
                            icon = Icons.Rounded.Info,
                        )
                    }

                    if (applicationStatus != AppConstants.STATUS_APPROVED) {
                        item {
                            NoticeCard(
                                text = Messages.STAJ_ENTRY_ONLY_APPROVED,
                                icon = Icons.Rounded.Warning,
                                containerColor = AccentSoft,
                                contentColor = Accent,
                            )
                        }
                    }

                    // ---------- Günlükler ----------
                    item {
                        Text(
                            text = "Günlükler (${current.entries.size})",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                    }

                    if (current.entries.isEmpty()) {
                        item {
                            EmptyState(
                                icon = Icons.Rounded.MenuBook,
                                title = "Defterin henüz boş",
                                description = if (applicationStatus == AppConstants.STATUS_APPROVED) {
                                    Messages.STAJ_ENTRY_EMPTY_HINT
                                } else {
                                    Messages.STAJ_ENTRY_EMPTY_HINT_BLOCKED
                                },
                            )
                        }
                    } else {
                        items(items = current.entries, key = { it.id }) { entry ->
                            StajEntryCard(
                                entry = entry,
                                onEdit = {
                                    editingId = entry.id
                                    dateField = entry.entryDate
                                    workField = entry.workDone
                                    hoursField = entry.hours?.toString().orEmpty()
                                    showEditor = true
                                },
                                onDelete = { deleteTarget = entry },
                            )
                        }
                    }
                }
            }
        }

            // Geçici bilgi katmanı (kopyalandı gibi).
            toastMessage?.let { message ->
                NoticeCard(
                    text = message,
                    icon = Icons.Rounded.CheckCircle,
                    modifier = Modifier
                        .align(Alignment.BottomCenter)
                        .padding(horizontal = 16.dp, vertical = 16.dp),
                )
            }
        }
    }

    // ---------- Yeni gün / düzenleme sheet ----------
    if (showEditor) {
        ModalBottomSheet(
            onDismissRequest = { showEditor = false },
        ) {
            JournalEditorSheet(
                editing = editingId != null,
                dateField = dateField,
                workField = workField,
                hoursField = hoursField,
                onDateChange = { dateField = it },
                onWorkChange = { workField = it },
                onHoursChange = { hoursField = it.filter { c -> c.isDigit() }.take(2) },
                onSave = {
                    val hours = hoursField.trim().toIntOrNull()
                    if (editingId == null) {
                        viewModel.addEntry(dateField, workField, hours)
                    } else {
                        viewModel.updateEntry(editingId!!, dateField, workField, hours)
                    }
                    workField = ""
                    hoursField = ""
                    editingId = null
                    showEditor = false
                },
                onCancel = {
                    editingId = null
                    workField = ""
                    hoursField = ""
                    showEditor = false
                },
            )
        }
    }

    deleteTarget?.let { entry ->
        ConfirmDialog(
            title = "Kaydı sil",
            message = "${entry.entryDate} tarihli kayıt silinecek. Emin misin?",
            confirmText = "Sil",
            onConfirm = {
                viewModel.deleteEntry(entry.id)
                deleteTarget = null
            },
            onDismiss = { deleteTarget = null },
        )
    }
}

// ---------- Hero (şirket + durum) ----------

@Composable
private fun JournalHero(
    jobTitle: String,
    companyName: String,
    logoUrl: String?,
    logoColor: String?,
    status: String,
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        CompanyLogo(
            logoUrl = logoUrl,
            logoColor = logoColor,
            companyName = companyName,
            size = 56,
        )

        Spacer(Modifier.width(12.dp))

        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = jobTitle.ifBlank { "Staj" },
                style = MaterialTheme.typography.titleMedium,
                color = TextStrong,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
            )
            Spacer(Modifier.height(2.dp))
            Text(
                text = companyName.ifBlank { "İşletme" },
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Spacer(Modifier.height(6.dp))
            ApplicationStatusBadge(status = status)
        }
    }
}

// ---------- Alt sabit eylem çubuğu ----------
@Composable
private fun JournalBottomBar(
    enabled: Boolean,
    onNewEntry: () -> Unit,
) {
    androidx.compose.material3.Surface(color = Surface) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .navigationBarsPadding()
                .padding(horizontal = 16.dp, vertical = 12.dp),
        ) {
            PrimaryButton(
                text = "Yeni Gün Ekle",
                onClick = onNewEntry,
                enabled = enabled,
                leadingIcon = Icons.Rounded.Add,
                modifier = Modifier.fillMaxWidth(),
            )
        }
    }
}

// ---------- Yeni gün / düzenleme formu ----------

@Composable
private fun JournalEditorSheet(
    editing: Boolean,
    dateField: String,
    workField: String,
    hoursField: String,
    onDateChange: (String) -> Unit,
    onWorkChange: (String) -> Unit,
    onHoursChange: (String) -> Unit,
    onSave: () -> Unit,
    onCancel: () -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp)
            .padding(bottom = 24.dp),
    ) {
        Text(
            text = if (editing) "Kaydı Düzenle" else "Yeni Gün Ekle",
            style = MaterialTheme.typography.titleMedium,
            color = Navy,
        )
        Spacer(Modifier.height(12.dp))

        StajyeriTextField(
            value = dateField,
            onValueChange = onDateChange,
            label = "Tarih (YYYY-AA-GG)",
            placeholder = "2026-11-04",
            leadingIcon = Icons.Rounded.Event,
        )
        Spacer(Modifier.height(12.dp))
        StajyeriTextField(
            value = workField,
            onValueChange = onWorkChange,
            label = "Yapılan İş",
            placeholder = "Bugün neler yaptın?",
            singleLine = false,
            minLines = 3,
            maxLines = 6,
        )
        Spacer(Modifier.height(12.dp))
        StajyeriTextField(
            value = hoursField,
            onValueChange = onHoursChange,
            label = "Saat (opsiyonel)",
            placeholder = "Örn. 8",
            keyboardType = KeyboardType.Number,
        )
        Spacer(Modifier.height(16.dp))

        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            PrimaryButton(
                text = if (editing) "Güncelle" else "Kaydet",
                onClick = onSave,
                leadingIcon = if (editing) Icons.Rounded.Check else Icons.Rounded.Add,
                modifier = Modifier.weight(1f),
            )
            SecondaryButton(
                text = "Vazgeç",
                onClick = onCancel,
                modifier = Modifier.weight(1f),
            )
        }
    }
}

// ---------- Günlük kartı ----------

@Composable
private fun StajEntryCard(
    entry: StajEntryDto,
    onEdit: () -> Unit,
    onDelete: () -> Unit,
) {
    StajyeriCard {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    Icons.Rounded.Event,
                    contentDescription = null,
                    tint = Primary,
                    modifier = Modifier.size(18.dp),
                )
                Spacer(Modifier.width(6.dp))
                Text(
                    text = entry.entryDate,
                    style = MaterialTheme.typography.titleSmall,
                    color = Navy,
                )
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                SecondaryButton(
                    text = "Düzenle",
                    onClick = onEdit,
                    leadingIcon = Icons.Rounded.Edit,
                    modifier = Modifier.width(120.dp),
                )
                Spacer(Modifier.width(8.dp))
                SecondaryButton(
                    text = "Sil",
                    onClick = onDelete,
                    leadingIcon = Icons.Rounded.Delete,
                    modifier = Modifier.width(90.dp),
                )
            }
        }

        Spacer(Modifier.height(8.dp))

        Text(
            text = entry.workDone,
            style = MaterialTheme.typography.bodyLarge,
            color = TextStrong,
        )

        if (entry.hours != null) {
            Spacer(Modifier.height(8.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    Icons.Rounded.Schedule,
                    contentDescription = null,
                    tint = TextSoft,
                    modifier = Modifier.size(16.dp),
                )
                Spacer(Modifier.width(4.dp))
                Text(
                    text = "${entry.hours} saat",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
            }
        }
    }
}

// ---------- Paylaşım yardımcıları ----------

private fun copyToClipboard(context: Context, text: String) {
    val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
    clipboard?.setPrimaryClip(ClipData.newPlainText("Staj Defteri — Haftalık Özet", text))
}

private fun shareText(context: Context, text: String) {
    val share = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_SUBJECT, "Staj Defteri")
        putExtra(Intent.EXTRA_TEXT, text)
    }
    context.startActivity(Intent.createChooser(share, "Defteri paylaş"))
}

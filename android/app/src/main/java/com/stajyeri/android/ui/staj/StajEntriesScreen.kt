package com.stajyeri.android.ui.staj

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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material.icons.rounded.Event
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material3.Icon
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
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.remote.dto.StajEntryDto
import com.stajyeri.android.rememberAppContainer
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
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong
import java.time.LocalDate

@Composable
fun StajEntriesScreen(
    applicationId: String,
    studentId: String,
    onBack: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: StajEntriesViewModel = viewModel(
        factory = viewModelFactory {
            initializer { StajEntriesViewModel(container, applicationId, studentId) }
        }
    )
    val state by viewModel.uiState.collectAsState()

    var dateField by remember { mutableStateOf(LocalDate.now().toString()) }
    var workField by remember { mutableStateOf("") }
    var hoursField by remember { mutableStateOf("") }
    var editingId by remember { mutableStateOf<String?>(null) }
    var deleteTarget by remember { mutableStateOf<StajEntryDto?>(null) }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = "Staj Defteri",
                onBack = onBack,
            )
        },
    ) { padding ->
        when (val current = state) {
            is StajEntriesUiState.Loading -> LoadingState(modifier = Modifier.padding(padding))

            is StajEntriesUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is StajEntriesUiState.Success -> {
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
                    item {
                        NoticeCard(
                            text = Messages.STAJ_ENTRY_ONLY_APPROVED +
                                " Günlük yaptığın işleri kaydet, staj bitince belgen hazır olsun.",
                            icon = Icons.Rounded.Info,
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

                    // ---------- Yeni gün ekle / düzenle ----------
                    item {
                        StajyeriCard {
                            Text(
                                text = if (editingId == null) "Yeni Gün Ekle" else "Kaydı Düzenle",
                                style = MaterialTheme.typography.titleMedium,
                                color = Navy,
                            )
                            Spacer(Modifier.height(12.dp))

                            StajyeriTextField(
                                value = dateField,
                                onValueChange = { dateField = it },
                                label = "Tarih (YYYY-AA-GG)",
                                placeholder = "2026-11-04",
                                leadingIcon = Icons.Rounded.Event,
                            )
                            Spacer(Modifier.height(12.dp))
                            StajyeriTextField(
                                value = workField,
                                onValueChange = { workField = it },
                                label = "Yapılan İş",
                                placeholder = "Bugün neler yaptın?",
                                singleLine = false,
                                minLines = 3,
                                maxLines = 6,
                            )
                            Spacer(Modifier.height(12.dp))
                            StajyeriTextField(
                                value = hoursField,
                                onValueChange = { hoursField = it.filter { c -> c.isDigit() }.take(2) },
                                label = "Saat (opsiyonel)",
                                placeholder = "Örn. 8",
                                keyboardType = KeyboardType.Number,
                            )
                            Spacer(Modifier.height(16.dp))

                            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                                PrimaryButton(
                                    text = if (editingId == null) "Kaydet" else "Güncelle",
                                    onClick = {
                                        val hours = hoursField.trim().toIntOrNull()
                                        if (editingId == null) {
                                            viewModel.addEntry(dateField, workField, hours)
                                        } else {
                                            viewModel.updateEntry(editingId!!, dateField, workField, hours)
                                        }
                                        workField = ""
                                        hoursField = ""
                                        editingId = null
                                    },
                                    leadingIcon = Icons.Rounded.Add,
                                    modifier = Modifier.weight(1f),
                                )
                                if (editingId != null) {
                                    SecondaryButton(
                                        text = "Vazgeç",
                                        onClick = {
                                            editingId = null
                                            workField = ""
                                            hoursField = ""
                                        },
                                        modifier = Modifier.weight(1f),
                                    )
                                }
                            }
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
                                description = "Her staj günü için kısa bir not ekle; unutma, aynı güne tek kayıt girebilirsin.",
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
                                },
                                onDelete = { deleteTarget = entry },
                            )
                        }
                    }
                }
            }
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
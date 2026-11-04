package com.stajyeri.android.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.KeyboardArrowDown
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

/**
 * Alan seçimi iki sekmede: "Meslek Alanı (MESEM)" ve "Üniversite Stajı"
 * (constants.json → fieldTabs).
 */
@Composable
fun FieldSelectDialog(
    selected: Set<String>,
    multiSelect: Boolean,
    onResult: (Set<String>) -> Unit,
    onDismiss: () -> Unit,
    title: String = "Alan Seçimi",
) {
    var activeTab by remember { mutableIntStateOf(0) }
    val draft = remember { mutableStateOf(selected.toMutableSet()) }
    val tabs = AppConstants.fieldTabs

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(title, color = Navy) },
        text = {
            Column(modifier = Modifier.fillMaxWidth()) {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    tabs.forEachIndexed { index, tab ->
                        val active = index == activeTab
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .heightIn(min = 44.dp)
                                .border(
                                    1.dp,
                                    if (active) Primary else Border,
                                    RoundedCornerShape(Dimens.radiusMd),
                                )
                                .background(
                                    if (active) PrimarySoft else Bg,
                                    RoundedCornerShape(Dimens.radiusMd),
                                )
                                .clickable { activeTab = index }
                                .padding(vertical = 10.dp, horizontal = 8.dp),
                            contentAlignment = Alignment.Center,
                        ) {
                            Text(
                                text = tab.label,
                                style = MaterialTheme.typography.bodySmall,
                                color = if (active) Primary else TextMuted,
                                fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                            )
                        }
                    }
                }

                Spacer(Modifier.height(12.dp))

                LazyColumn(modifier = Modifier.heightIn(max = 380.dp)) {
                    items(
                        items = tabs[activeTab].fields,
                        key = { it },
                    ) { field ->
                        val isSelected = field in draft.value
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    val next = draft.value.toMutableSet()
                                    if (multiSelect) {
                                        if (isSelected) next.remove(field) else next.add(field)
                                    } else {
                                        next.clear()
                                        next.add(field)
                                    }
                                    draft.value = next
                                    if (!multiSelect) {
                                        onResult(next)
                                        onDismiss()
                                    }
                                }
                                .padding(vertical = 12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween,
                        ) {
                            Text(
                                text = field,
                                style = MaterialTheme.typography.bodyLarge,
                                color = if (isSelected) Primary else TextStrong,
                            )
                            if (isSelected) {
                                Icon(
                                    Icons.Rounded.Check,
                                    contentDescription = "Seçili",
                                    tint = Primary,
                                    modifier = Modifier.size(18.dp),
                                )
                            }
                        }
                    }
                }

                if (multiSelect && draft.value.isNotEmpty()) {
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = "${draft.value.size} alan seçildi",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                    )
                }
            }
        },
        confirmButton = {
            if (multiSelect) {
                TextButton(onClick = {
                    onResult(draft.value.toSet())
                    onDismiss()
                }) {
                    Text("Uygula", color = Primary)
                }
            } else {
                TextButton(onClick = {
                    onResult(emptySet())
                    onDismiss()
                }) {
                    Text("Temizle", color = TextSoft)
                }
            }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) {
                Text("Kapat", color = TextSoft)
            }
        },
    )
}

/** Tek seçimli alan alanı (form alanları için). */
@Composable
fun FieldPickerField(
    label: String,
    value: String?,
    onValueChange: (String?) -> Unit,
    modifier: Modifier = Modifier,
    placeholder: String = "Alan seçiniz",
) {
    var open by remember { mutableStateOf(false) }

    Column(modifier = modifier.fillMaxWidth()) {
        Text(text = label, style = MaterialTheme.typography.bodySmall, color = TextSoft)
        Spacer(Modifier.height(6.dp))
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = Dimens.minTouchTarget)
                .border(1.dp, Border, RoundedCornerShape(Dimens.radiusMd))
                .background(Bg, RoundedCornerShape(Dimens.radiusMd))
                .clickable { open = true }
                .padding(horizontal = 14.dp, vertical = 12.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = value?.takeIf { it.isNotBlank() } ?: placeholder,
                color = if (value.isNullOrBlank()) TextFaint else TextStrong,
                style = MaterialTheme.typography.bodyLarge,
            )
            Icon(
                Icons.Rounded.KeyboardArrowDown,
                contentDescription = null,
                tint = TextSoft,
                modifier = Modifier.size(20.dp),
            )
        }
    }

    if (open) {
        FieldSelectDialog(
            selected = value?.let { setOf(it) } ?: emptySet(),
            multiSelect = false,
            onResult = { set -> onValueChange(set.firstOrNull()) },
            onDismiss = { open = false },
            title = label,
        )
    }
}
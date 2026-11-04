package com.stajyeri.android.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.KeyboardArrowDown
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.Warning
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentLight
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.BorderSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.PrimarySoft20
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

// ---------- Tasarım sabitleri (DESIGN_TOKENS.md) ----------

object Dimens {
    val radiusSm = 8.dp
    val radiusMd = 12.dp
    val radiusLg = 16.dp
    val radiusXl = 24.dp
    val screenPadding = 16.dp
    val cardPadding = 16.dp
    val sectionGap = 24.dp
    val minTouchTarget = 48.dp
}

// ---------- Kart ----------

@Composable
fun StajyeriCard(
    modifier: Modifier = Modifier,
    onClick: (() -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit,
) {
    val base = modifier
        .fillMaxWidth()
        .then(if (onClick != null) Modifier.clickable { onClick() } else Modifier)
    Surface(
        modifier = base,
        shape = RoundedCornerShape(Dimens.radiusLg),
        color = Surface,
        shadowElevation = 2.dp,
        border = androidx.compose.foundation.BorderStroke(1.dp, Border),
    ) {
        Column(
            modifier = Modifier.padding(Dimens.cardPadding),
            content = content,
        )
    }
}

// ---------- Butonlar ----------

@Composable
fun PrimaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    loading: Boolean = false,
    leadingIcon: ImageVector? = null,
) {
    Button(
        onClick = onClick,
        enabled = enabled && !loading,
        modifier = modifier
            .fillMaxWidth()
            .height(Dimens.minTouchTarget),
        shape = RoundedCornerShape(Dimens.radiusMd),
        colors = ButtonDefaults.buttonColors(
            containerColor = Primary,
            contentColor = Surface,
            disabledContainerColor = BorderSoft,
            disabledContentColor = TextSoft,
        ),
    ) {
        if (loading) {
            CircularProgressIndicator(
                modifier = Modifier.size(20.dp),
                color = Surface,
                strokeWidth = 2.dp,
            )
        } else {
            if (leadingIcon != null) {
                Icon(leadingIcon, contentDescription = null, modifier = Modifier.size(18.dp))
                Spacer(Modifier.width(8.dp))
            }
            Text(text = text, style = MaterialTheme.typography.titleSmall)
        }
    }
}

@Composable
fun AccentButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    leadingIcon: ImageVector? = null,
) {
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(Dimens.minTouchTarget)
            .background(
                brush = Brush.horizontalGradient(listOf(Accent, AccentLight)),
                shape = RoundedCornerShape(Dimens.radiusMd),
            )
            .clickable(enabled = enabled) { onClick() },
        contentAlignment = Alignment.Center,
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            if (leadingIcon != null) {
                Icon(
                    leadingIcon,
                    contentDescription = null,
                    tint = Surface,
                    modifier = Modifier.size(18.dp),
                )
                Spacer(Modifier.width(8.dp))
            }
            Text(
                text = text,
                style = MaterialTheme.typography.titleSmall,
                color = Surface,
            )
        }
    }
}

@Composable
fun SecondaryButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    leadingIcon: ImageVector? = null,
) {
    OutlinedButton(
        onClick = onClick,
        enabled = enabled,
        modifier = modifier
            .fillMaxWidth()
            .height(Dimens.minTouchTarget),
        shape = RoundedCornerShape(Dimens.radiusMd),
        border = androidx.compose.foundation.BorderStroke(1.dp, Border),
        colors = ButtonDefaults.outlinedButtonColors(contentColor = TextStrong),
    ) {
        if (leadingIcon != null) {
            Icon(leadingIcon, contentDescription = null, modifier = Modifier.size(18.dp))
            Spacer(Modifier.width(8.dp))
        }
        Text(text = text, style = MaterialTheme.typography.titleSmall)
    }
}

// ---------- Rozetler ----------

@Composable
fun Badge(
    text: String,
    containerColor: Color,
    contentColor: Color,
    borderColor: Color,
    modifier: Modifier = Modifier,
) {
    Box(
        modifier = modifier
            .border(1.dp, borderColor, RoundedCornerShape(Dimens.radiusXl))
            .background(containerColor, RoundedCornerShape(Dimens.radiusXl))
            .padding(horizontal = 10.dp, vertical = 4.dp),
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.labelSmall.copy(letterSpacing = 0.8.sp),
            color = contentColor,
        )
    }
}

/**
 * Başvuru durumu rozetleri (lib/appStatus.ts birebir):
 * pending → "İncelemede" (amber), approved → "Olumlu" (emerald), rejected → "Olumsuz" (kırmızı)
 */
private data class StatusStyle(
    val label: String,
    val container: Color,
    val content: Color,
    val border: Color,
)

@Composable
fun ApplicationStatusBadge(status: String?, modifier: Modifier = Modifier) {
    val style = when (status) {
        AppConstants.STATUS_APPROVED ->
            StatusStyle("Olumlu", SuccessSoft, Success, Success)

        AppConstants.STATUS_REJECTED ->
            StatusStyle("Olumsuz", DangerSoft, Danger, Danger)

        else ->
            StatusStyle("İncelemede", Color(0xFFFFFBEB), Color(0xFFB45309), Color(0xFFFDE68A))
    }
    Badge(
        text = style.label,
        containerColor = style.container,
        contentColor = style.content,
        borderColor = style.border,
        modifier = modifier,
    )
}

@Composable
fun SoftBadge(
    text: String,
    containerColor: Color = PrimarySoft,
    contentColor: Color = Primary,
    borderColor: Color = PrimarySoft20,
    modifier: Modifier = Modifier,
) {
    Badge(
        text = text,
        containerColor = containerColor,
        contentColor = contentColor,
        borderColor = borderColor,
        modifier = modifier,
    )
}

// ---------- Durum ekranları ----------

@Composable
fun LoadingState(modifier: Modifier = Modifier, label: String = "Yükleniyor...") {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(32.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
    ) {
        CircularProgressIndicator(color = Primary)
        Spacer(Modifier.height(12.dp))
        Text(text = label, style = MaterialTheme.typography.bodySmall, color = TextSoft)
    }
}

@Composable
fun ErrorState(
    message: String,
    onRetry: (() -> Unit)? = null,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
    ) {
        Icon(
            Icons.Rounded.Warning,
            contentDescription = null,
            tint = Danger,
            modifier = Modifier.size(48.dp),
        )
        Spacer(Modifier.height(12.dp))
        Text(
            text = message,
            style = MaterialTheme.typography.bodyMedium,
            color = TextMuted,
            textAlign = TextAlign.Center,
        )
        if (onRetry != null) {
            Spacer(Modifier.height(16.dp))
            SecondaryButton(text = "Tekrar Dene", onClick = onRetry, modifier = Modifier.width(200.dp))
        }
    }
}

@Composable
fun EmptyState(
    icon: ImageVector,
    title: String,
    description: String,
    actionText: String? = null,
    onAction: (() -> Unit)? = null,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(32.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
    ) {
        Icon(icon, contentDescription = null, tint = TextFaint, modifier = Modifier.size(48.dp))
        Spacer(Modifier.height(12.dp))
        Text(
            text = title,
            style = MaterialTheme.typography.titleSmall,
            color = Navy,
            textAlign = TextAlign.Center,
        )
        Spacer(Modifier.height(6.dp))
        Text(
            text = description,
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
            textAlign = TextAlign.Center,
        )
        if (actionText != null && onAction != null) {
            Spacer(Modifier.height(16.dp))
            PrimaryButton(text = actionText, onClick = onAction, modifier = Modifier.width(220.dp))
        }
    }
}

/** Skeleton bloklar (yükleniyor listeleri için). */
@Composable
fun SkeletonBox(modifier: Modifier = Modifier) {
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(96.dp)
            .background(Border, RoundedCornerShape(Dimens.radiusMd)),
    )
}

// ---------- Başlık ----------

@Composable
fun SectionHeader(
    title: String,
    actionText: String? = null,
    onAction: (() -> Unit)? = null,
    modifier: Modifier = Modifier,
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(text = title, style = MaterialTheme.typography.titleMedium, color = Navy)
        if (actionText != null && onAction != null) {
            TextButton(onClick = onAction, modifier = Modifier.heightIn(min = 44.dp)) {
                Text(text = actionText, color = Primary, style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}

// ---------- Giriş alanları ----------

@Composable
fun StajyeriTextField(
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    label: String? = null,
    placeholder: String? = null,
    leadingIcon: ImageVector? = null,
    isPassword: Boolean = false,
    passwordVisible: Boolean = false,
    onTogglePasswordVisibility: (() -> Unit)? = null,
    keyboardType: KeyboardType = KeyboardType.Text,
    isError: Boolean = false,
    errorMessage: String? = null,
    singleLine: Boolean = true,
    minLines: Int = 1,
    maxLines: Int = 10,
    enabled: Boolean = true,
) {
    Column(modifier = modifier.fillMaxWidth()) {
        OutlinedTextField(
            value = value,
            onValueChange = onValueChange,
            modifier = Modifier.fillMaxWidth(),
            label = label?.let { { Text(it) } },
            placeholder = placeholder?.let { { Text(it, color = TextFaint) } },
            leadingIcon = leadingIcon?.let { { Icon(it, contentDescription = null, tint = TextSoft) } },
            trailingIcon = if (isPassword && onTogglePasswordVisibility != null) {
                {
                    TextButton(onClick = onTogglePasswordVisibility, modifier = Modifier.heightIn(min = 44.dp)) {
                        Text(
                            text = if (passwordVisible) "Gizle" else "Göster",
                            color = Primary,
                            style = MaterialTheme.typography.bodySmall,
                        )
                    }
                }
            } else {
                null
            },
            visualTransformation = if (isPassword && !passwordVisible) {
                PasswordVisualTransformation()
            } else {
                VisualTransformation.None
            },
            keyboardOptions = KeyboardOptions(keyboardType = keyboardType),
            isError = isError,
            singleLine = singleLine,
            minLines = minLines,
            maxLines = maxLines,
            enabled = enabled,
            shape = RoundedCornerShape(Dimens.radiusMd),
            colors = OutlinedTextFieldDefaults.colors(
                focusedBorderColor = Primary,
                unfocusedBorderColor = Border,
                errorBorderColor = Danger,
                focusedContainerColor = Bg,
                unfocusedContainerColor = Bg,
                cursorColor = Primary,
                focusedTextColor = TextStrong,
                unfocusedTextColor = TextStrong,
                focusedLabelColor = Primary,
                unfocusedLabelColor = TextSoft,
            ),
        )
        if (isError && !errorMessage.isNullOrBlank()) {
            Spacer(Modifier.height(4.dp))
            Text(text = errorMessage, color = Danger, style = MaterialTheme.typography.bodySmall)
        }
    }
}

// ---------- Chip (filtre) ----------

@Composable
fun SelectChip(
    text: String,
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val background = if (selected) PrimarySoft else Surface
    val content = if (selected) Primary else TextMuted
    val border = if (selected) Primary else Border
    Box(
        modifier = modifier
            .heightIn(min = 40.dp)
            .border(1.dp, border, RoundedCornerShape(Dimens.radiusXl))
            .background(background, RoundedCornerShape(Dimens.radiusXl))
            .clickable { onClick() }
            .padding(horizontal = 14.dp, vertical = 8.dp),
        contentAlignment = Alignment.Center,
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            if (selected) {
                Icon(
                    Icons.Rounded.Check,
                    contentDescription = null,
                    tint = Primary,
                    modifier = Modifier.size(14.dp),
                )
                Spacer(Modifier.width(4.dp))
            }
            Text(
                text = text,
                color = content,
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
            )
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun ChipFlow(
    chips: List<String>,
    selected: Set<String>,
    onToggle: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    FlowRow(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        chips.forEach { chip ->
            SelectChip(
                text = chip,
                selected = chip in selected,
                onClick = { onToggle(chip) },
            )
        }
    }
}

// ---------- Seçim alanı (diyalog tabanlı; tek seçim) ----------

@Composable
fun PickerField(
    label: String,
    value: String?,
    options: List<String>,
    onValueChange: (String?) -> Unit,
    modifier: Modifier = Modifier,
    placeholder: String = "Seçiniz",
    allowClear: Boolean = true,
) {
    var dialogOpen by remember { mutableStateOf(false) }

    Column(modifier = modifier.fillMaxWidth()) {
        Text(text = label, style = MaterialTheme.typography.bodySmall, color = TextSoft)
        Spacer(Modifier.height(6.dp))
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .heightIn(min = Dimens.minTouchTarget)
                .border(1.dp, Border, RoundedCornerShape(Dimens.radiusMd))
                .background(Bg, RoundedCornerShape(Dimens.radiusMd))
                .clickable { dialogOpen = true }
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

    if (dialogOpen) {
        androidx.compose.material3.AlertDialog(
            onDismissRequest = { dialogOpen = false },
            title = { Text(label) },
            text = {
                androidx.compose.foundation.lazy.LazyColumn(
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    if (allowClear) {
                        item {
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .clickable {
                                        onValueChange(null)
                                        dialogOpen = false
                                    }
                                    .padding(vertical = 12.dp),
                                verticalAlignment = Alignment.CenterVertically,
                            ) {
                                Icon(
                                    Icons.Rounded.Close,
                                    contentDescription = "Temizle",
                                    tint = TextSoft,
                                    modifier = Modifier.size(18.dp),
                                )
                                Spacer(Modifier.width(8.dp))
                                Text("Temizle", color = TextMuted)
                            }
                        }
                    }
                    items(
                        items = options,
                        key = { it },
                    ) { option ->
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    onValueChange(option)
                                    dialogOpen = false
                                }
                                .padding(vertical = 12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween,
                        ) {
                            Text(
                                text = option,
                                color = if (option == value) Primary else TextStrong,
                                fontWeight = if (option == value) FontWeight.Bold else FontWeight.Medium,
                            )
                            if (option == value) {
                                Icon(
                                    Icons.Rounded.Check,
                                    contentDescription = null,
                                    tint = Primary,
                                    modifier = Modifier.size(18.dp),
                                )
                            }
                        }
                    }
                }
            },
            confirmButton = {
                TextButton(onClick = { dialogOpen = false }) {
                    Text("Kapat", color = Primary)
                }
            },
        )
    }
}

// ---------- Bilgi satırı ----------

@Composable
fun InfoRow(
    icon: ImageVector,
    label: String,
    value: String,
    modifier: Modifier = Modifier,
    valueColor: Color = TextStrong,
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .padding(vertical = 6.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, contentDescription = null, tint = TextSoft, modifier = Modifier.size(18.dp))
        Spacer(Modifier.width(10.dp))
        Text(
            text = label,
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
            modifier = Modifier.width(110.dp),
        )
        Text(
            text = value,
            style = MaterialTheme.typography.bodyMedium,
            color = valueColor,
        )
    }
}

// ---------- Onay diyaloğu ----------

@Composable
fun ConfirmDialog(
    title: String,
    message: String,
    confirmText: String = "Tamam",
    dismissText: String = "Vazgeç",
    onConfirm: () -> Unit,
    onDismiss: () -> Unit,
) {
    androidx.compose.material3.AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text(title, color = Navy) },
        text = { Text(message, color = TextMuted) },
        confirmButton = {
            TextButton(onClick = onConfirm) { Text(confirmText, color = Primary) }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) { Text(dismissText, color = TextSoft) }
        },
    )
}

/** Arama kutusu (Anasayfa + Keşfet). */
@Composable
fun SearchField(
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    placeholder: String = "İlan, işletme veya şehir ara",
) {
    OutlinedTextField(
        value = value,
        onValueChange = onValueChange,
        modifier = modifier.fillMaxWidth(),
        placeholder = { Text(placeholder, color = TextFaint) },
        leadingIcon = { Icon(Icons.Rounded.Search, contentDescription = "Ara", tint = TextSoft) },
        trailingIcon = if (value.isNotEmpty()) {
            {
                TextButton(
                    onClick = { onValueChange("") },
                    modifier = Modifier.heightIn(min = 44.dp),
                ) {
                    Icon(
                        Icons.Rounded.Close,
                        contentDescription = "Temizle",
                        tint = TextSoft,
                        modifier = Modifier.size(18.dp),
                    )
                }
            }
        } else {
            null
        },
        singleLine = true,
        shape = RoundedCornerShape(Dimens.radiusMd),
        colors = OutlinedTextFieldDefaults.colors(
            focusedBorderColor = Primary,
            unfocusedBorderColor = Border,
            focusedContainerColor = Surface,
            unfocusedContainerColor = Surface,
            cursorColor = Primary,
            focusedTextColor = TextStrong,
            unfocusedTextColor = TextStrong,
        ),
    )
}

/** Basit bilgi/durum kartı satırı (uyarı, ipucu vb.). */
@Composable
fun NoticeCard(
    text: String,
    icon: ImageVector = Icons.Rounded.Warning,
    containerColor: Color = PrimarySoft,
    contentColor: Color = Primary,
    modifier: Modifier = Modifier,
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .background(containerColor, RoundedCornerShape(Dimens.radiusMd))
            .padding(12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(icon, contentDescription = null, tint = contentColor, modifier = Modifier.size(20.dp))
        Spacer(Modifier.width(10.dp))
        Text(
            text = text,
            style = MaterialTheme.typography.bodySmall,
            color = contentColor,
        )
    }
}

/** Yatay ayraç. */
@Composable
fun ThinDivider(modifier: Modifier = Modifier) {
    Box(
        modifier = modifier
            .fillMaxWidth()
            .height(1.dp)
            .background(Border),
    )
}

/** İçerik dolgusu — ekran gövdesi için standart padding. */
fun screenPadding(): PaddingValues = PaddingValues(
    start = Dimens.screenPadding,
    end = Dimens.screenPadding,
    top = 12.dp,
    bottom = 24.dp,
)
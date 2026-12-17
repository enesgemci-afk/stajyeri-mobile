package com.stajyeri.android.ui.staj

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ContentCopy
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material.icons.rounded.Event
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material.icons.rounded.Send
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.stajyeri.android.core.JournalAnalysis
import com.stajyeri.android.core.JournalAnalysisEngine
import com.stajyeri.android.core.JournalStatusTone
import com.stajyeri.android.core.formatTrInt
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.ProgressRing
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong
import java.time.LocalDate

/**
 * Staj Defteri Kontrol Merkezi — iki platformda **birebir** aynı kart.
 *
 * İçerik (iOS `JournalControlCard.swift` ile aynı sırada):
 *  1. İlerleme halkası + 3 sayı (Gün · Saat · Seri)
 *  2. Durum bandı (bilgi / dikkat / başarı)
 *  3. Eksik gün satırları — tarihe dokununca o güne yaz, "İzin" ile çıkar
 *  4. Hedef saat alanı (cihazda saklanır, local-first)
 *  5. İki eylem: "Haftayı Kopyala" · "Defteri Paylaş"
 *
 * Sözleşme: `shared/JOURNAL_RULES.md`.
 */
@Composable
fun JournalControlCard(
    analysis: JournalAnalysis,
    targetInput: String,
    onTargetInputChange: (String) -> Unit,
    onWriteDay: (LocalDate) -> Unit,
    onWriteToday: () -> Unit,
    onToggleExcused: (LocalDate) -> Unit,
    onCopyWeek: () -> Unit,
    onShareAll: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val status = JournalAnalysisEngine.status(analysis)

    StajyeriCard(modifier = modifier) {
        // ---------- Başlık ----------
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    Icons.Rounded.MenuBook,
                    contentDescription = null,
                    tint = Primary,
                    modifier = Modifier.size(18.dp),
                )
                Spacer(Modifier.width(8.dp))
                Text(
                    text = "Defter Kontrolü",
                    style = MaterialTheme.typography.titleMedium,
                    color = TextStrong,
                )
            }
            Text(
                text = analysis.progressCaption,
                style = MaterialTheme.typography.labelSmall,
                color = TextSoft,
            )
        }

        Spacer(Modifier.height(12.dp))

        // ---------- Halka + sayılar ----------
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                ProgressRing(
                    progress = analysis.progress,
                    size = 64,
                    strokeWidth = 7f,
                    color = if (analysis.targetHours != null) Primary else Success,
                    labelOverride = analysis.progressLabel,
                )
                Spacer(Modifier.height(6.dp))
                Text(
                    text = "İlerleme",
                    style = MaterialTheme.typography.labelSmall,
                    color = TextFaint,
                )
            }

            Spacer(Modifier.width(16.dp))

            Row(
                modifier = Modifier.weight(1f),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                JournalStat(value = formatTrInt(analysis.totalDays), label = "Gün", modifier = Modifier.weight(1f))
                JournalStat(value = formatTrInt(analysis.totalHours), label = "Saat", modifier = Modifier.weight(1f))
                JournalStat(value = formatTrInt(analysis.streakDays), label = "Seri", modifier = Modifier.weight(1f))
            }
        }

        Spacer(Modifier.height(12.dp))

        // ---------- Durum bandı ----------
        val (containerColor, contentColor) = when (status.tone) {
            JournalStatusTone.INFO -> PrimarySoft to Primary
            JournalStatusTone.ATTENTION -> AccentSoft to Accent
            JournalStatusTone.SUCCESS -> SuccessSoft to Success
        }
        NoticeCard(
            text = status.text,
            icon = when (status.tone) {
                JournalStatusTone.INFO -> Icons.Rounded.MenuBook
                JournalStatusTone.ATTENTION -> Icons.Rounded.Event
                JournalStatusTone.SUCCESS -> Icons.Rounded.Schedule
            },
            containerColor = containerColor,
            contentColor = contentColor,
        )

        // ---------- Eksik günler ----------
        if (analysis.missingDays.isNotEmpty()) {
            Spacer(Modifier.height(12.dp))
            Text(
                text = "Eksik günler",
                style = MaterialTheme.typography.titleSmall,
                color = TextStrong,
            )
            Spacer(Modifier.height(4.dp))
            Text(
                text = "Tarihe dokununca o günü yaz. \"İzin\" ile listeden çıkar.",
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
            Spacer(Modifier.height(8.dp))

            analysis.missingDays.takeLast(MAX_MISSING_ROWS).reversed().forEach { day ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(vertical = 4.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = JournalAnalysisEngine.dayText(day),
                        style = MaterialTheme.typography.bodyMedium,
                        color = TextStrong,
                        modifier = Modifier
                            .weight(1f)
                            .clickable { onWriteDay(day) }
                            .padding(vertical = 10.dp),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                    SecondaryButton(
                        text = "İzin",
                        onClick = { onToggleExcused(day) },
                        modifier = Modifier.width(84.dp),
                    )
                }
            }

            if (analysis.missingDays.size > MAX_MISSING_ROWS) {
                Spacer(Modifier.height(4.dp))
                Text(
                    text = "+${analysis.missingDays.size - MAX_MISSING_ROWS} gün daha",
                    style = MaterialTheme.typography.labelSmall,
                    color = TextFaint,
                )
            }
        }

        // ---------- Hedef saat ----------
        Spacer(Modifier.height(12.dp))
        StajyeriTextField(
            value = targetInput,
            onValueChange = { raw ->
                val digits = raw.filter { it.isDigit() }.take(4)
                onTargetInputChange(digits)
            },
            label = "Hedef saat",
            placeholder = "Örn. 240",
            leadingIcon = Icons.Rounded.Schedule,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = "Hedefi okulundan öğren; uygulama kanuni süreyi senin adına belirlemez.",
            style = MaterialTheme.typography.labelSmall,
            color = TextFaint,
        )

        // ---------- Eylemler ----------
        Spacer(Modifier.height(12.dp))

        if (analysis.todayPending) {
            PrimaryButton(
                text = "Bu günü yaz",
                onClick = onWriteToday,
                leadingIcon = Icons.Rounded.Edit,
                modifier = Modifier.fillMaxWidth(),
            )
            Spacer(Modifier.height(8.dp))
        }

        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            SecondaryButton(
                text = "Haftayı Kopyala",
                onClick = onCopyWeek,
                leadingIcon = Icons.Rounded.ContentCopy,
                modifier = Modifier.weight(1f),
            )
            SecondaryButton(
                text = "Defteri Paylaş",
                onClick = onShareAll,
                leadingIcon = Icons.Rounded.Send,
                modifier = Modifier.weight(1f),
            )
        }
    }
}

/** Kontrol kartındaki tek sayı kutusu. */
@Composable
private fun JournalStat(
    value: String,
    label: String,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .background(Border.copy(alpha = 0.35f), RoundedCornerShape(Dimens.radiusMd))
            .padding(vertical = Dimens.space12),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            text = value,
            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
            color = TextStrong,
            maxLines = 1,
        )
        Text(
            text = label,
            style = MaterialTheme.typography.labelSmall,
            color = TextMuted,
            maxLines = 1,
        )
    }
}

/** Eksik gün listesinde aynı anda gösterilen azami satır sayısı. */
private const val MAX_MISSING_ROWS = 5

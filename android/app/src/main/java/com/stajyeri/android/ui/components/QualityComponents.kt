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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.People
import androidx.compose.material.icons.rounded.School
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.Verified
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material.icons.rounded.WorkspacePremium
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.stajyeri.android.data.repository.QualityBreakdown
import com.stajyeri.android.data.repository.TrustBadge
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentLight
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Info
import com.stajyeri.android.ui.theme.InfoSoft
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

/**
 * Staj Kalite Puanı (trainer_ratings) ortak görsel bileşenleri.
 *
 * Renk rolleri (DESIGN_TOKENS.md): turuncu = dikkat/premium, mavi = bilgi,
 * gri = pasif. Rozetler her zaman etiketle birlikte gösterilir — renk tek
 * başına anlam taşımaz.
 */
/**
 * Rozet renk rolleri — iOS `TrustPalette` ile birebir.
 *
 * `get()` kullanılır: değerler tema değişiminde güncellenmeli (object
 * başlatıcısında sabitlenirse koyu modda eski palet kalır).
 */
object TrustPalette {
    val Gold: Color get() = Accent
    val Silver: Color get() = Info
    val Bronze: Color get() = AccentLight
    val None: Color get() = TextSoft
}

fun TrustBadge.accentColor(): Color = when (this) {
    TrustBadge.GOLD -> TrustPalette.Gold
    TrustBadge.SILVER -> TrustPalette.Silver
    TrustBadge.BRONZE -> TrustPalette.Bronze
    TrustBadge.NONE -> TrustPalette.None
}

fun TrustBadge.containerColor(): Color = when (this) {
    TrustBadge.GOLD -> AccentSoft
    TrustBadge.SILVER -> InfoSoft
    TrustBadge.BRONZE -> AccentSoft
    TrustBadge.NONE -> Bg
}

fun TrustBadge.icon(): ImageVector = when (this) {
    TrustBadge.GOLD -> Icons.Rounded.WorkspacePremium
    TrustBadge.SILVER -> Icons.Rounded.Verified
    TrustBadge.BRONZE -> Icons.Rounded.Star
    TrustBadge.NONE -> Icons.Rounded.Star
}

/** Rozet seviyesi etiketi — "Altın İşletme", "Gümüş İşletme", ... */
@Composable
fun TrustBadgeChip(
    badge: TrustBadge,
    modifier: Modifier = Modifier,
    compact: Boolean = false,
) {
    val color = badge.accentColor()
    Row(
        modifier = modifier
            .border(1.dp, color, RoundedCornerShape(Dimens.radiusXl))
            .background(badge.containerColor(), RoundedCornerShape(Dimens.radiusXl))
            .padding(horizontal = if (compact) 8.dp else 10.dp, vertical = 5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            imageVector = badge.icon(),
            contentDescription = null,
            tint = color,
            modifier = Modifier.size(if (compact) 13.dp else 15.dp),
        )
        Spacer(Modifier.width(5.dp))
        Text(
            text = badge.label,
            style = MaterialTheme.typography.labelSmall.copy(
                fontWeight = FontWeight.Bold,
                letterSpacing = 0.2.sp,
            ),
            color = color,
        )
    }
}

/** Büyük puan + "/ 5" + değerlendirme sayısı. */
@Composable
fun TrustScoreHeader(
    score: Double?,
    ratingCount: Int,
    badge: TrustBadge,
    modifier: Modifier = Modifier,
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                text = score?.let { String.format(java.util.Locale.US, "%.1f", it) } ?: "—",
                style = MaterialTheme.typography.displayMedium,
                color = TextStrong,
            )
            Spacer(Modifier.width(4.dp))
            Text(
                text = "/ 5",
                style = MaterialTheme.typography.titleMedium,
                color = TextSoft,
            )
            Spacer(Modifier.width(10.dp))
            TrustBadgeChip(badge = badge, compact = true)
        }
        Spacer(Modifier.height(4.dp))
        Text(
            text = if (ratingCount > 0) {
                "$ratingCount öğrenci bu işletmeyi değerlendirdi"
            } else {
                "Henüz öğrenci değerlendirmesi yok — ilk puanı sen ver"
            },
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )
    }
}

/** Tek kalite boyutu: ikon + etiket + ortalama + çubuk. */
@Composable
fun QualityDimensionRow(
    icon: ImageVector,
    label: String,
    value: Double?,
    modifier: Modifier = Modifier,
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(16.dp),
            )
            Spacer(Modifier.width(6.dp))
            Text(
                text = label,
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                color = TextStrong,
                modifier = Modifier.weight(1f),
            )
            Text(
                text = value?.let { String.format(java.util.Locale.US, "%.1f", it) } ?: "—",
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
        }
        Spacer(Modifier.height(5.dp))
        LinearProgressIndicator(
            progress = { ((value ?: 0.0) / 5.0).coerceIn(0.0, 1.0).toFloat() },
            modifier = Modifier
                .fillMaxWidth()
                .height(6.dp),
            color = Primary,
            trackColor = Border,
        )
    }
}

/**
 * Dört boyutun dökümü + tavsiye oranı.
 * Yorum ve isimler bilinçli olarak yoktur — gizlilik (bkz. API_CONTRACT.md §8).
 */
@Composable
fun QualityBreakdownBlock(
    breakdown: QualityBreakdown,
    modifier: Modifier = Modifier,
) {
    if (!breakdown.hasData) return
    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        QualityDimensionRow(
            icon = Icons.Rounded.Verified,
            label = "Güvenlik",
            value = breakdown.safety,
        )
        QualityDimensionRow(
            icon = Icons.Rounded.School,
            label = "Eğitim kalitesi",
            value = breakdown.educationQuality,
        )
        QualityDimensionRow(
            icon = Icons.Rounded.People,
            label = "Saygı",
            value = breakdown.respect,
        )
        QualityDimensionRow(
            icon = Icons.Rounded.Wallet,
            label = "Ücret düzeni",
            value = breakdown.wageOrder,
        )
        breakdown.recommendRatio?.let { ratio ->
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    imageVector = Icons.Rounded.Star,
                    contentDescription = null,
                    tint = TrustPalette.Gold,
                    modifier = Modifier.size(16.dp),
                )
                Spacer(Modifier.width(6.dp))
                Text(
                    text = "%${(ratio * 100).toInt()} öğrenci bu işletmeyi tavsiye ediyor",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextMuted,
                )
            }
        }
    }
}

/**
 * 1-5 yıldızla puanlama girişi.
 * `Icons.Rounded.Star` seçili/seçili olmayan arasında renk ve boyutla ayrılır.
 */
@Composable
fun StarRatingPicker(
    icon: ImageVector,
    label: String,
    value: Int,
    onValueChange: (Int) -> Unit,
    modifier: Modifier = Modifier,
    helper: String? = null,
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(18.dp),
            )
            Spacer(Modifier.width(8.dp))
            Text(
                text = label,
                style = MaterialTheme.typography.titleSmall,
                color = TextStrong,
                modifier = Modifier.weight(1f),
            )
            Text(
                text = if (value > 0) "$value / 5" else "—",
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                color = if (value > 0) TrustPalette.Gold else TextFaint,
            )
        }
        Spacer(Modifier.height(8.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            (1..5).forEach { star ->
                val selected = star <= value
                Box(
                    modifier = Modifier
                        .size(44.dp)
                        .clickable { onValueChange(star) },
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        imageVector = Icons.Rounded.Star,
                        contentDescription = "$label $star puan",
                        tint = if (selected) TrustPalette.Gold else TextFaint,
                        modifier = Modifier.size(30.dp),
                    )
                }
            }
        }
        helper?.let {
            Spacer(Modifier.height(2.dp))
            Text(
                text = it,
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
    }
}

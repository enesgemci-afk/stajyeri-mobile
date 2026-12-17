package com.stajyeri.android.ui.components

import androidx.compose.foundation.BorderStroke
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
import androidx.compose.material.icons.rounded.Group
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import coil.compose.AsyncImage
import com.stajyeri.android.core.formatRelativeDate
import com.stajyeri.android.core.formatTrInt
import com.stajyeri.android.core.isRecentPost
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.OnBrand
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong
import com.stajyeri.android.ui.theme.Surface as SurfaceColor

/** Logo rengi (#RRGGBB) güvenli biçimde çözümlenir. */
fun parseLogoColor(hex: String?): Color {
    val value = hex?.trim().orEmpty()
    return try {
        val cleaned = value.removePrefix("#")
        if (cleaned.length == 6) {
            Color(0xFF000000L or cleaned.toLong(16))
        } else {
            Primary
        }
    } catch (e: Exception) {
        Primary
    }
}

/** İşletme logosu / renkli avatar. */
@Composable
fun CompanyLogo(
    logoUrl: String?,
    logoColor: String?,
    companyName: String?,
    size: Int = 44,
) {
    val shape = RoundedCornerShape(12.dp)
    if (!logoUrl.isNullOrBlank()) {
        AsyncImage(
            model = logoUrl,
            contentDescription = "${companyName ?: "İşletme"} logosu",
            modifier = Modifier
                .size(size.dp)
                .border(1.dp, Border, shape)
                .background(SurfaceColor, shape),
            contentScale = androidx.compose.ui.layout.ContentScale.Crop,
        )
    } else {
        Box(
            modifier = Modifier
                .size(size.dp)
                .background(parseLogoColor(logoColor), shape),
            contentAlignment = Alignment.Center,
        ) {
            Text(
                text = companyName?.trim()?.firstOrNull()?.uppercase() ?: "?",
                color = Color.White,
                style = MaterialTheme.typography.titleMedium,
            )
        }
    }
}

/**
 * İlan kartı v2 — öğrenci çekiciliği için yeniden kurgulandı.
 *
 * Anatomisi (iOS `JobCardView` ile **birebir**):
 *  1. logo 48 · başlık (2 satır) · "şirket · şehir/ilçe"  → sağda ücret/kontenjan pill'i
 *  2. etiketler (en fazla 3): Onaylı işletme · alan · servis/yemek
 *  3. **gerçek** başvuru sayısı  +  "Yeni · 2 saat önce" tazelik satırı
 *  4. tek teal eylem: "Hızlı Başvur"
 *
 * Sosyal kanıt **gerçek** veridir: `applications` sayımı (API_CONTRACT §4.1.1).
 * Sabit metin havuzu ("Son 2 saatte 8 başvuru") kullanılmaz.
 */
@Composable
fun JobCard(
    job: JobPostDto,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    onQuickApply: (() -> Unit)? = null,
    applicantCount: Int? = null,
) {
    Surface(
        modifier = modifier
            .fillMaxWidth()
            .clickable { onClick() },
        shape = RoundedCornerShape(Dimens.radiusLg),
        color = SurfaceColor,
        shadowElevation = Dimens.elevationCard,
        border = BorderStroke(1.dp, Border),
    ) {
        Column(modifier = Modifier.padding(Dimens.cardPadding)) {
            Row(verticalAlignment = Alignment.Top) {
                CompanyLogo(
                    logoUrl = job.company?.resolvedLogoUrl,
                    logoColor = job.company?.logoColor,
                    companyName = job.company?.companyName,
                    size = 48,
                )
                Spacer(Modifier.width(Dimens.space12))
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = job.title.ifBlank { "İlan" },
                        style = MaterialTheme.typography.titleSmall.copy(
                            fontWeight = FontWeight.SemiBold,
                        ),
                        color = TextStrong,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                    Spacer(Modifier.height(2.dp))
                    Text(
                        text = listOfNotNull(
                            job.company?.companyName?.takeIf { it.isNotBlank() } ?: "İşletme",
                            listOfNotNull(job.city, job.district)
                                .filter { it.isNotBlank() }
                                .joinToString(" / ")
                                .ifBlank { null },
                        ).joinToString(" · "),
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
                wageOrQuotaPill(job)?.let { pill ->
                    Spacer(Modifier.width(Dimens.space8))
                    pill()
                }
            }

            Spacer(Modifier.height(Dimens.space8))

            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                if (job.company?.hasMasterTrainer == true) {
                    TrustPill(text = "Onaylı işletme")
                }
                SoftBadge(
                    text = job.fieldName?.takeIf { it.isNotBlank() } ?: "Alan belirtilmemiş",
                )
                amenityText(job)?.let { amenity ->
                    SoftBadge(
                        text = amenity,
                        containerColor = Border.copy(alpha = 0.55f),
                        contentColor = TextSoft,
                        borderColor = Border,
                    )
                }
            }

            Spacer(Modifier.height(Dimens.space12))

            Row(verticalAlignment = Alignment.CenterVertically) {
                applicantCount?.takeIf { it > 0 }?.let { count ->
                    ApplicantCountLabel(count = count)
                }
                Spacer(Modifier.weight(1f))
                FreshnessLabel(createdAt = job.createdAt)
            }

            if (onQuickApply != null) {
                Spacer(Modifier.height(Dimens.space12))
                QuickApplyAction(onClick = onQuickApply)
            }
        }
    }
}

/**
 * Servis / yemek bilgisi tek etikette toplanır (kart başına en fazla 3 etiket).
 * iOS `JobCardView.amenityText` ile birebir.
 */
private fun amenityText(job: JobPostDto): String? =
    when (job.hasShuttle == true, job.hasLunch == true) {
        (true, true) -> "Servis + Yemek"
        (true, false) -> "Servis"
        (false, true) -> "Yemek"
        else -> null
    }

/**
 * Ücret rozeti (yeşil = kazanç). Ücret yoksa **kontenjan** gösterilir
 * (turuncu = dikkat): "3 kişi" — öğrenci için "kaç kişi alınacak" bilgisidir.
 */
@Composable
private fun wageOrQuotaPill(job: JobPostDto): (@Composable () -> Unit)? {
    val wage = job.wageInfo?.trim()?.takeIf { it.isNotBlank() }
    val quota = job.quota?.takeIf { it > 0 }
    return when {
        wage != null -> {
            {
                Pill(
                    icon = Icons.Rounded.Wallet,
                    text = wage,
                    contentColor = Success,
                    containerColor = Success.copy(alpha = 0.14f),
                    borderColor = Success.copy(alpha = 0.28f),
                )
            }
        }

        quota != null -> {
            {
                Pill(
                    icon = Icons.Rounded.Group,
                    text = "${formatTrInt(quota)} kişi",
                    contentColor = Accent,
                    containerColor = AccentSoft,
                    borderColor = AccentSoft,
                )
            }
        }

        else -> null
    }
}

/** Küçük ikon + metin rozeti (ücret, kontenjan). */
@Composable
private fun Pill(
    icon: ImageVector,
    text: String,
    contentColor: Color,
    containerColor: Color,
    borderColor: Color,
) {
    Row(
        modifier = Modifier
            .background(containerColor, RoundedCornerShape(Dimens.radiusXl))
            .border(1.dp, borderColor, RoundedCornerShape(Dimens.radiusXl))
            .padding(horizontal = 10.dp, vertical = 5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            icon,
            contentDescription = null,
            tint = contentColor,
            modifier = Modifier.size(14.dp),
        )
        Spacer(Modifier.width(5.dp))
        Text(
            text = text,
            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
            color = contentColor,
            maxLines = 1,
        )
    }
}

/** Güven rozeti — "Onaylı işletme" (usta öğretici mevcut). */
@Composable
private fun TrustPill(text: String, modifier: Modifier = Modifier) {
    Box(
        modifier = modifier
            .background(Success.copy(alpha = 0.16f), RoundedCornerShape(Dimens.radiusXl))
            .padding(horizontal = 10.dp, vertical = 5.dp),
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
            color = Success,
        )
    }
}

/**
 * Gerçek başvuru sayısı — "12 kişi başvurdu".
 * Sayı 0 ise **gösterilmez** (boş pazaryeride yanıltıcı "0 başvuru" yazılmaz).
 */
@Composable
private fun ApplicantCountLabel(count: Int) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Icon(
            Icons.Rounded.Group,
            contentDescription = null,
            tint = Primary,
            modifier = Modifier.size(14.dp),
        )
        Spacer(Modifier.width(4.dp))
        Text(
            text = "${formatTrInt(count)} kişi başvurdu",
            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
            color = Primary,
            maxLines = 1,
        )
    }
}

/** "Yeni · 2 saat önce" — 48 saatten yeni ilanlarda turuncu "Yeni" işareti. */
@Composable
private fun FreshnessLabel(createdAt: String?) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        if (isRecentPost(createdAt)) {
            Box(
                modifier = Modifier
                    .size(6.dp)
                    .background(Accent, RoundedCornerShape(Dimens.radiusFull)),
            )
            Spacer(Modifier.width(5.dp))
            Text(
                text = "Yeni",
                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                color = Accent,
            )
            Spacer(Modifier.width(5.dp))
        }
        Text(
            text = formatRelativeDate(createdAt),
            style = MaterialTheme.typography.labelSmall,
            color = TextFaint,
            maxLines = 1,
        )
    }
}

/** Tek teal eylem — "Hızlı Başvur". Kart tıklaması detayı açar. */
@Composable
private fun QuickApplyAction(onClick: () -> Unit) {
    Box(
        modifier = Modifier
            .clip(RoundedCornerShape(Dimens.radiusXl))
            .background(Primary)
            .clickable { onClick() }
            .padding(horizontal = 16.dp, vertical = 10.dp),
    ) {
        Text(
            text = "Hızlı Başvur",
            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
            color = OnBrand,
        )
    }
}

package com.stajyeri.android.ui.components

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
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
import androidx.compose.material.icons.rounded.DirectionsBus
import androidx.compose.material.icons.rounded.LocationOn
import androidx.compose.material.icons.rounded.Restaurant
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.formatRelativeDate
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong
import com.stajyeri.android.ui.theme.Surface as SurfaceColor

/**
 * Kompakt ilan kartı — **yalnızca** "Benzer İlanlar" yatay karuselinde kullanılır
 * (İlan Detayı ekranı). iOS `JobCardView` ile eşleşir.
 *
 * Liste / ana sayfa / favoriler kartı **v2**'dir: `JobCard`.
 */
@Composable
fun JobCompactCard(
    job: JobPostDto,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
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
            Row(verticalAlignment = Alignment.CenterVertically) {
                CompanyLogo(
                    logoUrl = job.company?.resolvedLogoUrl,
                    logoColor = job.company?.logoColor,
                    companyName = job.company?.companyName,
                )
                Spacer(Modifier.width(Dimens.space12))
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = job.title.ifBlank { "İlan" },
                        style = MaterialTheme.typography.titleSmall,
                        color = Navy,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                    Text(
                        text = job.company?.companyName ?: "İşletme",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
            }

            Spacer(Modifier.height(Dimens.space8))

            Row(horizontalArrangement = Arrangement.spacedBy(Dimens.space4)) {
                SoftBadge(text = job.fieldName?.takeIf { it.isNotBlank() } ?: "Alan belirtilmemiş")
                SoftBadge(
                    text = AppConstants.programLabel(job.programType),
                    containerColor = AccentSoft,
                    contentColor = Accent,
                    borderColor = AccentSoft,
                )
            }

            Spacer(Modifier.height(Dimens.space8))

            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    Icons.Rounded.LocationOn,
                    contentDescription = null,
                    tint = TextSoft,
                    modifier = Modifier.size(16.dp),
                )
                Spacer(Modifier.width(Dimens.space4))
                Text(
                    text = listOfNotNull(job.city, job.district)
                        .filter { it.isNotBlank() }
                        .joinToString(" / ")
                        .ifBlank { "-" },
                    style = MaterialTheme.typography.bodySmall,
                    color = TextStrong,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
                Spacer(Modifier.width(Dimens.space12))
                Icon(
                    Icons.Rounded.Schedule,
                    contentDescription = null,
                    tint = TextSoft,
                    modifier = Modifier.size(16.dp),
                )
                Spacer(Modifier.width(Dimens.space4))
                Text(
                    text = formatRelativeDate(job.createdAt),
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
            }

            Spacer(Modifier.height(Dimens.space8))

            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Dimens.space12),
            ) {
                if (job.hasShuttle == true) {
                    CompactIconLabel(icon = Icons.Rounded.DirectionsBus, label = "Servis")
                }
                if (job.hasLunch == true) {
                    CompactIconLabel(icon = Icons.Rounded.Restaurant, label = "Yemek")
                }
                if (!job.wageInfo.isNullOrBlank()) {
                    CompactIconLabel(icon = Icons.Rounded.Wallet, label = job.wageInfo)
                }
            }
        }
    }
}

@Composable
private fun CompactIconLabel(
    icon: ImageVector,
    label: String,
) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Icon(icon, contentDescription = null, tint = Primary, modifier = Modifier.size(16.dp))
        Spacer(Modifier.width(Dimens.space4))
        Text(
            text = label,
            style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
            color = TextStrong,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
        )
    }
}

package com.stajyeri.android.ui.tools

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Work
import androidx.compose.material.icons.rounded.WorkspacePremium
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Info
import com.stajyeri.android.ui.theme.InfoSoft
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun ToolsHubScreen(
    onBack: () -> Unit,
    onOpenPatika: () -> Unit,
    onOpenInterview: () -> Unit,
    onOpenOnYazi: () -> Unit,
    onOpenBlog: () -> Unit,
    onOpenEmployerWeb: () -> Unit,
) {
    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Kariyer Araçları", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = Dimens.screenPadding, vertical = 12.dp),
        ) {
            Text(
                text = "Kariyerine yön veren 4 aracı tek yerde.",
                style = MaterialTheme.typography.bodyMedium,
                color = TextSoft,
                textAlign = TextAlign.Center,
                modifier = Modifier.fillMaxWidth(),
            )
            Spacer(Modifier.height(16.dp))

            StajyeriCard {
                ToolMenuRow(
                    icon = Icons.Rounded.WorkspacePremium,
                    title = "Staj Patikası",
                    subtitle = "Çıraktan ustaya yol haritası, ücret hakları ve belgeler",
                    onClick = onOpenPatika,
                )
                ToolMenuRow(
                    icon = Icons.Rounded.Assignment,
                    title = "Mülakat Soruları",
                    subtitle = "Genel ve meslek alanına özel mülakat soruları",
                    onClick = onOpenInterview,
                )
                ToolMenuRow(
                    icon = Icons.Rounded.Description,
                    title = "Ön Yazı Örnekleri",
                    subtitle = "Hazır başvuru ön yazı şablonları",
                    onClick = onOpenOnYazi,
                )
                ToolMenuRow(
                    icon = Icons.Rounded.MenuBook,
                    title = "Kariyer Blogu",
                    subtitle = "Ücret, belge, sınav ve başvuru rehberleri",
                    onClick = onOpenBlog,
                )
            }

            Spacer(Modifier.height(16.dp))

            // İşverenlere tek, küçük çıkış — uygulama öğrenci odaklıdır.
            // İlan verme ve başvuru yönetimi web'de (www.stajyeri.net).
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable(onClick = onOpenEmployerWeb)
                    .background(AccentSoft, RoundedCornerShape(Dimens.radiusMd))
                    .padding(Dimens.space12),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Icon(
                    imageVector = Icons.Rounded.Work,
                    contentDescription = null,
                    tint = Accent,
                    modifier = Modifier.size(20.dp),
                )
                Spacer(Modifier.width(Dimens.space8))
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "İşveren misin?",
                        style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Bold),
                        color = Accent,
                    )
                    Text(
                        text = "İlan vermek ve başvuruları yönetmek için web'i kullan.",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextMuted,
                    )
                }
                Icon(
                    imageVector = Icons.Rounded.ChevronRight,
                    contentDescription = null,
                    tint = Accent,
                    modifier = Modifier.size(18.dp),
                )
            }

            Spacer(Modifier.height(16.dp))
            NoticeCard(
                text = "Araçlar ücretsizdir ve 3308 sayılı Meslekî Eğitim Kanunu bilgilerine göre hazırlanmıştır.",
                icon = Icons.Rounded.WorkspacePremium,
                containerColor = InfoSoft,
                contentColor = Info,
            )
            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun ToolMenuRow(
    icon: ImageVector,
    title: String,
    subtitle: String,
    onClick: () -> Unit,
    accentIcon: Boolean = false,
) {
    val iconBg = if (accentIcon) AccentSoft else PrimarySoft
    val iconTint = if (accentIcon) Accent else Primary
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() }
            .padding(vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = Modifier
                .size(40.dp)
                .background(iconBg, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = iconTint,
                modifier = Modifier.size(20.dp),
            )
        }
        Spacer(Modifier.width(12.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
            Spacer(Modifier.height(2.dp))
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
        Icon(
            Icons.Rounded.ChevronRight,
            contentDescription = null,
            tint = TextSoft,
            modifier = Modifier.size(22.dp),
        )
    }
}

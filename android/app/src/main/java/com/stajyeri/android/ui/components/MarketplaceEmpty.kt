package com.stajyeri.android.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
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
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Work
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalUriHandler
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

/**
 * Pazaryeri boşken gösterilen on-boarding boş durumu.
 *
 * AMAÇ: Canlı veritabanı boşken (0 ilan) ekranın "ölü" görünmesini engeller.
 * Kullanıcıya ne yapabileceğini anlatır ve ilan gelene kadar değer üreten
 * 3 öğrenci aksiyonuna (Alan Seçim Testi · CV · Kariyer Araçları) yönlendirir.
 *
 * TASARIM SÖZLEŞMESİ:
 * - Tek birincil buton (teal) + 3 menü satırı (menü satırları aksiyon kuralı dışındadır).
 * - Renk rolleri: teal = eylem, turuncu = dikkat (işveren çağrısı), gri = pasif.
 * - 8pt ızgara: 6/12/20/24 gibi değerler yerine 8'in katları kullanılır.
 * - Karanlık mod: sabit renk yerine tema token'ları (Primary/Accent/Text*) kullanılır.
 */
@Composable
fun MarketplaceEmptyState(
    modifier: Modifier = Modifier,
    onOpenFieldTest: (() -> Unit)? = null,
    onOpenCv: (() -> Unit)? = null,
    onOpenToolsHub: (() -> Unit)? = null,
    onOpenPatika: (() -> Unit)? = null,
    onOpenInterview: (() -> Unit)? = null,
) {
    val uriHandler = LocalUriHandler.current
    Column(
        modifier = modifier
            .fillMaxWidth()
            .padding(horizontal = Dimens.screenPadding, vertical = Dimens.space24),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        // ---------- Başlık ----------
        Box(
            modifier = Modifier
                .size(72.dp)
                .background(PrimarySoft, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                Icons.Rounded.Work,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(30.dp),
            )
        }
        Spacer(Modifier.height(Dimens.space16))
        Text(
            text = "Şu an açık staj ilanı yok",
            style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.SemiBold),
            color = Navy,
            textAlign = TextAlign.Center,
        )
        Spacer(Modifier.height(Dimens.space8))
        Text(
            text = "Pazaryeri yeni açılıyor — işletmeler ilanlarını ekledikçe burada görünecek. " +
                "Bu arada kendini hazırla: ilan geldiğinde başvurman tek dokunuş.",
            style = MaterialTheme.typography.bodyMedium,
            color = TextSoft,
            textAlign = TextAlign.Center,
        )

        // ---------- Tekincil eylem ----------
        if (onOpenFieldTest != null) {
            Spacer(Modifier.height(Dimens.space24))
            PrimaryButton(
                text = "Alan Seçim Testini Çöz",
                onClick = onOpenFieldTest,
                leadingIcon = Icons.Rounded.Assignment,
            )
        }

        // ---------- Rehber satırları ----------
        Spacer(Modifier.height(Dimens.space24))
        StajyeriCard {
            GuidanceRow(
                icon = Icons.Rounded.Description,
                title = "CV'ni Hazırla",
                subtitle = "Başvuruya hazır özgeçmişini oluştur.",
                onClick = onOpenCv,
            )
            ThinDivider()
            GuidanceRow(
                icon = Icons.Rounded.Work,
                title = "Staj Patikası",
                subtitle = "Çıraktan ustaya yol haritanı çıkar.",
                // Doğrudan Patika ekranı; yoksa Kariyer Araçları hub'ı.
                onClick = onOpenPatika ?: onOpenToolsHub,
            )
            ThinDivider()
            GuidanceRow(
                icon = Icons.Rounded.MenuBook,
                title = "Mülakat Soruları",
                subtitle = "İlk staj mülakatında sorulacak sorular ve cevapları.",
                // Doğrudan Mülakat ekranı; yoksa Kariyer Araçları hub'ı.
                onClick = onOpenInterview ?: onOpenToolsHub,
            )
        }

        // ---------- İşveren çağrısı (dikkat rengi = turuncu) ----------
        Spacer(Modifier.height(16.dp))
        EmployerPrompt(
            onClick = {
                runCatching { uriHandler.openUri("https://www.stajyeri.net") }
            },
        )
    }
}

/** Rehber satırı — ikon + başlık + açıklama + ok. */
@Composable
private fun GuidanceRow(
    icon: ImageVector,
    title: String,
    subtitle: String,
    onClick: (() -> Unit)?,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .then(if (onClick != null) Modifier.clickable { onClick() } else Modifier)
            .padding(vertical = Dimens.space12)
            .heightIn(min = 50.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = Modifier
                .size(32.dp)
                .background(PrimarySoft, RoundedCornerShape(Dimens.radiusSm)),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                icon,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(18.dp),
            )
        }
        Spacer(Modifier.width(Dimens.space12))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                color = TextStrong,
            )
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
        if (onClick != null) {
            Icon(
                Icons.Rounded.ChevronRight,
                contentDescription = null,
                tint = TextFaint,
                modifier = Modifier.size(18.dp),
            )
        }
    }
}

/** İşverenlere yönelik çağrı — turuncu (dikkat) rolü. */
@Composable
private fun EmployerPrompt(onClick: (() -> Unit)?) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .then(if (onClick != null) Modifier.clickable { onClick() } else Modifier)
            .background(AccentSoft, RoundedCornerShape(Dimens.radiusMd))
            .padding(Dimens.space12),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            Icons.Rounded.Work,
            contentDescription = null,
            tint = Accent,
            modifier = Modifier.size(20.dp),
        )
        Spacer(Modifier.width(Dimens.space8))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = "İşveren misin?",
                style = MaterialTheme.typography.bodyMedium,
                color = Accent,
            )
            Text(
                text = "İlanını stajyeri.net üzerinden ekleyebilirsin.",
                style = MaterialTheme.typography.bodySmall,
                color = TextMuted,
            )
        }
        if (onClick != null) {
            Icon(
                Icons.Rounded.ChevronRight,
                contentDescription = null,
                tint = Accent,
                modifier = Modifier.size(18.dp),
            )
        }
    }
}

package com.stajyeri.android.ui.tools

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.Bolt
import androidx.compose.material.icons.rounded.CalendarMonth
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.People
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.stajyeri.android.core.formatTrInt
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Cyan
import com.stajyeri.android.ui.theme.NavyDeep
import com.stajyeri.android.ui.theme.OnDark
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

/**
 * Akıllı Stajyer Teşvik ve Maliyet Simülatörü (3308 / İMEP).
 *
 * Web'deki `/tesvik-simulasyon` sayfasının mobil karşılığıdır — metinler,
 * sabitler ve hesaplama **birebir** aynıdır (web paritesi kuralı).
 *
 * Rol notu: Bu ekran **işveren aracıdır**; öğrenci tarafında da hakları
 * görmek için açılabilir. Danışmanlık talebi `simulator_leads` tablosuna
 * yazılır; RLS yetkisi vermiyorsa ekran web'deki talep formuna yönlendirir.
 */
@Composable
fun ImepSimulatorScreen(
    onBack: () -> Unit,
    onOpenLink: (String) -> Unit,
) {
    var internTypeName by rememberSaveable { mutableStateOf(InternType.CIRAK.name) }
    var employeeCountText by rememberSaveable { mutableStateOf("10") }
    var inOsb by rememberSaveable { mutableStateOf(true) }
    var extraWagePct by rememberSaveable { mutableStateOf(30f) }

    val internType = InternType.valueOf(internTypeName)
    val employeeCount = employeeCountText.toIntOrNull() ?: 1

    val result = ImepSimulator.simulate(
        ImepSimInput(
            internType = internType,
            employeeCount = employeeCount,
            inOsb = inOsb,
            extraWagePct = extraWagePct.toInt(),
        )
    )

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Teşvik Simülatörü", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = Dimens.screenPadding, vertical = 12.dp),
        ) {
            // ---------- Başlık ----------
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(PrimarySoft, RoundedCornerShape(Dimens.radiusFull))
                    .padding(horizontal = 12.dp, vertical = 6.dp),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = "İŞVEREN ARACI — 3308 / İMEP",
                    style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Black),
                    color = Primary,
                )
            }
            Spacer(Modifier.height(10.dp))
            Text(
                text = "Akıllı Stajyer Teşvik ve Maliyet Simülatörü",
                style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Black),
                color = TextStrong,
            )
            Spacer(Modifier.height(6.dp))
            Text(
                text = "Stajyer alırsanız devletten ne kadar İMEP desteği alacağınızı ve size ne kadara mal olacağını saniyeler içinde görün. $WAGE_YEAR brüt asgari ücret (${formatTrInt(GROSS_MIN_WAGE)} TL) baz alınmıştır.",
                style = MaterialTheme.typography.bodyMedium,
                color = TextSoft,
            )
            Spacer(Modifier.height(18.dp))

            // ---------- Girdiler ----------
            StajyeriCard {
                Text(
                    text = "1. Stajyer türünüzü seçin",
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                )
                Spacer(Modifier.height(10.dp))
                InternType.values().forEach { type ->
                    InternTypeCard(
                        type = type,
                        selected = type == internType,
                        onClick = { internTypeName = type.name },
                    )
                    Spacer(Modifier.height(8.dp))
                }

                Spacer(Modifier.height(10.dp))
                Text(
                    text = "2. Toplam çalışan sayınız",
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                )
                Spacer(Modifier.height(8.dp))
                StajyeriTextField(
                    value = employeeCountText,
                    onValueChange = { raw ->
                        val digits = raw.filter { it.isDigit() }.take(4)
                        employeeCountText = digits
                    },
                    label = "Çalışan sayısı",
                    placeholder = "10",
                )
                Spacer(Modifier.height(6.dp))
                Text(
                    text = "Mevzuat gereği çalışan sayınızın %5–%10’u kadar MESEM öğrencisi alabilirsiniz.",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )

                Spacer(Modifier.height(16.dp))
                Text(
                    text = "3. İşletmeniz OSB içinde mi?",
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                )
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OsbChoice(
                        label = "OSB içindeyim",
                        selected = inOsb,
                        modifier = Modifier.weight(1f),
                        onClick = { inOsb = true },
                    )
                    OsbChoice(
                        label = "Değilim",
                        selected = !inOsb,
                        modifier = Modifier.weight(1f),
                        onClick = { inOsb = false },
                    )
                }

                if (internType == InternType.MTAL || internType == InternType.SUMMER) {
                    Spacer(Modifier.height(16.dp))
                    Text(
                        text = "4. Ödemek istediğiniz ücret (opsiyonel)",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                        color = TextStrong,
                    )
                    Spacer(Modifier.height(6.dp))
                    Text(
                        text = "Asgari ücretin %${extraWagePct.toInt()}’i — ${formatTrInt((GROSS_MIN_WAGE * extraWagePct.toInt() / 100.0).toInt())} TL/ay",
                        style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                        color = Primary,
                    )
                    Slider(
                        value = extraWagePct,
                        onValueChange = { extraWagePct = it },
                        valueRange = 0f..100f,
                        steps = 19,
                        colors = SliderDefaults.colors(
                            thumbColor = Primary,
                            activeTrackColor = Primary,
                            inactiveTrackColor = PrimarySoft,
                        ),
                    )
                    Text(
                        text = "Bu staj türlerinde ücret zorunlu değildir; 0’da bırakırsanız hiç ücret ödemezsiniz.",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                    )
                }
            }

            Spacer(Modifier.height(16.dp))

            // ---------- Sıfır-maliyet sonuç kartı ----------
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(NavyDeep, RoundedCornerShape(Dimens.radiusXl))
                    .padding(20.dp),
            ) {
                Column {
                    Text(
                        text = "Öğrenci başına aylık net maliyetiniz",
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Black),
                        color = TextSoft,
                    )
                    Spacer(Modifier.height(6.dp))
                    Row(verticalAlignment = Alignment.Bottom) {
                        Text(
                            text = "${formatTrInt(result.employerCost)} TL",
                            style = MaterialTheme.typography.headlineMedium.copy(fontWeight = FontWeight.Black),
                            color = Cyan,
                        )
                        if (result.wagePerIntern > 0) {
                            Spacer(Modifier.width(10.dp))
                            Box(
                                modifier = Modifier
                                    .background(Color.White.copy(alpha = 0.12f), RoundedCornerShape(Dimens.radiusFull))
                                    .padding(horizontal = 10.dp, vertical = 4.dp),
                            ) {
                                Text(
                                    text = "ücretin %${result.employerCostPct}’i",
                                    style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                                    color = OnDark,
                                )
                            }
                        }
                    }
                    Spacer(Modifier.height(12.dp))
                    when {
                        result.wagePerIntern == 0 -> {
                            ResultHint(
                                text = "Bu staj türünde ücret zorunlu değil — hiç ücret ödemeden de stajyer alabilirsiniz.",
                                color = Success,
                            )
                        }

                        result.employerCost == 0 -> {
                            ResultHint(
                                text = "SIFIR MALİYET — öğrenci ücretini İMEP desteği tamamen karşılıyor.",
                                color = Success,
                            )
                        }

                        else -> {
                            ResultHint(
                                text = "İMEP desteği, maliyetinizi ücretin yalnızca %${result.employerCostPct}’ine indiriyor.",
                                color = Accent,
                            )
                        }
                    }
                    Spacer(Modifier.height(10.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                        Text(
                            text = "Öğrenciye ödenecek brüt ücret: ${formatTrInt(result.wagePerIntern)} TL",
                            style = MaterialTheme.typography.bodySmall,
                            color = OnDark,
                        )
                        Text(
                            text = "İMEP’ten karşılanan: ${formatTrInt(result.imepSupport)} TL",
                            style = MaterialTheme.typography.bodySmall,
                            color = Cyan,
                        )
                    }
                }
            }

            Spacer(Modifier.height(16.dp))

            // ---------- Mini istatistikler ----------
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                StatTile(
                    icon = Icons.Rounded.People,
                    label = "Kontenjanınız",
                    value = "${result.quotaMin}–${result.quotaMax}",
                    hint = "öğrenci alabilirsiniz",
                    modifier = Modifier.weight(1f),
                )
                StatTile(
                    icon = Icons.Rounded.Bolt,
                    label = "SGK Priminiz",
                    value = if (result.sgkCovered) "0 TL" else "—",
                    hint = "devletçe karşılanıyor",
                    modifier = Modifier.weight(1f),
                )
            }
            Spacer(Modifier.height(10.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                StatTile(
                    icon = Icons.Rounded.AutoAwesome,
                    label = "Aylık toplam destek",
                    value = "${formatTrInt(result.monthlySupportMax)} TL",
                    hint = "tüm kontenjan dolarsa",
                    modifier = Modifier.weight(1f),
                )
                StatTile(
                    icon = Icons.Rounded.CalendarMonth,
                    label = "Yıllık toplam",
                    value = "${formatTrInt(result.yearlySupportMax)} TL",
                    hint = "12 ay × maks. kontenjan",
                    modifier = Modifier.weight(1f),
                )
            }

            Spacer(Modifier.height(16.dp))

            // ---------- Ayrıntı notları ----------
            StajyeriCard {
                Text(
                    text = "Hesaplamanın ayrıntıları",
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                )
                Spacer(Modifier.height(10.dp))
                result.notes.forEach { note ->
                    Row(modifier = Modifier.padding(bottom = 8.dp)) {
                        Icon(
                            Icons.Rounded.Info,
                            contentDescription = null,
                            tint = Accent,
                            modifier = Modifier.size(16.dp),
                        )
                        Spacer(Modifier.width(8.dp))
                        Text(
                            text = note,
                            style = MaterialTheme.typography.bodySmall,
                            color = TextMuted,
                        )
                    }
                }
            }

            Spacer(Modifier.height(16.dp))

            // ---------- CTA bandı ----------
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(NavyDeep, RoundedCornerShape(Dimens.radiusXl))
                    .padding(20.dp),
            ) {
                Column {
                    Text(
                        text = "Stajyeriniz size ${if (result.employerCost == 0) "SIFIR" else "%${result.employerCostPct}"} maliyetle geliyor.",
                        style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Black),
                        color = OnDark,
                    )
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = "İMEP kontenjanları dönem başlarında hızla dolar — ilanınızı bugün yayınlayın, öğrenciler bu hafta başvursun.",
                        style = MaterialTheme.typography.bodySmall,
                        color = OnDark.copy(alpha = 0.75f),
                    )
                    Spacer(Modifier.height(14.dp))
                    CtaButton(
                        text = "Ücretsiz İlan Ver",
                        onClick = { onOpenLink("/ilan-ver") },
                    )
                }
            }

            Spacer(Modifier.height(16.dp))

            // ---------- Ücretsiz İMEP danışmanlığı formu (web ile birebir) ----------
            ImepLeadForm(
                internType = internType,
                employeeCount = employeeCount,
                inOsb = inOsb,
                result = result,
                onOpenWeb = onOpenLink,
            )

            Spacer(Modifier.height(16.dp))

            Text(
                text = "Bu hesaplama $WAGE_YEAR yılı brüt asgari ücreti (${formatTrInt(GROSS_MIN_WAGE)} TL) baz alarak bilgilendirme amaçlı yapılmıştır; kesin tutarlar için MEB mesleki eğitim biriminizden ve SGK’dan teyit alınız.",
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
                textAlign = TextAlign.Center,
                modifier = Modifier.fillMaxWidth(),
            )
            Spacer(Modifier.height(24.dp))
        }
    }
}

// ---------- Alt bileşenler ----------

@Composable
private fun InternTypeCard(
    type: InternType,
    selected: Boolean,
    onClick: () -> Unit,
) {
    val borderColor = if (selected) Primary else TextSoft.copy(alpha = 0.25f)
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .border(1.dp, borderColor, RoundedCornerShape(Dimens.radiusMd))
            .background(if (selected) PrimarySoft else Color.Transparent, RoundedCornerShape(Dimens.radiusMd))
            .clickable { onClick() }
            .padding(12.dp),
    ) {
        Text(
            text = type.label,
            style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Black),
            color = if (selected) Primary else TextStrong,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = type.desc,
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )
    }
}

@Composable
private fun OsbChoice(
    label: String,
    selected: Boolean,
    modifier: Modifier = Modifier,
    onClick: () -> Unit,
) {
    Box(
        modifier = modifier
            .border(
                1.dp,
                if (selected) Primary else TextSoft.copy(alpha = 0.25f),
                RoundedCornerShape(Dimens.radiusMd),
            )
            .background(if (selected) PrimarySoft else Color.Transparent, RoundedCornerShape(Dimens.radiusMd))
            .clickable { onClick() }
            .padding(horizontal = 12.dp, vertical = 12.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
            color = if (selected) Primary else TextSoft,
        )
    }
}

@Composable
private fun ResultHint(text: String, color: Color) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Icon(
            Icons.Rounded.CheckCircle,
            contentDescription = null,
            tint = color,
            modifier = Modifier.size(18.dp),
        )
        Spacer(Modifier.width(8.dp))
        Text(
            text = text,
            style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Black),
            color = color,
        )
    }
}

@Composable
private fun StatTile(
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    label: String,
    value: String,
    hint: String,
    modifier: Modifier = Modifier,
) {
    StajyeriCard(modifier = modifier) {
        Icon(
            icon,
            contentDescription = null,
            tint = Primary,
            modifier = Modifier.size(16.dp),
        )
        Spacer(Modifier.height(6.dp))
        Text(
            text = label,
            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Black),
            color = TextSoft,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = value,
            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Black),
            color = TextStrong,
        )
        Text(
            text = hint,
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )
    }
}

@Composable
private fun CtaButton(
    text: String,
    onClick: () -> Unit,
) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .background(Accent, RoundedCornerShape(Dimens.radiusMd))
            .clickable { onClick() }
            .padding(horizontal = 16.dp, vertical = 14.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Black),
            color = Color.White,
        )
    }
}

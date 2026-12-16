package com.stajyeri.android.ui.tools

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.background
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
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ArrowForward
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.ExpandMore
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material.icons.rounded.WorkspacePremium
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.Haptics
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.SoftBadge
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Info
import com.stajyeri.android.ui.theme.InfoSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.NavyDeep
import com.stajyeri.android.ui.theme.OnDark
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun PatikaScreen(
    onBack: () -> Unit,
    onOpenLink: (String) -> Unit,
    onOpenJobs: (String) -> Unit = {},
) {
    val viewModel: PatikaViewModel = viewModel(
        factory = viewModelFactory { initializer { PatikaViewModel() } },
    )
    val state by viewModel.state.collectAsState()
    val clipboardManager = LocalClipboardManager.current
    val context = LocalContext.current
    val haptic = LocalHapticFeedback.current

    val result = state.durum?.let { durum ->
        state.hedef?.let { hedef -> PatikaData.buildPatika(durum, hedef) }
    }
    val summary = result?.let {
        PatikaData.buildPatikaSummary(
            it.durum.label,
            it.hedef.label,
            it.stages.map { stage -> stage.title },
        )
    }.orEmpty()

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Staj Patikası", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = Dimens.screenPadding, vertical = 12.dp),
        ) {
            when (state.step) {
                0 -> PatikaIntro(
                    onStart = { viewModel.start() },
                    onOpenFieldTest = { onOpenLink("/alan-secim") },
                )

                1 -> PatikaDurumStep(
                    selected = state.durum,
                    onSelect = { viewModel.selectDurum(it) },
                    onBack = { viewModel.back() },
                )

                2 -> PatikaHedefStep(
                    selectedHedef = state.hedef,
                    selectedAlan = state.alan,
                    onSelectHedef = { viewModel.selectHedef(it) },
                    onSelectAlan = { viewModel.selectAlan(it) },
                    onShowResult = { viewModel.showResult() },
                    onBack = { viewModel.back() },
                )

                3 -> if (result != null) {
                    PatikaResultContent(
                        result = result,
                        alan = state.alan,
                        onOpenLink = onOpenLink,
                        onOpenJobs = onOpenJobs,
                        onCopy = {
                            clipboardManager.setText(AnnotatedString(summary))
                            // Dokunsal geri bildirim — kopyalandı (iOS ile aynı)
                            Haptics.light(haptic)
                            viewModel.markCopied()
                        },
                        copied = state.copied,
                        onShare = {
                            val url = "https://wa.me/?text=${Uri.encode(summary)}"
                            // WhatsApp/tarayıcı yoksa ekran çökmesin.
                            runCatching {
                                context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                            }
                        },
                        onRestart = { viewModel.restart() },
                    )
                }
            }

            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun PatikaIntro(
    onStart: () -> Unit,
    onOpenFieldTest: () -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(NavyDeep, RoundedCornerShape(Dimens.radiusXl))
            .padding(Dimens.cardPadding),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Row(
            modifier = Modifier
                .background(PrimarySoft, RoundedCornerShape(Dimens.radiusXl))
                .padding(horizontal = 12.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                Icons.Rounded.WorkspacePremium,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(16.dp),
            )
            Spacer(Modifier.width(6.dp))
            Text(
                text = "Çıraktan Ustaya Yol Haritası",
                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                color = Primary,
            )
        }

        Spacer(Modifier.height(16.dp))

        Text(
            text = "Staj Patikanı Oluştur",
            style = MaterialTheme.typography.headlineMedium.copy(fontWeight = FontWeight.Bold),
            color = OnDark,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = "Nerede olduğunu ve nereye gitmek istediğini söyle; çıraklıktan ustalığa, üniversiteye veya kendi işyerine uzanan yol haritanı aşama aşama çıkaralım. Ücret hakların ve gereken belgeler dahil — ücretsiz.",
            style = MaterialTheme.typography.bodyMedium,
            color = TextSoft,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )

        Spacer(Modifier.height(20.dp))

        IntroStep(number = 1, title = "Durumunu seç", desc = "8. sınıf mı, çırak mı, kalfa mı, mezun mu?")
        Spacer(Modifier.height(8.dp))
        IntroStep(number = 2, title = "Hedefini gir", desc = "Usta belgesi, işyeri, üniversite veya maaşlı iş.")
        Spacer(Modifier.height(8.dp))
        IntroStep(number = 3, title = "Patikan hazır", desc = "Aşamalar, belgeler ve ücret hakların listeli.")

        Spacer(Modifier.height(20.dp))

        PrimaryButton(
            text = "Patikamı Oluştur",
            onClick = onStart,
            leadingIcon = Icons.Rounded.ArrowForward,
        )

        Spacer(Modifier.height(12.dp))
        Text(
            text = "Alanını henüz seçmediysen önce ",
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )
        Text(
            text = "Alan Seçim Testini",
            modifier = Modifier.clickable { onOpenFieldTest() },
            style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
            color = Primary,
        )
        Text(
            text = " çözebilirsin.",
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )
    }
}

@Composable
private fun IntroStep(number: Int, title: String, desc: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(Surface.copy(alpha = 0.06f), RoundedCornerShape(Dimens.radiusLg))
            .padding(12.dp),
        verticalAlignment = Alignment.Top,
    ) {
        Box(
            modifier = Modifier
                .size(24.dp)
                .background(Primary, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Text(
                text = number.toString(),
                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                color = NavyDeep,
            )
        }
        Spacer(Modifier.width(10.dp))
        Column {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                color = OnDark,
            )
            Spacer(Modifier.height(2.dp))
            Text(
                text = desc,
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
    }
}

@Composable
private fun PatikaDurumStep(
    selected: PatikaDurum?,
    onSelect: (PatikaDurum) -> Unit,
    onBack: () -> Unit,
) {
    StepHeader(
        current = 1,
        title = "Şu an neredesin?",
        desc = "Durumunu seç — patikan tam buradan başlayacak, gerisi gelmeyecek.",
    )
    Spacer(Modifier.height(16.dp))

    PatikaData.durumlar.forEach { option ->
        StajyeriCard(onClick = { onSelect(option.id) }) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(text = option.emoji, style = MaterialTheme.typography.headlineSmall)
                Spacer(Modifier.width(12.dp))
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = option.label,
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                        color = if (selected == option.id) Primary else TextStrong,
                    )
                    Spacer(Modifier.height(2.dp))
                    Text(
                        text = option.desc,
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                    )
                }
                Icon(
                    Icons.Rounded.ChevronRight,
                    contentDescription = null,
                    tint = if (selected == option.id) Primary else TextSoft,
                    modifier = Modifier.size(20.dp),
                )
            }
        }
        Spacer(Modifier.height(10.dp))
    }

    SecondaryButton(
        text = "Geri",
        onClick = onBack,
        leadingIcon = Icons.Rounded.ExpandMore,
    )
}

@Composable
private fun PatikaHedefStep(
    selectedHedef: PatikaHedef?,
    selectedAlan: String?,
    onSelectHedef: (PatikaHedef) -> Unit,
    onSelectAlan: (String?) -> Unit,
    onShowResult: () -> Unit,
    onBack: () -> Unit,
) {
    StepHeader(
        current = 2,
        title = "Hedefin ne?",
        desc = "Bir hedef seç; alan bilgisi opsiyonel ama seçersen patikan alanına özel çıkar.",
    )
    Spacer(Modifier.height(16.dp))

    PatikaData.hedefler.forEach { option ->
        StajyeriCard(onClick = { onSelectHedef(option.id) }) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(text = option.emoji, style = MaterialTheme.typography.titleLarge)
                Spacer(Modifier.width(10.dp))
                Text(
                    text = option.label,
                    modifier = Modifier.weight(1f),
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = if (selectedHedef == option.id) Primary else TextStrong,
                )
                if (selectedHedef == option.id) {
                    Icon(
                        Icons.Rounded.CheckCircle,
                        contentDescription = null,
                        tint = Primary,
                        modifier = Modifier.size(20.dp),
                    )
                }
            }
            Spacer(Modifier.height(6.dp))
            Text(
                text = option.desc,
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
        Spacer(Modifier.height(10.dp))
    }

    StajyeriCard {
        PickerField(
            label = "Meslek Alanın (opsiyonel)",
            value = selectedAlan,
            options = listOf("Şimdilik belirsiz — genel patika çıkarılsın") + AppConstants.mesemFields,
            onValueChange = { value ->
                onSelectAlan(value?.takeUnless { it.startsWith("Şimdilik belirsiz") })
            },
            placeholder = "Şimdilik belirsiz — genel patika çıkarılsın",
            allowClear = true,
        )
    }

    Spacer(Modifier.height(16.dp))
    PrimaryButton(
        text = "Patikamı Göster",
        onClick = onShowResult,
        enabled = selectedHedef != null,
        leadingIcon = Icons.Rounded.ArrowForward,
    )
    Spacer(Modifier.height(10.dp))
    SecondaryButton(
        text = "Geri",
        onClick = onBack,
        leadingIcon = Icons.Rounded.ExpandMore,
    )
}

@Composable
private fun PatikaResultContent(
    result: PatikaResult,
    alan: String?,
    onOpenLink: (String) -> Unit,
    onOpenJobs: (String) -> Unit,
    onCopy: () -> Unit,
    copied: Boolean,
    onShare: () -> Unit,
    onRestart: () -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(NavyDeep, RoundedCornerShape(Dimens.radiusXl))
            .padding(Dimens.cardPadding),
    ) {
        Row(
            modifier = Modifier
                .background(PrimarySoft, RoundedCornerShape(Dimens.radiusXl))
                .padding(horizontal = 10.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = "${result.durum.emoji} ${result.durum.label}",
                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                color = OnDark,
            )
        }
        Spacer(Modifier.height(12.dp))
        Text(
            text = "Senin Staj Patikan hazır",
            style = MaterialTheme.typography.headlineSmall.copy(fontWeight = FontWeight.Bold),
            color = OnDark,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = (if (result.track == PatikaTrack.MTAL) {
                "Meslek lisesi (3+2) rotası — 3308 kapsamında"
            } else {
                "MESEM çıraklık rotası — 3308 kapsamında"
            }) + " · ${result.stages.size} aşama",
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )
    }

    Spacer(Modifier.height(20.dp))

    result.stages.forEachIndexed { index, stage ->
        StajyeriCard {
            Row(verticalAlignment = Alignment.Top) {
                Box(
                    modifier = Modifier
                        .size(40.dp)
                        .background(PrimarySoft, RoundedCornerShape(Dimens.radiusMd)),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(text = stage.emoji, style = MaterialTheme.typography.titleLarge)
                }
                Spacer(Modifier.width(12.dp))
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = "${index + 1}. ${stage.title}",
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                        color = TextStrong,
                    )
                    Spacer(Modifier.height(6.dp))
                    SoftBadge(
                        text = stage.period,
                        containerColor = Bg,
                        contentColor = TextSoft,
                        borderColor = Border,
                    )
                    stage.ucret?.let { wage ->
                        Spacer(Modifier.height(8.dp))
                        Text(
                            text = "💰 $wage",
                            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                            color = Accent,
                        )
                    }
                }
            }

            Spacer(Modifier.height(10.dp))
            Text(
                text = stage.desc,
                style = MaterialTheme.typography.bodyMedium,
                color = TextMuted,
            )

            if (stage.belgeler.isNotEmpty()) {
                Spacer(Modifier.height(10.dp))
                stage.belgeler.forEach { document ->
                    Row(
                        modifier = Modifier.padding(vertical = 3.dp),
                        verticalAlignment = Alignment.Top,
                    ) {
                        Icon(
                            Icons.Rounded.CheckCircle,
                            contentDescription = null,
                            tint = Primary,
                            modifier = Modifier.size(16.dp),
                        )
                        Spacer(Modifier.width(6.dp))
                        Text(
                            text = document,
                            style = MaterialTheme.typography.bodySmall,
                            color = TextMuted,
                        )
                    }
                }
            }

            if (stage.ipuclari.isNotEmpty()) {
                Spacer(Modifier.height(10.dp))
                NoticeCard(
                    text = stage.ipuclari.joinToString("\n") { "• $it" },
                    icon = Icons.Rounded.AutoAwesome,
                    containerColor = AccentSoft,
                    contentColor = Accent,
                )
            }

            stage.link?.let { link ->
                Spacer(Modifier.height(12.dp))
                Row(
                    modifier = Modifier.clickable { onOpenLink(link.href) },
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = link.label,
                        style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold),
                        color = Primary,
                    )
                    Spacer(Modifier.width(4.dp))
                    Icon(
                        Icons.Rounded.ArrowForward,
                        contentDescription = null,
                        tint = Primary,
                        modifier = Modifier.size(16.dp),
                    )
                }
            }
        }
        Spacer(Modifier.height(12.dp))
    }

    StajyeriCard {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                Icons.Rounded.Wallet,
                contentDescription = null,
                tint = Accent,
                modifier = Modifier.size(22.dp),
            )
            Spacer(Modifier.width(8.dp))
            Text(
                text = "Yol boyunca ücret hakların",
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
        }
        Spacer(Modifier.height(12.dp))
        result.ucretMilestones.forEach { milestone ->
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(Bg, RoundedCornerShape(Dimens.radiusMd))
                    .padding(12.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    text = milestone.label,
                    style = MaterialTheme.typography.bodySmall,
                    color = TextMuted,
                )
                Spacer(Modifier.width(8.dp))
                Text(
                    text = milestone.badge,
                    style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                    color = Accent,
                )
            }
            Spacer(Modifier.height(8.dp))
        }
        NoticeCard(
            text = result.destekNotu,
            icon = Icons.Rounded.Info,
            containerColor = InfoSoft,
            contentColor = Info,
        )
        Spacer(Modifier.height(8.dp))
        Text(
            text = "İMEP nedir? →",
            modifier = Modifier.clickable { onOpenLink("/imep") },
            style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold),
            color = Info,
        )
    }

    alan?.let { selectedField ->
        Spacer(Modifier.height(12.dp))
        StajyeriCard {
            Text(
                text = selectedField,
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
            Spacer(Modifier.height(6.dp))
            Text(
                text = "Bu alanın detaylı rehberi hazırlanıyor; ilanlara şimdiden göz atabilirsin.",
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
    }

    Spacer(Modifier.height(20.dp))
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(NavyDeep, RoundedCornerShape(Dimens.radiusXl))
            .padding(Dimens.cardPadding),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            text = "Patikan ilk aşamasına hazır mısın?",
            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
            color = OnDark,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )
        Spacer(Modifier.height(6.dp))
        Text(
            text = alan?.let { "$it alanındaki aktif staj ve çıraklık ilanlarını incele." }
                ?: "Aktif staj ve çıraklık ilanlarını incele, ilk adımı at.",
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )
        Spacer(Modifier.height(16.dp))
        PrimaryButton(
            text = "İlanları Gör",
            // Seçili alanı ilan ekranına taşı — filtre boşta kalmasın.
            onClick = { onOpenJobs(alan.orEmpty()) },
            leadingIcon = Icons.Rounded.ChevronRight,
        )
    }

    Spacer(Modifier.height(12.dp))
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        CompactAction(
            text = "Patikamı Paylaş",
            onClick = onShare,
            modifier = Modifier.weight(1f),
        )
        CompactAction(
            text = if (copied) "Kopyalandı" else "Patikayı Kopyala",
            onClick = onCopy,
            modifier = Modifier.weight(1f),
        )
    }
    Spacer(Modifier.height(8.dp))
    SecondaryButton(
        text = "Patikayı Yeniden Kur",
        onClick = onRestart,
    )

    Spacer(Modifier.height(16.dp))
    Text(
        text = "Bu patika 3308 sayılı Meslekî Eğitim Kanunu ve MEB uygulamalarına göre bilgi amaçlı hazırlanmıştır; nihai kararlarda okulunun müdürlüğü ve MEB mesleki eğitim biriminden teyit al.",
        style = MaterialTheme.typography.bodySmall,
        color = TextSoft,
        textAlign = androidx.compose.ui.text.style.TextAlign.Center,
    )
}

@Composable
private fun StepHeader(current: Int, title: String, desc: String) {
    Column(
        modifier = Modifier.fillMaxWidth(),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            repeat(3) { index ->
                Box(
                    modifier = Modifier
                        .size(8.dp)
                        .background(
                            color = if (index < current) Primary else Border,
                            shape = CircleShape,
                        ),
                )
            }
        }
        Spacer(Modifier.height(12.dp))
        Text(
            text = title,
            style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold),
            color = TextStrong,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = desc,
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )
    }
}

@Composable
private fun CompactAction(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Box(
        modifier = modifier
            .background(PrimarySoft, RoundedCornerShape(Dimens.radiusMd))
            .clickable { onClick() }
            .padding(horizontal = 10.dp, vertical = 12.dp),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
            color = Primary,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )
    }
}

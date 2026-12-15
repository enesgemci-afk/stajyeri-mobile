package com.stajyeri.android.ui.tools

import androidx.compose.foundation.layout.Arrangement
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
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun WageCalculatorScreen(onBack: () -> Unit) {
    val container = rememberAppContainer()
    val viewModel: WageCalculatorViewModel = viewModel(
        factory = viewModelFactory { initializer { WageCalculatorViewModel() } }
    )
    val state by viewModel.uiState.collectAsState()

    // rememberSaveable: ekran döndürüldüğünde seçimler ve sonuç birlikte korunur.
    var educationLevel by rememberSaveable { mutableStateOf<String?>(null) }
    var city by rememberSaveable { mutableStateOf<String?>(null) }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Staj Ücretleri", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp, vertical = 12.dp),
        ) {
            StajyeriCard {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        Icons.Rounded.Wallet,
                        contentDescription = null,
                        tint = Accent,
                        modifier = Modifier.size(28.dp),
                    )
                    Spacer(Modifier.width(10.dp))
                    Text(
                        text = "Aylık tahmini staj ücretini hesapla",
                        style = MaterialTheme.typography.titleSmall,
                        color = Navy,
                    )
                }
                Spacer(Modifier.height(8.dp))
                Text(
                    text = "Hesaplama, ${AppConstants.MIN_WAGE_YEAR} yılı asgari ücreti " +
                        "üzerinden 3308 sayılı Kanun kapsamında yaklaşık olarak yapılır.",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
            }

            Spacer(Modifier.height(16.dp))

            PickerField(
                label = "Eğitim Seviyesi",
                value = educationLevel,
                options = AppConstants.educationLevels,
                onValueChange = { educationLevel = it },
                allowClear = false,
            )

            Spacer(Modifier.height(14.dp))

            PickerField(
                label = "İl",
                value = city,
                options = AppConstants.turkeyCities,
                onValueChange = { city = it },
                placeholder = "Tüm Türkiye",
            )

            Spacer(Modifier.height(20.dp))

            PrimaryButton(
                text = "Hesapla",
                onClick = { viewModel.calculate(educationLevel, city) },
                leadingIcon = Icons.Rounded.Wallet,
            )

            Spacer(Modifier.height(20.dp))

            when (val current = state) {
                is WageUiState.Error -> {
                    NoticeCard(
                        text = current.message,
                        containerColor = DangerSoft,
                        contentColor = Danger,
                    )
                }

                is WageUiState.Idle -> {
                    NoticeCard(
                        text = "Eğitim seviyeni seç ve \"Hesapla\" butonuna bas.",
                        icon = Icons.Rounded.Info,
                    )
                }

                is WageUiState.Success -> {
                    val result = current.result
                    StajyeriCard {
                        Text(
                            text = "Aylık Tahmini Ücret",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Spacer(Modifier.height(4.dp))
                        Text(
                            text = "${result.category} · ${result.educationLevel} · ${result.city}",
                            style = MaterialTheme.typography.bodySmall,
                            color = TextSoft,
                        )

                        Spacer(Modifier.height(16.dp))

                        if (result.hasLegalMinimum) {
                            Text(
                                text = WageCalculatorViewModel.formatMoney(result.netMonthly),
                                style = MaterialTheme.typography.displayMedium,
                                color = Primary,
                            )
                            Text(
                                text = "Net aylık (yaklaşık)",
                                style = MaterialTheme.typography.bodySmall,
                                color = TextSoft,
                            )

                            Spacer(Modifier.height(12.dp))

                            LinearProgressIndicator(
                                progress = { result.ratio.toFloat() },
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(8.dp),
                                color = Primary,
                                trackColor = PrimarySoft,
                            )
                            Spacer(Modifier.height(6.dp))
                            Text(
                                text = "Asgari ücretin ${WageCalculatorViewModel.formatRatio(result.ratio)}'i",
                                style = MaterialTheme.typography.bodySmall,
                                color = TextStrong,
                            )

                            Spacer(Modifier.height(16.dp))

                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceBetween,
                            ) {
                                Column {
                                    Text(
                                        text = WageCalculatorViewModel.formatMoney(result.grossMonthly),
                                        style = MaterialTheme.typography.titleSmall,
                                        color = Navy,
                                    )
                                    Text(
                                        text = "Brüt aylık (yaklaşık)",
                                        style = MaterialTheme.typography.bodySmall,
                                        color = TextSoft,
                                    )
                                }
                                Column(horizontalAlignment = Alignment.End) {
                                    Text(
                                        text = "%${(result.ratio * 100).toInt()}",
                                        style = MaterialTheme.typography.titleSmall,
                                        color = Accent,
                                    )
                                    Text(
                                        text = "Uygulanan oran",
                                        style = MaterialTheme.typography.bodySmall,
                                        color = TextSoft,
                                    )
                                }
                            }
                        } else {
                            // 3308 kapsamı dışı (üniversite stajı) — kanuni taban yok.
                            Text(
                                text = "Serbest pazarlık",
                                style = MaterialTheme.typography.headlineSmall,
                                color = Accent,
                            )
                            Text(
                                text = "3308 kapsamı dışı — ücret zorunlu değil",
                                style = MaterialTheme.typography.bodySmall,
                                color = TextSoft,
                            )
                        }

                        Spacer(Modifier.height(14.dp))

                        Text(
                            text = result.legalBasis,
                            style = MaterialTheme.typography.bodySmall,
                            color = TextSoft,
                        )
                    }

                    Spacer(Modifier.height(12.dp))

                    if (result.hasLegalMinimum) {
                        NoticeCard(
                            text = "Bu sonuç tahminidir; kesin tutar asgari ücret zamlarına, " +
                                "işletme uygulamalarına ve yasal kesintilere göre değişebilir.",
                            icon = Icons.Rounded.Info,
                        )
                    } else {
                        NoticeCard(
                            text = "Üniversite (MYO / Lisans) stajında ücret kanunen zorunlu değildir ve " +
                                "işletmeyle serbestçe belirlenir. SGK primi ise Genç İstihdam Paketi " +
                                "kapsamında Hazine tarafından karşılanır. CV'nde \"ücretli staj\" " +
                                "tercihi güçlü bir sinyaldir.",
                            icon = Icons.Rounded.Info,
                        )
                    }
                }
            }

            Spacer(Modifier.height(24.dp))
        }
    }
}
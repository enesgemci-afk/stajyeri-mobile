package com.stajyeri.android.ui.tools

import androidx.compose.foundation.background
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
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.People
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.SectionHeader
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun InterviewScreen(
    onBack: () -> Unit,
    /** Kronometreli mülakat provası web'de — mobil karşılığı yok. */
    onOpenPractice: ((android.content.Context) -> Unit)? = null,
) {
    val viewModel: InterviewViewModel = viewModel(
        factory = viewModelFactory { initializer { InterviewViewModel() } },
    )
    val state by viewModel.state.collectAsState()
    val fieldQuestions = state.selectedField?.let { InterviewData.getInterviewQuestions(it) }.orEmpty()
    // LocalContext yalnızca kompozisyon sırasında okunabilir — lambda içinde
    // doğrudan okunamaz, bu yüzden burada bir kez alınır.
    val context = LocalContext.current

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Mülakat Soruları", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = Dimens.screenPadding, vertical = 12.dp),
        ) {
            Column(
                modifier = Modifier.fillMaxWidth(),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Row(
                    modifier = Modifier
                        .background(PrimarySoft, RoundedCornerShape(Dimens.radiusXl))
                        .padding(horizontal = 12.dp, vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(
                        Icons.Rounded.AutoAwesome,
                        contentDescription = null,
                        tint = Primary,
                        modifier = Modifier.size(16.dp),
                    )
                    Spacer(Modifier.width(6.dp))
                    Text(
                        text = "REHBER",
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                        color = Primary,
                    )
                }
                Spacer(Modifier.height(12.dp))
                Text(
                    text = "Staj Mülakatında Sorulan Sorular",
                    style = MaterialTheme.typography.headlineSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                    textAlign = TextAlign.Center,
                )
                Spacer(Modifier.height(6.dp))
                Text(
                    text = "İşletmeler stajyer ararken genelde aynı soruları sorar. Aşağıdaki soruları önceden yanıtlayıp provasını yaparsan mülakatta çok daha rahat olursun.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextSoft,
                    textAlign = TextAlign.Center,
                )
            }

            Spacer(Modifier.height(20.dp))

            // Prova kartı — iOS'ta olduğu gibi web'deki provas ekranını açar.
            StajyeriCard(
                onClick = {
                    if (onOpenPractice != null) {
                        onOpenPractice(context)
                    } else {
                        runCatching {
                            context.startActivity(
                                android.content.Intent(
                                    android.content.Intent.ACTION_VIEW,
                                    android.net.Uri.parse("https://www.stajyeri.net/rehber/mulakat-provasi"),
                                ),
                            )
                        }
                    }
                },
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .background(PrimarySoft, CircleShape),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            Icons.Rounded.AutoAwesome,
                            contentDescription = null,
                            tint = Primary,
                            modifier = Modifier.size(20.dp),
                        )
                    }
                    Spacer(Modifier.width(12.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Kronometreli Mülakat Provası yap",
                            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                            color = TextStrong,
                        )
                        Spacer(Modifier.height(2.dp))
                        Text(
                            text = "6 soru, soru başına 2 dakika; cevaplarını yaz, kendini puanla, hazır olup olmadığını gör.",
                            style = MaterialTheme.typography.bodySmall,
                            color = TextSoft,
                        )
                    }
                    Spacer(Modifier.width(8.dp))
                    Icon(
                        Icons.Rounded.ChevronRight,
                        contentDescription = null,
                        tint = Primary,
                        modifier = Modifier.size(18.dp),
                    )
                }
            }

            Spacer(Modifier.height(20.dp))

            SectionHeader(title = "Her Mülakatta Sorulan 8 Soru")
            Spacer(Modifier.height(10.dp))

            InterviewData.generalQuestions.forEachIndexed { index, item ->
                GeneralQuestionCard(
                    number = index + 1,
                    question = item,
                )
                Spacer(Modifier.height(10.dp))
            }

            Spacer(Modifier.height(12.dp))

            StajyeriCard {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        Icons.Rounded.People,
                        contentDescription = null,
                        tint = Primary,
                        modifier = Modifier.size(20.dp),
                    )
                    Spacer(Modifier.width(8.dp))
                    Text(
                        text = "Alanına Özel Sorular",
                        style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                        color = TextStrong,
                    )
                }
                Spacer(Modifier.height(4.dp))
                Text(
                    text = "Meslek alanını seç; o alanda iş verenlerin merak ettiği soruları ve ipuçlarını gör.",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
                Spacer(Modifier.height(12.dp))
                PickerField(
                    label = "Meslek alanı seç...",
                    value = state.selectedField,
                    options = AppConstants.mesemFields,
                    onValueChange = { viewModel.selectField(it) },
                    placeholder = "Meslek alanı seç...",
                    allowClear = true,
                )
                Spacer(Modifier.height(12.dp))

                if (fieldQuestions.isNotEmpty()) {
                    fieldQuestions.forEach { item ->
                        FieldQuestionCard(question = item)
                        Spacer(Modifier.height(8.dp))
                    }
                } else {
                    NoticeCard(
                        text = "Yukarıdan alan seçtiğinde burada sorular listelenecek.",
                        icon = Icons.Rounded.AutoAwesome,
                    )
                }
            }

            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun GeneralQuestionCard(
    number: Int,
    question: InterviewQuestion,
) {
    StajyeriCard {
        Row(verticalAlignment = Alignment.Top) {
            Box(
                modifier = Modifier
                    .size(22.dp)
                    .background(PrimarySoft, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = number.toString(),
                    style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                    color = Primary,
                )
            }
            Spacer(Modifier.width(10.dp))
            Text(
                text = question.q,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
        }
        Spacer(Modifier.height(8.dp))
        Row(verticalAlignment = Alignment.Top) {
            Icon(
                Icons.Rounded.AutoAwesome,
                contentDescription = null,
                tint = Accent,
                modifier = Modifier.size(16.dp),
            )
            Spacer(Modifier.width(6.dp))
            Text(
                text = question.tip,
                style = MaterialTheme.typography.bodySmall,
                color = TextMuted,
            )
        }
    }
}

@Composable
private fun FieldQuestionCard(question: InterviewQuestion) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(Bg, RoundedCornerShape(Dimens.radiusXl))
            .padding(12.dp),
        verticalAlignment = Alignment.Top,
    ) {
        Icon(
            Icons.Rounded.CheckCircle,
            contentDescription = null,
            tint = Primary,
            modifier = Modifier.size(18.dp),
        )
        Spacer(Modifier.width(8.dp))
        Column {
            Text(
                text = question.q,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
            Spacer(Modifier.height(6.dp))
            NoticeCard(
                text = "💡 ${question.tip}",
                icon = Icons.Rounded.AutoAwesome,
                containerColor = AccentSoft,
                contentColor = Accent,
            )
        }
    }
}

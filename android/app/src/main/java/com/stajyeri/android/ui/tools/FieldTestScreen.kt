package com.stajyeri.android.ui.tools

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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ArrowBack
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.School
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.SoftBadge
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun FieldTestScreen(onBack: () -> Unit) {
    val container = rememberAppContainer()
    val viewModel: FieldTestViewModel = viewModel(
        factory = viewModelFactory { initializer { FieldTestViewModel() } }
    )
    val state by viewModel.state.collectAsState()

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Alan Seçim Testi", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp, vertical = 12.dp),
        ) {
            if (state.finished) {
                TestResults(
                    results = state.results,
                    onRestart = { viewModel.restart() },
                )
                return@Column
            }

            val question = viewModel.questions.getOrNull(state.questionIndex)
            if (question == null) {
                NoticeCard(text = "Sorular yüklenemedi.")
                return@Column
            }

            StajyeriCard {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        Icons.Rounded.Assignment,
                        contentDescription = null,
                        tint = Accent,
                        modifier = Modifier.size(24.dp),
                    )
                    Spacer(Modifier.width(8.dp))
                    Text(
                        text = "Soru ${state.questionIndex + 1} / ${viewModel.questions.size}",
                        style = MaterialTheme.typography.titleSmall,
                        color = Navy,
                    )
                }

                Spacer(Modifier.height(12.dp))

                LinearProgressIndicator(
                    progress = {
                        (state.questionIndex + 1f) / viewModel.questions.size
                    },
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(8.dp),
                    color = Primary,
                    trackColor = PrimarySoft,
                )

                Spacer(Modifier.height(16.dp))

                Text(
                    text = question.text,
                    style = MaterialTheme.typography.titleMedium,
                    color = Navy,
                )

                Spacer(Modifier.height(14.dp))

                question.options.forEachIndexed { index, option ->
                    OptionCard(
                        text = option.text,
                        onClick = { viewModel.selectAnswer(index) },
                    )
                    Spacer(Modifier.height(10.dp))
                }

                if (state.answers.isNotEmpty()) {
                    Spacer(Modifier.height(4.dp))
                    SecondaryButton(
                        text = "Önceki Soru",
                        onClick = { viewModel.goBack() },
                        leadingIcon = Icons.Rounded.ArrowBack,
                    )
                }
            }

            Spacer(Modifier.height(16.dp))

            NoticeCard(
                text = "Sonuçlar yalnızca bir öneridir; kendini en iyi sen tanırsın.",
                icon = Icons.Rounded.School,
            )

            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun OptionCard(
    text: String,
    onClick: () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(Bg, RoundedCornerShape(Dimens.radiusMd))
            .clickable { onClick() }
            .padding(14.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = Modifier
                .size(22.dp)
                .background(PrimarySoft, RoundedCornerShape(50)),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                Icons.Rounded.CheckCircle,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(14.dp),
            )
        }
        Spacer(Modifier.width(12.dp))
        Text(
            text = text,
            style = MaterialTheme.typography.bodyLarge,
            color = TextStrong,
        )
    }
}

@Composable
private fun TestResults(
    results: List<FieldTestResult>,
    onRestart: () -> Unit,
) {
    StajyeriCard {
        Text(
            text = "Sana Uygun Alanlar",
            style = MaterialTheme.typography.headlineSmall,
            color = Navy,
        )
        Spacer(Modifier.height(6.dp))
        Text(
            text = "Yanıtlarına göre en çok öne çıkan alanlar:",
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )

        Spacer(Modifier.height(16.dp))

        results.forEach { result ->
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 6.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    text = result.field,
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                    modifier = Modifier.weight(1f),
                )
                SoftBadge(text = result.group)
            }
            LinearProgressIndicator(
                progress = { (result.percent / 100f).coerceIn(0f, 1f) },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(8.dp),
                color = Primary,
                trackColor = PrimarySoft,
            )
            Spacer(Modifier.height(10.dp))
        }

        Spacer(Modifier.height(8.dp))

        PrimaryButton(
            text = "Testi Yeniden Başlat",
            onClick = onRestart,
            leadingIcon = Icons.Rounded.Assignment,
        )
    }
}
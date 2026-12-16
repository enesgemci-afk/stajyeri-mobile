package com.stajyeri.android.ui.rating

import androidx.compose.foundation.background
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
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.People
import androidx.compose.material.icons.rounded.School
import androidx.compose.material.icons.rounded.Star
import androidx.compose.material.icons.rounded.Verified
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.Messages
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.LoadingState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.components.StarRatingPicker
import com.stajyeri.android.ui.components.ThinDivider
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.OnDark
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

/**
 * Staj Kalite Puanı ekranı.
 *
 * Akış: Başvurularım → onaylı staj → "Stajı Değerlendir" → 4 boyut + yorum.
 * Kaydedilen puan işletmenin herkese açık güven rozetini besler.
 */
@Composable
fun TrainerRatingScreen(
    applicationId: String,
    companyId: String,
    studentId: String,
    onBack: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: TrainerRatingViewModel = viewModel(
        factory = viewModelFactory {
            initializer { TrainerRatingViewModel(container, applicationId, companyId, studentId) }
        }
    )
    val state by viewModel.uiState.collectAsState()

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = "Stajı Değerlendir",
                onBack = onBack,
            )
        },
    ) { padding ->
        when (val current = state) {
            is TrainerRatingUiState.Loading ->
                LoadingState(modifier = Modifier.padding(padding))

            is TrainerRatingUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is TrainerRatingUiState.Success -> {
                LazyColumn(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(padding),
                    contentPadding = androidx.compose.foundation.layout.PaddingValues(
                        start = 16.dp,
                        end = 16.dp,
                        top = 12.dp,
                        bottom = 28.dp,
                    ),
                    verticalArrangement = Arrangement.spacedBy(12.dp),
                ) {
                    item { RatingHeroCard(current) }

                    if (current.existing != null) {
                        item { AlreadyRatedCard(current) }
                        item {
                            SecondaryButton(
                                text = "Kapat",
                                onClick = onBack,
                            )
                        }
                    } else {
                        item { RatingIntroCard() }

                        current.error?.let { message ->
                            item {
                                NoticeCard(
                                    text = message,
                                    icon = Icons.Rounded.Verified,
                                    containerColor = DangerSoft,
                                    contentColor = Danger,
                                )
                            }
                        }

                        item {
                            StajyeriCard {
                                Text(
                                    text = "Kalite boyutları",
                                    style = MaterialTheme.typography.titleMedium,
                                    color = TextStrong,
                                )
                                Spacer(Modifier.height(4.dp))
                                Text(
                                    text = "Her başlık 1 (çok kötü) ile 5 (çok iyi) arasında.",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = TextSoft,
                                )
                                Spacer(Modifier.height(16.dp))

                                StarRatingPicker(
                                    icon = Icons.Rounded.Verified,
                                    label = "Güvenlik",
                                    value = current.safety,
                                    onValueChange = viewModel::setSafety,
                                    helper = "Çalışma ortamının güvenliği ve koruyucu ekipman.",
                                )
                                Spacer(Modifier.height(16.dp))
                                ThinDivider()
                                Spacer(Modifier.height(16.dp))

                                StarRatingPicker(
                                    icon = Icons.Rounded.School,
                                    label = "Eğitim kalitesi",
                                    value = current.educationQuality,
                                    onValueChange = viewModel::setEducationQuality,
                                    helper = "Usta öğretici ve işletmenin öğretim desteği.",
                                )
                                Spacer(Modifier.height(16.dp))
                                ThinDivider()
                                Spacer(Modifier.height(16.dp))

                                StarRatingPicker(
                                    icon = Icons.Rounded.People,
                                    label = "Saygı",
                                    value = current.respect,
                                    onValueChange = viewModel::setRespect,
                                    helper = "Öğrenciye yaklaşım ve iletişim.",
                                )
                                Spacer(Modifier.height(16.dp))
                                ThinDivider()
                                Spacer(Modifier.height(16.dp))

                                StarRatingPicker(
                                    icon = Icons.Rounded.Wallet,
                                    label = "Ücret düzeni",
                                    value = current.wageOrder,
                                    onValueChange = viewModel::setWageOrder,
                                    helper = "3308 kapsamındaki ücretin zamanında ve eksiksiz ödenmesi.",
                                )
                            }
                        }

                        item {
                            StajyeriCard {
                                Text(
                                    text = "Usta öğretici",
                                    style = MaterialTheme.typography.titleMedium,
                                    color = TextStrong,
                                )
                                Spacer(Modifier.height(10.dp))
                                StajyeriTextField(
                                    value = current.trainerName,
                                    onValueChange = viewModel::setTrainerName,
                                    label = "Ad soyad",
                                    placeholder = "Örn. Mehmet Yılmaz",
                                    leadingIcon = Icons.Rounded.People,
                                )
                            }
                        }

                        item {
                            StajyeriCard {
                                Text(
                                    text = "Deneyimin",
                                    style = MaterialTheme.typography.titleMedium,
                                    color = TextStrong,
                                )
                                Spacer(Modifier.height(10.dp))
                                StajyeriTextField(
                                    value = current.comment,
                                    onValueChange = viewModel::setComment,
                                    label = "Kısa yorumun (isteğe bağlı)",
                                    placeholder = "Diğer öğrencilere ne söylemek isterdin?",
                                    singleLine = false,
                                    minLines = 4,
                                    maxLines = 8,
                                )
                            }
                        }

                        item {
                            StajyeriCard {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Icon(
                                        imageVector = Icons.Rounded.Star,
                                        contentDescription = null,
                                        tint = Accent,
                                        modifier = Modifier.size(22.dp),
                                    )
                                    Spacer(Modifier.width(10.dp))
                                    Column(modifier = Modifier.weight(1f)) {
                                        Text(
                                            text = "Tavsiye ederim",
                                            style = MaterialTheme.typography.titleSmall,
                                            color = TextStrong,
                                        )
                                        Text(
                                            text = "Bu staj yerini başka öğrencilere önerirsin.",
                                            style = MaterialTheme.typography.bodySmall,
                                            color = TextSoft,
                                        )
                                    }
                                    Switch(
                                        checked = current.wouldRecommend,
                                        onCheckedChange = viewModel::setWouldRecommend,
                                        colors = SwitchDefaults.colors(
                                            checkedThumbColor = Surface,
                                            checkedTrackColor = Primary,
                                            uncheckedThumbColor = Surface,
                                            uncheckedTrackColor = TextSoft,
                                            uncheckedBorderColor = TextSoft,
                                        ),
                                    )
                                }
                            }
                        }

                        item {
                            PrimaryButton(
                                text = "Değerlendirmeyi Gönder",
                                onClick = viewModel::submit,
                                loading = current.submitting,
                                leadingIcon = Icons.Rounded.CheckCircle,
                            )
                        }
                    }
                }
            }
        }
    }
}

/** Koyu lacivert başlık kartı — marka görsel dili (hero ile aynı). */
@Composable
private fun RatingHeroCard(current: TrainerRatingUiState.Success) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(
                brush = Brush.linearGradient(
                    listOf(Color(0xFF0A1931), Color(0xFF143258)),
                ),
                shape = RoundedCornerShape(Dimens.radiusLg),
            )
            .padding(18.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = Icons.Rounded.Star,
                contentDescription = null,
                tint = Accent,
                modifier = Modifier.size(18.dp),
            )
            Spacer(Modifier.width(6.dp))
            Text(
                text = "STAJ KALİTE PUANI",
                style = MaterialTheme.typography.labelSmall.copy(letterSpacing = 1.2.sp),
                color = Color(0xFFB9C8DC),
            )
        }
        Spacer(Modifier.height(10.dp))
        Text(
            text = current.companyName,
            style = MaterialTheme.typography.headlineSmall,
            color = OnDark,
        )
        Spacer(Modifier.height(4.dp))
        Text(
            text = current.jobTitle,
            style = MaterialTheme.typography.bodySmall,
            color = Color(0xFFB9C8DC),
        )
    }
}

/** Puanların neden önemli olduğunu anlatan kart. */
@Composable
private fun RatingIntroCard() {
    StajyeriCard {
        Text(
            text = "Puanın diğer öğrencilere yardımcı olur",
            style = MaterialTheme.typography.titleMedium,
            color = TextStrong,
        )
        Spacer(Modifier.height(6.dp))
        Text(
            text = "Stajini bitirdin; şimdi bir sonraki öğrenci için bu işletmenin nasıl " +
                "olduğunu anlat. Puanların işletmenin güven rozetini oluşturur ve " +
                "iyi işletmelerin öğrenci bulmasını sağlar.",
            style = MaterialTheme.typography.bodySmall,
            color = TextMuted,
        )
    }
}

/** Zaten değerlendirildiyse: özet + kilitli form. */
@Composable
private fun AlreadyRatedCard(current: TrainerRatingUiState.Success) {
    val existing = current.existing ?: return
    StajyeriCard {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = Icons.Rounded.CheckCircle,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(22.dp),
            )
            Spacer(Modifier.width(8.dp))
            Text(
                text = "Değerlendirmen kaydedildi",
                style = MaterialTheme.typography.titleMedium,
                color = TextStrong,
            )
        }
        Spacer(Modifier.height(4.dp))
        Text(
            text = "Bu staj için tek değerlendirme yapılabilir.",
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
        )
        Spacer(Modifier.height(14.dp))
        ThinDivider()
        Spacer(Modifier.height(14.dp))

        RatedDimension("Güvenlik", existing.safety)
        RatedDimension("Eğitim kalitesi", existing.educationQuality)
        RatedDimension("Saygı", existing.respect)
        RatedDimension("Ücret düzeni", existing.wageOrder)

        existing.trainerName?.takeIf { it.isNotBlank() }?.let {
            Spacer(Modifier.height(14.dp))
            Text(
                text = "Usta öğretici",
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                color = TextSoft,
            )
            Text(
                text = it,
                style = MaterialTheme.typography.bodyMedium,
                color = TextStrong,
            )
        }

        existing.comment?.takeIf { it.isNotBlank() }?.let {
            Spacer(Modifier.height(12.dp))
            Text(
                text = "Yorumun",
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                color = TextSoft,
            )
            Spacer(Modifier.height(4.dp))
            Text(
                text = it,
                style = MaterialTheme.typography.bodySmall,
                color = TextStrong,
            )
        }
    }
}

/** Salt okunur boyut satırı. */
@Composable
private fun RatedDimension(label: String, value: Int?) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 5.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = label,
            style = MaterialTheme.typography.bodySmall,
            color = TextMuted,
            modifier = Modifier.weight(1f),
        )
        Row(verticalAlignment = Alignment.CenterVertically) {
            repeat(5) { index ->
                Icon(
                    imageVector = Icons.Rounded.Star,
                    contentDescription = null,
                    tint = if (value != null && index < value) Accent else Color(0xFFD7DEE8),
                    modifier = Modifier.size(15.dp),
                )
            }
            Spacer(Modifier.width(6.dp))
            Text(
                text = value?.toString() ?: "—",
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
        }
    }
}

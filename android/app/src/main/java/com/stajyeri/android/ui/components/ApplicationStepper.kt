package com.stajyeri.android.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.formatDate
import com.stajyeri.android.data.remote.dto.ApplicationDto
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.OnBrand
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong
import com.stajyeri.android.ui.theme.Surface as SurfaceColor

/**
 * Başvuru ilerleme şeridi — öğrencinin "ne oldu, sırada ne var" sorusunu
 * **görsel** olarak cevaplar.
 *
 * 4 adım, hepsi **gerçek** veriden türetilir:
 *  1. Başvurdun   → `created_at`
 *  2. Veli onayı  → `guardian_status` (not_required → atlanır)
 *  3. İşveren yanıtı → `responded_at`
 *  4. Staj onayı  → `status` (approved / rejected)
 *
 * Renk rolleri (tasarım sözleşmesi): teal = tamamlandı/teal halka = sıradaki,
 * kırmızı = olumsuz, gri = bekliyor. Yeni eylem **eklemez** — kartın 3-4
 * aksiyon kuralı bozulmaz.
 */
@Composable
fun ApplicationStepper(
    application: ApplicationDto,
    modifier: Modifier = Modifier,
) {
    val steps = buildSteps(application)

    Column(modifier = modifier.fillMaxWidth()) {
        Row(modifier = Modifier.fillMaxWidth()) {
            steps.forEachIndexed { index, step ->
                Column(
                    modifier = Modifier.weight(1f),
                    horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    Box(
                        modifier = Modifier.fillMaxWidth(),
                        contentAlignment = Alignment.Center,
                    ) {
                        // Adımdan adıma bağlayan hat (daire altında kalır).
                        Box(
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(2.dp)
                                .background(if (step.state == StepState.DONE) Primary else Border),
                        )
                        StepCircle(state = step.state)
                    }
                    Spacer(Modifier.height(6.dp))
                    Text(
                        text = step.label,
                        style = MaterialTheme.typography.labelSmall.copy(
                            fontWeight = FontWeight.SemiBold,
                        ),
                        color = when (step.state) {
                            StepState.DONE -> TextStrong
                            StepState.ACTIVE -> Primary
                            StepState.FAILED -> Danger
                            else -> TextFaint
                        },
                        textAlign = TextAlign.Center,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                    if (step.dateText != null) {
                        Spacer(Modifier.height(2.dp))
                        Text(
                            text = step.dateText,
                            style = MaterialTheme.typography.labelSmall,
                            color = TextFaint,
                            textAlign = TextAlign.Center,
                            maxLines = 1,
                        )
                    }
                }
            }
        }
    }
}

/** Adımın görsel durumu. */
enum class StepState { DONE, ACTIVE, PENDING, FAILED, SKIPPED }

/** İlerleme şeridinin tek adımı. */
private data class Step(
    val label: String,
    val state: StepState,
    val dateText: String? = null,
)

/** Başvuru kaydından 4 adımlık ilerleme durumu türetilir. */
private fun buildSteps(application: ApplicationDto): List<Step> {
    val status = application.status
    val rejected = status == AppConstants.STATUS_REJECTED
    val approved = status == AppConstants.STATUS_APPROVED
    val guardian = application.guardianStatus

    val veliState = when (guardian) {
        AppConstants.GUARDIAN_APPROVED -> StepState.DONE
        AppConstants.GUARDIAN_REJECTED -> StepState.FAILED
        AppConstants.GUARDIAN_PENDING -> StepState.ACTIVE
        else -> StepState.SKIPPED
    }

    val yanitState = when {
        application.respondedAt != null -> StepState.DONE
        rejected -> StepState.FAILED
        else -> StepState.ACTIVE
    }

    val onayState = when {
        approved -> StepState.DONE
        rejected -> StepState.FAILED
        else -> StepState.PENDING
    }

    return listOf(
        Step(
            label = "Başvurdun",
            state = StepState.DONE,
            dateText = application.createdAt?.let { formatDate(it) },
        ),
        Step(
            label = "Veli onayı",
            state = veliState,
            dateText = if (veliState == StepState.DONE) "Tamam" else null,
        ),
        Step(
            label = "İşveren yanıtı",
            state = yanitState,
            dateText = application.respondedAt?.let { formatDate(it) },
        ),
        Step(
            label = "Staj onayı",
            state = onayState,
            dateText = if (approved) "Onaylandı" else null,
        ),
    )
}

/** Adım dairesi: dolu teal + onay, halka + nokta (aktif), boş (bekliyor), kırmızı (olumsuz). */
@Composable
private fun StepCircle(state: StepState) {
    val size = 26.dp
    val background = when (state) {
        StepState.DONE -> Primary
        StepState.ACTIVE -> PrimarySoft
        StepState.FAILED -> Danger
        else -> SurfaceColor
    }
    val borderColor = when (state) {
        StepState.DONE -> Primary
        StepState.ACTIVE -> Primary
        StepState.FAILED -> Danger
        else -> Border
    }

    Box(
        modifier = Modifier
            .size(size)
            .background(background, CircleShape)
            .border(2.dp, borderColor, CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        when (state) {
            StepState.DONE -> Icon(
                Icons.Rounded.Check,
                contentDescription = null,
                tint = OnBrand,
                modifier = Modifier.size(15.dp),
            )

            StepState.ACTIVE -> Box(
                modifier = Modifier
                    .size(9.dp)
                    .background(Primary, CircleShape),
            )

            StepState.FAILED -> Icon(
                Icons.Rounded.Close,
                contentDescription = null,
                tint = Color.White,
                modifier = Modifier.size(15.dp),
            )

            StepState.SKIPPED -> Box(
                modifier = Modifier
                    .size(width = 9.dp, height = 2.dp)
                    .background(TextSoft, CircleShape),
            )

            StepState.PENDING -> Unit
        }
    }
}

package com.stajyeri.android.ui.employer

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Info
import com.stajyeri.android.ui.theme.InfoSoft
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

/**
 * İlan ekleme / düzenleme formu.
 *
 * Alanlar web `app/ilan-ver/page.tsx` ile aynı kümede:
 * başlık, alan, program tipi, il, ilçe, kontenjan, servis, yemek, ücret, açıklama.
 */
@Composable
fun EmployerJobFormScreen(
    jobId: String?,
    onBack: () -> Unit,
    onSaved: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: EmployerJobFormViewModel = viewModel(
        factory = viewModelFactory { initializer { EmployerJobFormViewModel(container) } }
    )
    val state by viewModel.formState.collectAsState()

    LaunchedEffect(jobId) {
        if (jobId != null) viewModel.load(jobId)
    }

    LaunchedEffect(state.saved) {
        if (state.saved) onSaved()
    }

    Scaffold(
        containerColor = com.stajyeri.android.ui.theme.Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = if (state.isEdit) "İlanı Düzenle" else "Yeni İlan",
                onBack = onBack,
            )
        },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = Dimens.screenPadding, vertical = 12.dp),
        ) {
            state.error?.let { error ->
                NoticeCard(
                    text = error,
                    icon = Icons.Rounded.Info,
                    containerColor = DangerSoft,
                    contentColor = Danger,
                )
                Spacer(Modifier.height(12.dp))
            }
            state.notice?.let { notice ->
                NoticeCard(
                    text = notice,
                    icon = Icons.Rounded.Info,
                    containerColor = SuccessSoft,
                    contentColor = Success,
                )
                Spacer(Modifier.height(12.dp))
            }

            StajyeriCard {
                Text(
                    text = "İlan bilgileri",
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                )
                Spacer(Modifier.height(12.dp))

                StajyeriTextField(
                    value = state.title,
                    onValueChange = viewModel::updateTitle,
                    label = "İlan başlığı *",
                    placeholder = "Örn: Bilişim Teknolojileri Çırak Stajı",
                )
                Spacer(Modifier.height(12.dp))

                PickerField(
                    label = "Meslek alanı",
                    value = state.fieldName.ifBlank { null },
                    options = AppConstants.allFields,
                    onValueChange = { viewModel.updateFieldName(it.orEmpty()) },
                    allowClear = false,
                )
                Spacer(Modifier.height(12.dp))

                PickerField(
                    label = "Program tipi",
                    value = AppConstants.programLabel(state.programType),
                    options = AppConstants.programTypes.map { it.label },
                    onValueChange = { selected ->
                        val type = AppConstants.programTypes.firstOrNull { it.label == selected }
                        if (type != null) viewModel.updateProgramType(type.value)
                    },
                    allowClear = false,
                )
                Spacer(Modifier.height(12.dp))

                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    StajyeriTextField(
                        value = state.city,
                        onValueChange = viewModel::updateCity,
                        label = "İl *",
                        placeholder = "İstanbul",
                        modifier = Modifier.weight(1f),
                    )
                    StajyeriTextField(
                        value = state.district,
                        onValueChange = viewModel::updateDistrict,
                        label = "İlçe *",
                        placeholder = "Kadıköy",
                        modifier = Modifier.weight(1f),
                    )
                }
                Spacer(Modifier.height(12.dp))

                StajyeriTextField(
                    value = state.quota,
                    onValueChange = viewModel::updateQuota,
                    label = "Kontenjan *",
                    placeholder = "1",
                    keyboardType = KeyboardType.Number,
                )
                Spacer(Modifier.height(12.dp))

                StajyeriTextField(
                    value = state.wageInfo,
                    onValueChange = viewModel::updateWage,
                    label = "Ücret bilgisi (opsiyonel)",
                    placeholder = "Örn: Asgari ücretin %30'u + yol/prim",
                )
                Spacer(Modifier.height(12.dp))

                StajyeriTextField(
                    value = state.description,
                    onValueChange = viewModel::updateDescription,
                    label = "İlan açıklaması",
                    placeholder = "İşletmenizde stajyerin yapacağı işler, çalışma saatleri ve beklentiler…",
                    singleLine = false,
                    minLines = 4,
                    maxLines = 10,
                )
            }

            Spacer(Modifier.height(12.dp))

            StajyeriCard {
                ToggleRow(
                    title = "Servis",
                    description = "Stajyerlere servis hizmeti sunuyorsunuz",
                    checked = state.hasShuttle,
                    onCheckedChange = viewModel::updateShuttle,
                )
                Spacer(Modifier.height(12.dp))
                ToggleRow(
                    title = "Öğle yemeği",
                    description = "Stajyerlere öğle yemeği sağlanıyor",
                    checked = state.hasLunch,
                    onCheckedChange = viewModel::updateLunch,
                )
                Spacer(Modifier.height(12.dp))
                ToggleRow(
                    title = "İlanı yayında tut",
                    description = "Kapalıyken ilan öğrencilere gösterilmez",
                    checked = state.isActive,
                    onCheckedChange = viewModel::updateActive,
                )
            }

            Spacer(Modifier.height(16.dp))

            PrimaryButton(
                text = if (state.isEdit) "Değişiklikleri kaydet" else "İlanı yayınla",
                onClick = viewModel::save,
                enabled = !state.saving,
                loading = state.saving,
            )

            Spacer(Modifier.height(12.dp))

            NoticeCard(
                text = "İlanınız yayınlandığında uygun alan ve şehirdeki öğrenciler anında görür. İlan bilgilerini 3308 sayılı Kanun'a uygun şekilde giriniz.",
                icon = Icons.Rounded.Info,
                containerColor = InfoSoft,
                contentColor = Info,
            )

            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun ToggleRow(
    title: String,
    description: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
            Text(
                text = description,
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
        Spacer(Modifier.width(12.dp))
        Switch(
            checked = checked,
            onCheckedChange = onCheckedChange,
            colors = SwitchDefaults.colors(
                checkedThumbColor = Primary,
                checkedTrackColor = PrimarySoft,
            ),
        )
    }
}

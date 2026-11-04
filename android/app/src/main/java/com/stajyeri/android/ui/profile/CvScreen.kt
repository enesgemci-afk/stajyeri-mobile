package com.stajyeri.android.ui.profile

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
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
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.Email
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.Phone
import androidx.compose.material.icons.rounded.School
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.FieldPickerField
import com.stajyeri.android.ui.components.LoadingState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.SelectChip
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.TextSoft

@Composable
fun CvScreen(onBack: () -> Unit) {
    val container = rememberAppContainer()
    val viewModel: CvViewModel = viewModel(
        factory = viewModelFactory { initializer { CvViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()

    var fullName by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var city by remember { mutableStateOf<String?>(null) }
    var educationLevel by remember { mutableStateOf<String?>(null) }
    var fieldName by remember { mutableStateOf<String?>(null) }
    var schoolName by remember { mutableStateOf("") }
    var about by remember { mutableStateOf("") }
    var skills by remember { mutableStateOf(emptyList<String>()) }
    var experiences by remember { mutableStateOf(emptyList<String>()) }
    var initialized by remember { mutableStateOf(false) }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "CV Oluştur", onBack = onBack) },
    ) { padding ->
        when (val current = state) {
            is CvUiState.Loading -> LoadingState(modifier = Modifier.padding(padding))

            is CvUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is CvUiState.Success -> {
                if (!initialized) {
                    initialized = true
                    fullName = current.fullName
                    phone = current.phone
                    email = current.email
                    city = current.city.takeIf { it.isNotBlank() }
                    educationLevel = current.educationLevel.takeIf { it.isNotBlank() }
                    fieldName = current.fieldName.takeIf { it.isNotBlank() }
                    schoolName = current.schoolName
                    about = current.about
                    skills = current.skills
                    experiences = current.experiences
                }

                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(padding)
                        .verticalScroll(rememberScrollState())
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                ) {
                    current.notice?.let { notice ->
                        NoticeCard(text = notice, icon = Icons.Rounded.Description)
                        Spacer(Modifier.height(16.dp))
                    }

                    StajyeriCard {
                        Text(
                            text = "Kişisel Bilgiler",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Spacer(Modifier.height(12.dp))

                        StajyeriTextField(
                            value = fullName,
                            onValueChange = { fullName = it },
                            label = "Ad Soyad",
                            leadingIcon = Icons.Rounded.Person,
                        )
                        Spacer(Modifier.height(12.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            StajyeriTextField(
                                value = phone,
                                onValueChange = { phone = it },
                                label = "Telefon",
                                leadingIcon = Icons.Rounded.Phone,
                                keyboardType = KeyboardType.Phone,
                                modifier = Modifier.weight(1f),
                            )
                            StajyeriTextField(
                                value = email,
                                onValueChange = { email = it },
                                label = "E-posta",
                                leadingIcon = Icons.Rounded.Email,
                                keyboardType = KeyboardType.Email,
                                modifier = Modifier.weight(1f),
                            )
                        }
                        Spacer(Modifier.height(12.dp))
                        PickerField(
                            label = "Şehir",
                            value = city,
                            options = AppConstants.turkeyCities,
                            onValueChange = { city = it },
                        )
                        Spacer(Modifier.height(12.dp))
                        FieldPickerField(
                            label = "Meslek Alanı",
                            value = fieldName,
                            onValueChange = { fieldName = it },
                        )
                        Spacer(Modifier.height(12.dp))
                        PickerField(
                            label = "Eğitim Seviyesi",
                            value = educationLevel,
                            options = AppConstants.educationLevels,
                            onValueChange = { educationLevel = it },
                            allowClear = false,
                        )
                        Spacer(Modifier.height(12.dp))
                        StajyeriTextField(
                            value = schoolName,
                            onValueChange = { schoolName = it },
                            label = "Okul Adı",
                            leadingIcon = Icons.Rounded.School,
                        )
                    }

                    Spacer(Modifier.height(16.dp))

                    StajyeriCard {
                        Text(
                            text = "Hakkında",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Spacer(Modifier.height(12.dp))
                        StajyeriTextField(
                            value = about,
                            onValueChange = { about = it },
                            label = "Kendini tanıt",
                            placeholder = "Kısa bir özgeçmiş yaz...",
                            singleLine = false,
                            minLines = 4,
                            maxLines = 8,
                        )
                    }

                    Spacer(Modifier.height(16.dp))

                    StajyeriCard {
                        Text(
                            text = "Beceriler",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Spacer(Modifier.height(12.dp))
                        StringListEditor(
                            items = skills,
                            onItemsChange = { skills = it },
                            placeholder = "Örn. AutoCAD",
                            label = "Beceri ekle",
                        )
                    }

                    Spacer(Modifier.height(16.dp))

                    StajyeriCard {
                        Text(
                            text = "Deneyimler",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Spacer(Modifier.height(12.dp))
                        StringListEditor(
                            items = experiences,
                            onItemsChange = { experiences = it },
                            placeholder = "Örn. 2025 yaz stajı - ABC Makine",
                            label = "Deneyim ekle",
                        )
                    }

                    Spacer(Modifier.height(24.dp))

                    PrimaryButton(
                        text = "Özgeçmişi Kaydet",
                        onClick = {
                            viewModel.save(
                                fullName = fullName,
                                phone = phone,
                                email = email,
                                city = city.orEmpty(),
                                educationLevel = educationLevel.orEmpty(),
                                fieldName = fieldName.orEmpty(),
                                schoolName = schoolName,
                                about = about,
                                skills = skills,
                                experiences = experiences,
                            )
                        },
                    )

                    Spacer(Modifier.height(12.dp))
                    Text(
                        text = "Özgeçmişin hesabına kaydedilir; başvurularında işverenlerle paylaşılır.",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                    )
                    Spacer(Modifier.height(24.dp))
                }
            }
        }
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun StringListEditor(
    items: List<String>,
    onItemsChange: (List<String>) -> Unit,
    placeholder: String,
    label: String,
) {
    var draft by remember { mutableStateOf("") }

    Row(verticalAlignment = Alignment.CenterVertically) {
        StajyeriTextField(
            value = draft,
            onValueChange = { draft = it },
            placeholder = placeholder,
            label = label,
            modifier = Modifier.weight(1f),
        )
        Spacer(Modifier.width(8.dp))
        SecondaryButton(
            text = "Ekle",
            onClick = {
                val value = draft.trim()
                if (value.isNotBlank() && value !in items) {
                    onItemsChange(items + value)
                    draft = ""
                }
            },
            leadingIcon = Icons.Rounded.Add,
            modifier = Modifier.width(110.dp),
        )
    }

    if (items.isNotEmpty()) {
        Spacer(Modifier.height(10.dp))
        FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            items.forEach { item ->
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    modifier = Modifier.padding(bottom = 8.dp),
                ) {
                    SelectChip(
                        text = item,
                        selected = true,
                        onClick = { onItemsChange(items - item) },
                    )
                    IconButton(
                        onClick = { onItemsChange(items - item) },
                        modifier = Modifier.size(32.dp),
                    ) {
                        Icon(
                            Icons.Rounded.Close,
                            contentDescription = "$item sil",
                            tint = TextSoft,
                            modifier = Modifier.size(16.dp),
                        )
                    }
                }
            }
        }
    }
}
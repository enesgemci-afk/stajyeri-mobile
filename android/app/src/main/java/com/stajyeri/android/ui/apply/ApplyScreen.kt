package com.stajyeri.android.ui.apply

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.net.Uri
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
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.ContentCopy
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.Phone
import androidx.compose.material.icons.rounded.Send
import androidx.compose.material3.Checkbox
import androidx.compose.material3.CheckboxDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.Brand
import com.stajyeri.android.core.isUnderAge
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.AccentButton
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.FieldPickerField
import com.stajyeri.android.ui.components.LoadingState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun ApplyScreen(
    jobId: String,
    onBack: () -> Unit,
    onDone: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: ApplyViewModel = viewModel(
        factory = viewModelFactory { initializer { ApplyViewModel(container, jobId) } }
    )
    val state by viewModel.uiState.collectAsState()
    val context = LocalContext.current

    var fullName by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var birthYear by remember { mutableStateOf("") }
    var message by remember { mutableStateOf("") }
    var guardianName by remember { mutableStateOf("") }
    var guardianPhone by remember { mutableStateOf("") }
    var guardianRelation by remember { mutableStateOf("") }
    var fieldName by remember { mutableStateOf<String?>(null) }
    var educationLevel by remember { mutableStateOf<String?>(null) }
    var kvkkConsented by remember { mutableStateOf(false) }
    var initialized by remember { mutableStateOf(false) }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Başvuru Yap", onBack = onBack) },
    ) { padding ->
        when (val current = state) {
            is ApplyUiState.Loading -> LoadingState(modifier = Modifier.padding(padding))

            is ApplyUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is ApplyUiState.Done -> {
                ApplySuccessContent(
                    result = current.result,
                    onDone = onDone,
                    modifier = Modifier.padding(padding),
                )
            }

            is ApplyUiState.Submitting -> LoadingState(
                label = "Başvurun gönderiliyor...",
                modifier = Modifier.padding(padding),
            )

            is ApplyUiState.Ready -> {
                if (!initialized) {
                    initialized = true
                    fullName = current.defaultFullName.orEmpty()
                    fieldName = current.defaultFieldName
                    educationLevel = current.defaultEducationLevel
                }

                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(padding)
                        .verticalScroll(rememberScrollState())
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                ) {
                    StajyeriCard {
                        Text(
                            text = current.job.title.ifBlank { "İlan" },
                            style = MaterialTheme.typography.titleSmall,
                            color = Navy,
                        )
                        Spacer(Modifier.height(4.dp))
                        Text(
                            text = current.job.company?.companyName ?: "İşletme",
                            style = MaterialTheme.typography.bodySmall,
                            color = TextSoft,
                        )
                    }

                    Spacer(Modifier.height(16.dp))

                    current.errorMessage?.let { error ->
                        NoticeCard(text = error, containerColor = DangerSoft, contentColor = Danger)
                        Spacer(Modifier.height(16.dp))
                    }

                    Text(
                        text = "Başvuru Bilgileri",
                        style = MaterialTheme.typography.titleMedium,
                        color = Navy,
                    )
                    Spacer(Modifier.height(12.dp))

                    StajyeriTextField(
                        value = fullName,
                        onValueChange = { fullName = it },
                        label = "Ad Soyad",
                        placeholder = "Adın ve soyadın",
                        leadingIcon = Icons.Rounded.Person,
                    )

                    Spacer(Modifier.height(12.dp))

                    StajyeriTextField(
                        value = phone,
                        onValueChange = { phone = it },
                        label = "Telefon",
                        placeholder = "05XX XXX XX XX",
                        leadingIcon = Icons.Rounded.Phone,
                        keyboardType = KeyboardType.Phone,
                    )

                    Spacer(Modifier.height(12.dp))

                    StajyeriTextField(
                        value = birthYear,
                        onValueChange = { birthYear = it.filter { c -> c.isDigit() }.take(4) },
                        label = "Doğum Yılı",
                        placeholder = "Örn. 2008",
                        keyboardType = KeyboardType.Number,
                    )

                    Spacer(Modifier.height(12.dp))

                    StajyeriTextField(
                        value = message,
                        onValueChange = { message = it },
                        label = "İşverene Mesajın (opsiyonel)",
                        placeholder = "Kendinden kısaca bahset...",
                        singleLine = false,
                        minLines = 3,
                        maxLines = 6,
                    )

                    // Öğrenci bilgileri — student_profiles kaydı yoksa
                    if (current.needsStudentInfo) {
                        Spacer(Modifier.height(16.dp))
                        Text(
                            text = "Öğrenci Bilgileri",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Spacer(Modifier.height(4.dp))
                        Text(
                            text = "İlk başvurun için bu bilgileri de almamız gerekiyor.",
                            style = MaterialTheme.typography.bodySmall,
                            color = TextSoft,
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
                    }

                    // 18 yaş altı → veli bilgileri (3308 s. Kanun veli muvafakati)
                    val underAge = isUnderAge(birthYear.trim().toIntOrNull())
                    if (underAge) {
                        Spacer(Modifier.height(16.dp))
                        Text(
                            text = "Veli Bilgileri",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Spacer(Modifier.height(4.dp))
                        Text(
                            text = "18 yaş altı başvurularda veli onayı zorunludur. Onay bağlantısı " +
                                "${AppConstants.CONSENT_VALIDITY_DAYS} gün geçerlidir.",
                            style = MaterialTheme.typography.bodySmall,
                            color = TextSoft,
                        )
                        Spacer(Modifier.height(12.dp))

                        StajyeriTextField(
                            value = guardianName,
                            onValueChange = { guardianName = it },
                            label = "Veli Adı Soyadı",
                            placeholder = "Velinin adı soyadı",
                            leadingIcon = Icons.Rounded.Person,
                        )

                        Spacer(Modifier.height(12.dp))

                        StajyeriTextField(
                            value = guardianPhone,
                            onValueChange = { guardianPhone = it },
                            label = "Veli Telefonu",
                            placeholder = "05XX XXX XX XX",
                            leadingIcon = Icons.Rounded.Phone,
                            keyboardType = KeyboardType.Phone,
                        )

                        Spacer(Modifier.height(12.dp))

                        StajyeriTextField(
                            value = guardianRelation,
                            onValueChange = { guardianRelation = it },
                            label = "Yakınlık (opsiyonel)",
                            placeholder = "Örn. Anne, Baba",
                        )
                    }

                    Spacer(Modifier.height(16.dp))

                    // KVKK onayı — zorunlu
                    StajyeriCard {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Checkbox(
                                checked = kvkkConsented,
                                onCheckedChange = { kvkkConsented = it },
                                colors = CheckboxDefaults.colors(
                                    checkedColor = Primary,
                                    uncheckedColor = com.stajyeri.android.ui.theme.BorderSoft,
                                ),
                            )
                            Spacer(Modifier.width(4.dp))
                            Text(
                                text = "KVKK Aydınlatma Metni'ni okudum, kişisel verilerimin " +
                                    "başvuru sürecinde işlenmesini onaylıyorum.",
                                style = MaterialTheme.typography.bodySmall,
                                color = TextStrong,
                                modifier = Modifier.weight(1f),
                            )
                        }
                        TextButton(onClick = { openUrl(context, Brand.KVKK_URL) }) {
                            Text("KVKK Aydınlatma Metni'ni görüntüle", color = Primary)
                        }
                    }

                    Spacer(Modifier.height(20.dp))

                    PrimaryButton(
                        text = "Başvuruyu Gönder",
                        onClick = {
                            viewModel.submit(
                                fullName = fullName,
                                phone = phone,
                                birthYearText = birthYear,
                                message = message,
                                kvkkConsented = kvkkConsented,
                                guardianName = guardianName,
                                guardianPhone = guardianPhone,
                                guardianRelation = guardianRelation,
                                fieldName = fieldName,
                                educationLevel = educationLevel,
                            )
                        },
                    )

                    Spacer(Modifier.height(12.dp))

                    Text(
                        text = "4904 sayılı Kanun gereği öğrencilerden iş bulma karşılığı ücret alınmaz.",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                    )
                    Spacer(Modifier.height(16.dp))
                }
            }
        }
    }
}

@Composable
private fun ApplySuccessContent(
    result: com.stajyeri.android.data.repository.ApplyResult,
    onDone: () -> Unit,
    modifier: Modifier = Modifier,
) {
    val context = LocalContext.current

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 24.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Icon(
            Icons.Rounded.CheckCircle,
            contentDescription = null,
            tint = Success,
            modifier = Modifier.size(64.dp),
        )
        Spacer(Modifier.height(12.dp))
        Text(
            text = "Başvurun alındı!",
            style = MaterialTheme.typography.headlineMedium,
            color = Navy,
        )
        Spacer(Modifier.height(8.dp))

        if (result.needsGuardianConsent && !result.guardianLink.isNullOrBlank()) {
            NoticeCard(
                text = "18 yaş altı olduğun için veli onayı gerekiyor. Aşağıdaki bağlantıyı " +
                    "velinle paylaş; onayladıktan sonra başvurun işleme alınacak.",
                icon = Icons.Rounded.Info,
            )
            Spacer(Modifier.height(16.dp))

            StajyeriCard {
                Text(
                    text = "Veli Onay Bağlantısı",
                    style = MaterialTheme.typography.titleSmall,
                    color = Navy,
                )
                Spacer(Modifier.height(8.dp))
                Text(
                    text = result.guardianLink,
                    style = MaterialTheme.typography.bodyMedium,
                    color = Primary,
                )
                Spacer(Modifier.height(12.dp))

                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    SecondaryButton(
                        text = "Kopyala",
                        onClick = { copyToClipboard(context, result.guardianLink) },
                        leadingIcon = Icons.Rounded.ContentCopy,
                        modifier = Modifier.weight(1f),
                    )
                    AccentButton(
                        text = "WhatsApp ile Paylaş",
                        onClick = { shareLink(context, result.guardianLink) },
                        leadingIcon = Icons.Rounded.Send,
                        modifier = Modifier.weight(1f),
                    )
                }

                Spacer(Modifier.height(8.dp))
                Text(
                    text = "Bağlantı ${AppConstants.CONSENT_VALIDITY_DAYS} gün boyunca geçerlidir. " +
                        "İstersen sonradan Başvurularım ekranından tekrar paylaşabilirsin.",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
            }
        } else {
            NoticeCard(
                text = "Başvurun işletmeye iletildi. Durumunu Başvurularım sayfasından takip edebilirsin.",
                icon = Icons.Rounded.Assignment,
                containerColor = SuccessSoft,
                contentColor = Success,
            )
        }

        Spacer(Modifier.height(24.dp))

        PrimaryButton(text = "Tamam", onClick = onDone)
    }
}

private fun copyToClipboard(context: Context, text: String) {
    val clipboard = context.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
    clipboard?.setPrimaryClip(ClipData.newPlainText("Veli onay bağlantısı", text))
}

private fun shareLink(context: Context, link: String) {
    val whatsapp = Intent(Intent.ACTION_VIEW, Uri.parse("https://wa.me/?text=" + Uri.encode(link)))
    try {
        context.startActivity(whatsapp)
    } catch (e: ActivityNotFoundException) {
        val share = Intent(Intent.ACTION_SEND).apply {
            type = "text/plain"
            putExtra(Intent.EXTRA_TEXT, link)
        }
        context.startActivity(Intent.createChooser(share, "Bağlantıyı paylaş"))
    }
}

private fun openUrl(context: Context, url: String) {
    try {
        context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
    } catch (e: ActivityNotFoundException) {
        // Tarayıcı yoksa sessizce geç
    }
}
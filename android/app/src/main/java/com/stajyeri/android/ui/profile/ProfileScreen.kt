package com.stajyeri.android.ui.profile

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
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.Delete
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.KeyboardArrowRight
import androidx.compose.material.icons.rounded.Logout
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.Phone
import androidx.compose.material.icons.rounded.School
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material.icons.rounded.WorkspacePremium
import androidx.compose.material3.Icon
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
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.Messages
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.ConfirmDialog
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.FieldPickerField
import com.stajyeri.android.ui.components.LoadingState
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SoftBadge
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun ProfileScreen(
    onLogout: () -> Unit,
    onOpenCv: () -> Unit,
    onOpenWageCalculator: () -> Unit,
    onOpenFieldTest: () -> Unit,
    onOpenToolsHub: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: ProfileViewModel = viewModel(
        factory = viewModelFactory { initializer { ProfileViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()
    val isDeletingAccount by viewModel.isDeletingAccount.collectAsState()

    var fullName by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var schoolName by remember { mutableStateOf("") }
    var fieldName by remember { mutableStateOf<String?>(null) }
    var educationLevel by remember { mutableStateOf<String?>(null) }
    var initialized by remember { mutableStateOf(false) }
    var logoutConfirm by remember { mutableStateOf(false) }
    var deleteAccountConfirm by remember { mutableStateOf(false) }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Profil") },
    ) { padding ->
        when (val current = state) {
            is ProfileUiState.Loading -> LoadingState(modifier = Modifier.padding(padding))

            is ProfileUiState.Error -> ErrorState(
                message = current.message,
                onRetry = { viewModel.load() },
                modifier = Modifier.padding(padding),
            )

            is ProfileUiState.Success -> {
                if (!initialized) {
                    initialized = true
                    fullName = current.fullName
                    phone = current.phone
                    schoolName = current.schoolName.orEmpty()
                    fieldName = current.fieldName
                    educationLevel = current.educationLevel
                }

                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(padding)
                        .verticalScroll(rememberScrollState())
                        .padding(horizontal = 16.dp, vertical = 12.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp),
                ) {
                    current.notice?.let { notice ->
                        NoticeCard(text = notice, icon = Icons.Rounded.Person)
                    }

                    // ---------- Kimlik kartı ----------
                    StajyeriCard {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(
                                modifier = Modifier
                                    .size(64.dp)
                                    .background(PrimarySoft, CircleShape),
                                contentAlignment = Alignment.Center,
                            ) {
                                Icon(
                                    Icons.Rounded.Person,
                                    contentDescription = null,
                                    tint = Primary,
                                    modifier = Modifier.size(32.dp),
                                )
                            }
                            Spacer(Modifier.width(14.dp))
                            Column {
                                Text(
                                    text = current.fullName.ifBlank { "Öğrenci" },
                                    style = MaterialTheme.typography.titleMedium,
                                    color = Navy,
                                )
                                Spacer(Modifier.height(2.dp))
                                Text(
                                    text = current.email,
                                    style = MaterialTheme.typography.bodySmall,
                                    color = TextSoft,
                                )
                                Spacer(Modifier.height(6.dp))
                                SoftBadge(text = "Öğrenci")
                            }
                        }
                    }

                    // ---------- Öğrenci bilgileri ----------
                    StajyeriCard {
                        Text(
                            text = "Öğrenci Bilgileri",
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
                        StajyeriTextField(
                            value = phone,
                            onValueChange = { phone = it },
                            label = "Telefon",
                            leadingIcon = Icons.Rounded.Phone,
                            keyboardType = KeyboardType.Phone,
                        )
                        Spacer(Modifier.height(12.dp))
                        StajyeriTextField(
                            value = schoolName,
                            onValueChange = { schoolName = it },
                            label = "Okul Adı",
                            leadingIcon = Icons.Rounded.School,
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
                        Spacer(Modifier.height(16.dp))
                        PrimaryButton(
                            text = "Kaydet",
                            onClick = {
                                viewModel.save(
                                    fullName = fullName,
                                    phone = phone,
                                    fieldName = fieldName,
                                    educationLevel = educationLevel,
                                    schoolName = schoolName,
                                )
                            },
                        )
                    }

                    // ---------- Menü ----------
                    StajyeriCard {
                        Text(
                            text = "Hesabım",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Spacer(Modifier.height(4.dp))
                        MenuRow(
                            icon = Icons.Rounded.Description,
                            title = "CV Oluştur",
                            subtitle = "Özgeçmişini hazırla, başvurularında kullan",
                            onClick = onOpenCv,
                        )
                        MenuRow(
                            icon = Icons.Rounded.Wallet,
                            title = "Staj Ücretleri Hesaplayıcı",
                            subtitle = "3308 sayılı Kanun'a göre tahmini ücret",
                            onClick = onOpenWageCalculator,
                        )
                        MenuRow(
                            icon = Icons.Rounded.Assignment,
                            title = "Alan Seçim Testi",
                            subtitle = "Sana uygun meslek alanını keşfet",
                            onClick = onOpenFieldTest,
                        )
                        MenuRow(
                            icon = Icons.Rounded.WorkspacePremium,
                            title = "Kariyer Araçları",
                            subtitle = "Staj patikası, mülakat, ön yazı, blog",
                            onClick = onOpenToolsHub,
                        )
                    }

                    // ---------- Çıkış ----------
                    StajyeriCard(onClick = { logoutConfirm = true }) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                Icons.Rounded.Logout,
                                contentDescription = null,
                                tint = Danger,
                                modifier = Modifier.size(22.dp),
                            )
                            Spacer(Modifier.width(12.dp))
                            Text(
                                text = "Çıkış Yap",
                                style = MaterialTheme.typography.titleSmall,
                                color = Danger,
                            )
                        }
                    }

                    Spacer(Modifier.height(8.dp))

                    // ---------- Hesabımı Sil (Apple App Store 5.1.1(v)) ----------
                    // Pasif, küçük ve ayrık: yıkıcı eylem çıkıştan sonra
                    // gelir; kullanıcı yanlışlıkla dokunmamalı.
                    StajyeriCard(
                        onClick = { if (!isDeletingAccount) deleteAccountConfirm = true },
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                Icons.Rounded.Delete,
                                contentDescription = null,
                                tint = if (isDeletingAccount) TextSoft else Danger,
                                modifier = Modifier.size(20.dp),
                            )
                            Spacer(Modifier.width(12.dp))
                            Text(
                                text = if (isDeletingAccount) "Hesabın siliniyor…" else Messages.ACCOUNT_DELETE_TITLE,
                                style = MaterialTheme.typography.bodyMedium,
                                color = if (isDeletingAccount) TextSoft else Danger,
                            )
                        }
                    }

                    Spacer(Modifier.height(8.dp))
                }
            }
        }
    }

    if (logoutConfirm) {
        ConfirmDialog(
            title = "Çıkış yap",
            message = "Hesabından çıkmak istediğine emin misin?",
            confirmText = "Çıkış Yap",
            onConfirm = {
                logoutConfirm = false
                viewModel.logout(onLoggedOut = onLogout)
            },
            onDismiss = { logoutConfirm = false },
        )
    }

    if (deleteAccountConfirm) {
        ConfirmDialog(
            title = Messages.ACCOUNT_DELETE_TITLE,
            message = Messages.ACCOUNT_DELETE_MESSAGE,
            confirmText = Messages.ACCOUNT_DELETE_CONFIRM,
            onConfirm = {
                deleteAccountConfirm = false
                viewModel.deleteAccount(onDeleted = onLogout)
            },
            onDismiss = { deleteAccountConfirm = false },
        )
    }
}

@Composable
private fun MenuRow(
    icon: ImageVector,
    title: String,
    subtitle: String,
    onClick: () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() }
            .padding(vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = Modifier
                .size(40.dp)
                .background(PrimarySoft, CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Icon(icon, contentDescription = null, tint = Primary, modifier = Modifier.size(20.dp))
        }
        Spacer(Modifier.width(12.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall,
                color = TextStrong,
            )
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }
        Icon(
            Icons.Rounded.KeyboardArrowRight,
            contentDescription = null,
            tint = TextSoft,
            modifier = Modifier.size(22.dp),
        )
    }
}
package com.stajyeri.android.ui.auth

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Email
import androidx.compose.material.icons.rounded.Lock
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.School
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
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.SuccessSoft
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextSoft

@Composable
fun RegisterScreen(
    onBack: () -> Unit,
    onRegistered: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: AuthViewModel = viewModel(
        factory = viewModelFactory { initializer { AuthViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()

    var fullName by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var passwordVisible by remember { mutableStateOf(false) }
    var schoolName by remember { mutableStateOf("") }

    Scaffold(
        containerColor = Surface,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Kayıt Ol", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 24.dp, vertical = 16.dp),
        ) {
            val currentState = state

            if (currentState is AuthUiState.Success) {
                Column(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    Spacer(Modifier.height(24.dp))
                    Icon(
                        Icons.Rounded.CheckCircle,
                        contentDescription = null,
                        tint = Success,
                        modifier = Modifier.size(56.dp),
                    )
                    Spacer(Modifier.height(12.dp))
                    NoticeCard(
                        text = currentState.message,
                        containerColor = SuccessSoft,
                        contentColor = Success,
                        icon = Icons.Rounded.CheckCircle,
                    )
                    Spacer(Modifier.height(20.dp))
                    PrimaryButton(text = "Giriş Yap", onClick = onRegistered)
                    Spacer(Modifier.height(8.dp))
                    TextButton(onClick = onBack) {
                        Text("Geri dön", color = TextSoft)
                    }
                }
                return@Column
            }

            Text(
                text = "Aramıza katıl",
                style = MaterialTheme.typography.headlineMedium,
                color = Navy,
            )
            Spacer(Modifier.height(6.dp))
            Text(
                text = "MESEM ve meslek lisesi öğrencilerine özel staj platformu.",
                style = MaterialTheme.typography.bodyMedium,
                color = TextSoft,
            )

            Spacer(Modifier.height(20.dp))

            if (currentState is AuthUiState.Error) {
                NoticeCard(
                    text = currentState.message,
                    containerColor = DangerSoft,
                    contentColor = Danger,
                )
                Spacer(Modifier.height(16.dp))
            }

            StajyeriTextField(
                value = fullName,
                onValueChange = { fullName = it },
                label = "Ad Soyad",
                placeholder = "Adın ve soyadın",
                leadingIcon = Icons.Rounded.Person,
            )

            Spacer(Modifier.height(14.dp))

            StajyeriTextField(
                value = email,
                onValueChange = { email = it },
                label = "E-posta",
                placeholder = "ornek@eposta.com",
                leadingIcon = Icons.Rounded.Email,
                keyboardType = KeyboardType.Email,
            )

            Spacer(Modifier.height(14.dp))

            StajyeriTextField(
                value = password,
                onValueChange = { password = it },
                label = "Şifre",
                placeholder = "En az 6 karakter",
                leadingIcon = Icons.Rounded.Lock,
                isPassword = true,
                passwordVisible = passwordVisible,
                onTogglePasswordVisibility = { passwordVisible = !passwordVisible },
                keyboardType = KeyboardType.Password,
            )

            Spacer(Modifier.height(14.dp))

            StajyeriTextField(
                value = schoolName,
                onValueChange = { schoolName = it },
                label = "Okul Adı",
                placeholder = "Okulunun adı",
                leadingIcon = Icons.Rounded.School,
            )

            Spacer(Modifier.height(24.dp))

            PrimaryButton(
                text = "Kayıt Ol",
                onClick = {
                    viewModel.register(
                        fullName = fullName,
                        email = email,
                        password = password,
                        schoolName = schoolName,
                    )
                },
                loading = state is AuthUiState.Loading,
            )

            Spacer(Modifier.height(16.dp))

            Row(modifier = Modifier.fillMaxWidth()) {
                Text(
                    text = "Kayıt olarak KVKK Aydınlatma Metni'ni okuduğunu kabul edersin.",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
            }

            Spacer(Modifier.height(8.dp))

            TextButton(onClick = onRegistered) {
                Text("Zaten hesabın var mı? Giriş yap", color = TextSoft)
            }
        }
    }
}
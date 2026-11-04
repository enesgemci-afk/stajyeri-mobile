package com.stajyeri.android.ui.auth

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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Email
import androidx.compose.material.icons.rounded.Lock
import androidx.compose.material.icons.rounded.School
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.Brand
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.NoticeCard
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.StajyeriTextField
import com.stajyeri.android.ui.theme.Danger
import com.stajyeri.android.ui.theme.DangerSoft
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextSoft

@Composable
fun LoginScreen(
    onLoginSuccess: () -> Unit,
    onRegister: () -> Unit,
    onForgotPassword: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: AuthViewModel = viewModel(
        factory = viewModelFactory { initializer { AuthViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()

    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var passwordVisible by remember { mutableStateOf(false) }

    LaunchedEffect(state) {
        if (state is AuthUiState.LoginSuccess) {
            onLoginSuccess()
        }
    }

    Scaffold(
        containerColor = Surface,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 24.dp, vertical = 32.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.Center,
            ) {
                Icon(
                    Icons.Rounded.School,
                    contentDescription = null,
                    tint = Primary,
                    modifier = Modifier.size(32.dp),
                )
                Spacer(Modifier.height(0.dp))
                Text(
                    text = Brand.NAME,
                    style = MaterialTheme.typography.headlineSmall,
                    color = Navy,
                    modifier = Modifier.padding(start = 8.dp),
                )
            }

            Spacer(Modifier.height(24.dp))

            Text(
                text = "Tekrar hoş geldin",
                style = MaterialTheme.typography.headlineMedium,
                color = Navy,
            )
            Spacer(Modifier.height(6.dp))
            Text(
                text = "Doğru stajı keşfetmek için giriş yap.",
                style = MaterialTheme.typography.bodyMedium,
                color = TextSoft,
            )

            Spacer(Modifier.height(24.dp))

            val currentState = state
            if (currentState is AuthUiState.Error) {
                NoticeCard(
                    text = currentState.message,
                    containerColor = DangerSoft,
                    contentColor = Danger,
                )
                Spacer(Modifier.height(16.dp))
            }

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
                placeholder = "Şifren",
                leadingIcon = Icons.Rounded.Lock,
                isPassword = true,
                passwordVisible = passwordVisible,
                onTogglePasswordVisibility = { passwordVisible = !passwordVisible },
                keyboardType = KeyboardType.Password,
            )

            Spacer(Modifier.height(8.dp))

            TextButton(onClick = onForgotPassword) {
                Text("Şifremi unuttum", color = Primary)
            }

            Spacer(Modifier.height(8.dp))

            PrimaryButton(
                text = "Giriş Yap",
                onClick = { viewModel.login(email, password) },
                loading = state is AuthUiState.Loading,
            )

            Spacer(Modifier.height(20.dp))

            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    text = "Hesabın yok mu?",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextSoft,
                )
                TextButton(onClick = onRegister) {
                    Text(
                        text = "Kayıt ol",
                        color = Primary,
                        fontWeight = FontWeight.Bold,
                    )
                }
            }
        }
    }
}
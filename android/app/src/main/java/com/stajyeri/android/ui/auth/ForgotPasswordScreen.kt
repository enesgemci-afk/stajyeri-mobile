package com.stajyeri.android.ui.auth

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Email
import androidx.compose.material.icons.rounded.Lock
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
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
fun ForgotPasswordScreen(onBack: () -> Unit) {
    val container = rememberAppContainer()
    val viewModel: AuthViewModel = viewModel(
        factory = viewModelFactory { initializer { AuthViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()

    var email by remember { mutableStateOf("") }

    Scaffold(
        containerColor = Surface,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Şifremi Unuttum", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 24.dp, vertical = 16.dp),
        ) {
            Text(
                text = "Şifreni sıfırla",
                style = MaterialTheme.typography.headlineMedium,
                color = Navy,
            )
            Spacer(Modifier.height(6.dp))
            Text(
                text = "E-posta adresini gir; sana şifre sıfırlama bağlantısı gönderelim.",
                style = MaterialTheme.typography.bodyMedium,
                color = TextSoft,
            )

            Spacer(Modifier.height(20.dp))

            val currentState = state
            when (currentState) {
                is AuthUiState.Error -> {
                    NoticeCard(
                        text = currentState.message,
                        containerColor = DangerSoft,
                        contentColor = Danger,
                    )
                    Spacer(Modifier.height(16.dp))
                }

                is AuthUiState.Success -> {
                    NoticeCard(
                        text = currentState.message,
                        containerColor = SuccessSoft,
                        contentColor = Success,
                        icon = Icons.Rounded.Email,
                    )
                    Spacer(Modifier.height(16.dp))
                }

                else -> Unit
            }

            StajyeriTextField(
                value = email,
                onValueChange = { email = it },
                label = "E-posta",
                placeholder = "ornek@eposta.com",
                leadingIcon = Icons.Rounded.Email,
                keyboardType = KeyboardType.Email,
            )

            Spacer(Modifier.height(20.dp))

            PrimaryButton(
                text = "Sıfırlama Bağlantısı Gönder",
                onClick = { viewModel.recover(email) },
                loading = state is AuthUiState.Loading,
                leadingIcon = Icons.Rounded.Lock,
            )
        }
    }
}
package com.stajyeri.android.ui.splash

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.School
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.Brand
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Cyan
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.NavyDeep
import com.stajyeri.android.ui.theme.OnDark
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextSoft

@Composable
fun SplashScreen(
    configError: String?,
    onNavigateToHome: () -> Unit,
    onNavigateToLogin: () -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: SplashViewModel = viewModel(
        factory = viewModelFactory {
            initializer { SplashViewModel(container) }
        }
    )
    val state by viewModel.uiState.collectAsState()

    LaunchedEffect(state) {
        when (state) {
            is SplashUiState.NavigateHome -> onNavigateToHome()
            is SplashUiState.NavigateLogin -> onNavigateToLogin()
            else -> Unit
        }
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(
                brush = Brush.verticalGradient(
                    listOf(NavyDeep, NavyDeep.copy(alpha = 0.92f)),
                ),
            )
            .padding(24.dp),
        contentAlignment = Alignment.Center,
    ) {
        when (val current = state) {
            is SplashUiState.Error -> {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    ErrorState(message = current.message)
                    Spacer(Modifier.height(16.dp))
                    PrimaryButton(
                        text = "Tekrar Dene",
                        onClick = { viewModel.checkSession() },
                        modifier = Modifier.padding(horizontal = 32.dp),
                    )
                }
            }

            else -> {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center,
                ) {
                    Box(
                        modifier = Modifier
                            .size(88.dp)
                            .background(
                                brush = Brush.horizontalGradient(listOf(Accent, Cyan.copy(alpha = 0.7f))),
                                shape = RoundedCornerShape(24.dp),
                            ),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            Icons.Rounded.School,
                            contentDescription = null,
                            tint = OnDark,
                            modifier = Modifier.size(44.dp),
                        )
                    }
                    Spacer(Modifier.height(20.dp))
                    Text(
                        text = Brand.NAME,
                        style = MaterialTheme.typography.displayMedium,
                        color = OnDark,
                    )
                    Spacer(Modifier.height(6.dp))
                    Text(
                        text = Brand.TAGLINE,
                        style = MaterialTheme.typography.bodySmall,
                        color = Cyan,
                        textAlign = TextAlign.Center,
                    )
                    Spacer(Modifier.height(28.dp))
                    if (configError == null) {
                        CircularProgressIndicator(
                            color = Cyan,
                            modifier = Modifier.size(28.dp),
                        )
                    }
                }
            }
        }
    }
}
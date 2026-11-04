package com.stajyeri.android.ui.splash

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface SplashUiState {
    data object Checking : SplashUiState
    data object NavigateHome : SplashUiState
    data object NavigateLogin : SplashUiState
    data class Error(val message: String) : SplashUiState
}

/** Oturum kontrolü: token varsa Anasayfa'ya, yoksa Giriş'e. */
class SplashViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<SplashUiState>(SplashUiState.Checking)
    val uiState: StateFlow<SplashUiState> = _uiState.asStateFlow()

    init {
        checkSession()
    }

    fun checkSession() {
        _uiState.value = SplashUiState.Checking
        viewModelScope.launch {
            val configError = container.configErrorMessage
            if (configError != null) {
                _uiState.value = SplashUiState.Error(configError)
                return@launch
            }
            delay(500) // marka açılış anı
            _uiState.value = if (container.sessionManager.isLoggedIn) {
                SplashUiState.NavigateHome
            } else {
                SplashUiState.NavigateLogin
            }
        }
    }
}
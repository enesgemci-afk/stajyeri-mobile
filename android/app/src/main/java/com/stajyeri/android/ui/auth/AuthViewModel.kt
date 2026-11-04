package com.stajyeri.android.ui.auth

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.core.isValidEmail
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface AuthUiState {
    data object Idle : AuthUiState
    data object Loading : AuthUiState
    data object LoginSuccess : AuthUiState
    data class Success(val message: String) : AuthUiState
    data class Error(val message: String) : AuthUiState
}

class AuthViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<AuthUiState>(AuthUiState.Idle)
    val uiState: StateFlow<AuthUiState> = _uiState.asStateFlow()

    fun login(email: String, password: String) {
        if (!isValidEmail(email)) {
            _uiState.value = AuthUiState.Error(Messages.INVALID_EMAIL)
            return
        }
        if (password.isBlank()) {
            _uiState.value = AuthUiState.Error(Messages.INVALID_CREDENTIALS)
            return
        }
        _uiState.value = AuthUiState.Loading
        viewModelScope.launch {
            container.authRepository.login(email, password)
                .onSuccess { _uiState.value = AuthUiState.LoginSuccess }
                .onFailure { _uiState.value = AuthUiState.Error(ErrorMapper.toUserMessage(it)) }
        }
    }

    fun register(fullName: String, email: String, password: String, schoolName: String) {
        if (fullName.trim().length < 3) {
            _uiState.value = AuthUiState.Error(Messages.NAME_REQUIRED)
            return
        }
        if (!isValidEmail(email)) {
            _uiState.value = AuthUiState.Error(Messages.INVALID_EMAIL)
            return
        }
        if (password.length < 6) {
            _uiState.value = AuthUiState.Error(Messages.WEAK_PASSWORD)
            return
        }
        _uiState.value = AuthUiState.Loading
        viewModelScope.launch {
            container.authRepository.signup(
                fullName = fullName,
                email = email,
                password = password,
                schoolName = schoolName,
            ).onSuccess { result ->
                _uiState.value = if (result.needsEmailConfirmation) {
                    AuthUiState.Success(Messages.SIGNUP_SUCCESS)
                } else {
                    AuthUiState.Success("Kaydınız oluşturuldu. Şimdi giriş yapabilirsiniz.")
                }
            }.onFailure {
                _uiState.value = AuthUiState.Error(ErrorMapper.toUserMessage(it))
            }
        }
    }

    fun recover(email: String) {
        if (!isValidEmail(email)) {
            _uiState.value = AuthUiState.Error(Messages.INVALID_EMAIL)
            return
        }
        _uiState.value = AuthUiState.Loading
        viewModelScope.launch {
            container.authRepository.recover(email)
                .onSuccess { _uiState.value = AuthUiState.Success(Messages.RECOVER_SENT) }
                .onFailure { _uiState.value = AuthUiState.Error(ErrorMapper.toUserMessage(it)) }
        }
    }

    fun clearState() {
        _uiState.value = AuthUiState.Idle
    }
}
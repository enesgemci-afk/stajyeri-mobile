package com.stajyeri.android.ui.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface ProfileUiState {
    data object Loading : ProfileUiState
    data class Success(
        val fullName: String,
        val email: String,
        val phone: String,
        val fieldName: String?,
        val educationLevel: String?,
        val schoolName: String?,
        val notice: String? = null,
    ) : ProfileUiState

    data class Error(val message: String) : ProfileUiState
}

class ProfileViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<ProfileUiState>(ProfileUiState.Loading)
    val uiState: StateFlow<ProfileUiState> = _uiState.asStateFlow()

    private var pendingNotice: String? = null

    init {
        load()
    }

    fun load() {
        _uiState.value = ProfileUiState.Loading
        viewModelScope.launch {
            val profile = runCatching {
                container.profileRepository.getProfile().getOrNull()
            }.getOrNull()
            val studentProfile = runCatching {
                container.applicationRepository.getStudentProfile().getOrNull()
            }.getOrNull()

            _uiState.value = ProfileUiState.Success(
                fullName = profile?.fullName ?: container.authRepository.storedFullName.orEmpty(),
                email = container.authRepository.storedEmail.orEmpty(),
                phone = profile?.phone.orEmpty(),
                fieldName = studentProfile?.fieldName,
                educationLevel = studentProfile?.educationLevel,
                schoolName = studentProfile?.schoolName,
                notice = pendingNotice,
            )
            pendingNotice = null
        }
    }

    fun save(
        fullName: String,
        phone: String,
        fieldName: String?,
        educationLevel: String?,
        schoolName: String,
    ) {
        viewModelScope.launch {
            container.applicationRepository.updateStudentInfo(
                fullName = fullName,
                phone = phone,
                fieldName = fieldName,
                educationLevel = educationLevel,
                schoolName = schoolName,
            ).onSuccess {
                pendingNotice = "Profilin güncellendi."
                load()
            }.onFailure {
                val current = _uiState.value as? ProfileUiState.Success
                _uiState.value = current?.copy(notice = ErrorMapper.toUserMessage(it))
                    ?: ProfileUiState.Error(ErrorMapper.toUserMessage(it))
            }
        }
    }

    fun logout(onLoggedOut: () -> Unit) {
        viewModelScope.launch {
            container.authRepository.logout()
            onLoggedOut()
        }
    }
}
package com.stajyeri.android.ui.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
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

    /** Hesap silme işlemi sürüyor mu (butonu kilitlemek için). */
    private val _isDeletingAccount = MutableStateFlow(false)
    val isDeletingAccount: StateFlow<Boolean> = _isDeletingAccount.asStateFlow()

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

    /**
     * Hesabı ve tüm kişisel veriyi siler (Apple App Store 5.1.1(v)).
     * Rapor, silme sonrası **kalan satır sayısından** doğrulanır —
     * HTTP 200 başarı sanılmaz (RLS bazı tablolarda sessizce 0 satır
     * siler; asıl temizlik FK cascade ile olur).
     *
     * - Tamamen temiz → [onDeleted] çağrılır (oturum kapandı).
     * - Profil silindi ama veri kaldı → dürüst kısmi uyarı + [onDeleted].
     * - Profil silinemedi → uyarı gösterilir, **oturum açık kalır**
     *   (kullanıcı yeniden deneyebilir).
     */
    fun deleteAccount(onDeleted: () -> Unit) {
        viewModelScope.launch {
            _isDeletingAccount.value = true
            val report = container.accountRepository.deleteAccount(onLocalCleanup = {
                container.localFavoritesStore.clearAll()
                container.localJournalStore.clearAll()
            })
            _isDeletingAccount.value = false

            when {
                report.allSucceeded -> onDeleted()
                report.profileDeleted -> {
                    // Hesap silindi ama bazı veriler kaldı — dürüst uyarı.
                    val message = Messages.ACCOUNT_DELETE_PARTIAL_PREFIX +
                        report.failedSteps().joinToString(", ")
                    val current = _uiState.value as? ProfileUiState.Success
                    _uiState.value = current?.copy(notice = message)
                        ?: ProfileUiState.Error(message)
                    onDeleted()
                }
                else -> {
                    // Hesap silinemedi — oturum açık, yeniden denenebilir.
                    val current = _uiState.value as? ProfileUiState.Success
                    _uiState.value = current?.copy(notice = Messages.ACCOUNT_DELETE_FAILED)
                        ?: ProfileUiState.Error(Messages.ACCOUNT_DELETE_FAILED)
                }
            }
        }
    }
}
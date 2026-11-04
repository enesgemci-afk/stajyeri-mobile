package com.stajyeri.android.ui.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.di.AppContainer
import com.stajyeri.android.data.repository.CvDraft
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface CvUiState {
    data object Loading : CvUiState
    data class Success(
        val fullName: String,
        val phone: String,
        val email: String,
        val city: String,
        val educationLevel: String,
        val fieldName: String,
        val schoolName: String,
        val about: String,
        val skills: List<String>,
        val experiences: List<String>,
        val notice: String? = null,
    ) : CvUiState

    data class Error(val message: String) : CvUiState
}

class CvViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<CvUiState>(CvUiState.Loading)
    val uiState: StateFlow<CvUiState> = _uiState.asStateFlow()

    private var pendingNotice: String? = null

    init {
        load()
    }

    fun load() {
        _uiState.value = CvUiState.Loading
        viewModelScope.launch {
            val cv = runCatching { container.cvRepository.getCv().getOrNull() }.getOrNull()
            val profile = runCatching {
                container.profileRepository.getProfile().getOrNull()
            }.getOrNull()
            val studentProfile = runCatching {
                container.applicationRepository.getStudentProfile().getOrNull()
            }.getOrNull()

            _uiState.value = CvUiState.Success(
                fullName = cv?.fullName ?: profile?.fullName
                    ?: container.authRepository.storedFullName.orEmpty(),
                phone = cv?.phone ?: profile?.phone.orEmpty(),
                email = cv?.email ?: container.authRepository.storedEmail.orEmpty(),
                city = cv?.city.orEmpty(),
                educationLevel = cv?.educationLevel ?: studentProfile?.educationLevel.orEmpty(),
                fieldName = cv?.fieldName ?: studentProfile?.fieldName.orEmpty(),
                schoolName = cv?.schoolName ?: studentProfile?.schoolName.orEmpty(),
                about = cv?.about.orEmpty(),
                skills = cv?.skills ?: emptyList(),
                experiences = cv?.experiences ?: emptyList(),
                notice = pendingNotice,
            )
            pendingNotice = null
        }
    }

    fun save(
        fullName: String,
        phone: String,
        email: String,
        city: String,
        educationLevel: String,
        fieldName: String,
        schoolName: String,
        about: String,
        skills: List<String>,
        experiences: List<String>,
    ) {
        viewModelScope.launch {
            container.cvRepository.saveCv(
                CvDraft(
                    fullName = fullName,
                    phone = phone,
                    email = email,
                    city = city,
                    educationLevel = educationLevel,
                    fieldName = fieldName,
                    schoolName = schoolName,
                    about = about,
                    skills = skills,
                    experiences = experiences,
                )
            ).onSuccess {
                pendingNotice = "Özgeçmişiniz kaydedildi."
                load()
            }.onFailure {
                val current = _uiState.value as? CvUiState.Success
                _uiState.value = current?.copy(notice = ErrorMapper.toUserMessage(it))
                    ?: CvUiState.Error(ErrorMapper.toUserMessage(it))
            }
        }
    }
}
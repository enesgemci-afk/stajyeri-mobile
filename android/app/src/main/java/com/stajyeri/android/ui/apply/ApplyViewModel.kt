package com.stajyeri.android.ui.apply

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.core.currentYear
import com.stajyeri.android.core.isUnderAge
import com.stajyeri.android.core.isValidPhone
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.data.repository.ApplyRequest
import com.stajyeri.android.data.repository.ApplyResult
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface ApplyUiState {
    data object Loading : ApplyUiState
    data class Ready(
        val job: JobPostDto,
        val needsStudentInfo: Boolean,
        val defaultFieldName: String?,
        val defaultEducationLevel: String?,
        val defaultFullName: String?,
        val errorMessage: String? = null,
    ) : ApplyUiState

    data object Submitting : ApplyUiState
    data class Done(val result: ApplyResult) : ApplyUiState
    data class Error(val message: String) : ApplyUiState
}

class ApplyViewModel(
    private val container: AppContainer,
    private val jobId: String,
) : ViewModel() {

    private val _uiState = MutableStateFlow<ApplyUiState>(ApplyUiState.Loading)
    val uiState: StateFlow<ApplyUiState> = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        _uiState.value = ApplyUiState.Loading
        viewModelScope.launch {
            val job = container.jobRepository.getJob(jobId).getOrNull()
            if (job == null) {
                _uiState.value = ApplyUiState.Error("İlan bulunamadı.")
                return@launch
            }

            val studentProfile = runCatching {
                container.applicationRepository.getStudentProfile().getOrNull()
            }.getOrNull()

            val profile = runCatching {
                container.profileRepository.getProfile().getOrNull()
            }.getOrNull()

            val hasStudentInfo = !studentProfile?.fieldName.isNullOrBlank() &&
                !studentProfile?.educationLevel.isNullOrBlank()

            _uiState.value = ApplyUiState.Ready(
                job = job,
                needsStudentInfo = !hasStudentInfo,
                defaultFieldName = studentProfile?.fieldName ?: job.fieldName,
                defaultEducationLevel = studentProfile?.educationLevel
                    ?: AppConstants.educationLevels.first(),
                defaultFullName = profile?.fullName ?: container.authRepository.storedFullName,
            )
        }
    }

    fun submit(
        fullName: String,
        phone: String,
        birthYearText: String,
        message: String,
        kvkkConsented: Boolean,
        guardianName: String,
        guardianPhone: String,
        guardianRelation: String,
        fieldName: String?,
        educationLevel: String?,
    ) {
        val ready = _uiState.value as? ApplyUiState.Ready ?: return

        // Doğrulamalar (API_CONTRACT.md §4.4 + §5 metinleri)
        if (fullName.trim().length < 3) {
            _uiState.value = ready.copy(errorMessage = Messages.NAME_REQUIRED)
            return
        }
        if (!isValidPhone(phone)) {
            _uiState.value = ready.copy(errorMessage = Messages.PHONE_INVALID)
            return
        }
        val birthYear = birthYearText.trim().toIntOrNull()
        if (birthYear == null || birthYear < 1900 || birthYear > currentYear()) {
            _uiState.value = ready.copy(errorMessage = Messages.BIRTH_YEAR_INVALID)
            return
        }
        if (!kvkkConsented) {
            _uiState.value = ready.copy(errorMessage = Messages.KVKK_REQUIRED)
            return
        }
        val underAge = isUnderAge(birthYear)
        if (underAge && guardianName.trim().length < 3) {
            _uiState.value = ready.copy(errorMessage = Messages.GUARDIAN_REQUIRED)
            return
        }
        if (underAge && !isValidPhone(guardianPhone)) {
            _uiState.value = ready.copy(errorMessage = Messages.GUARDIAN_PHONE_INVALID)
            return
        }

        _uiState.value = ApplyUiState.Submitting
        viewModelScope.launch {
            val request = ApplyRequest(
                jobId = jobId,
                jobFieldName = ready.job.fieldName,
                fullName = fullName.trim(),
                phone = phone.trim(),
                birthYear = birthYear,
                message = message.trim(),
                kvkkConsented = true,
                guardianName = guardianName.trim().takeIf { underAge && it.isNotBlank() },
                guardianPhone = guardianPhone.trim().takeIf { underAge && it.isNotBlank() },
                guardianRelation = guardianRelation.trim().takeIf { it.isNotBlank() },
                fieldName = fieldName,
                educationLevel = educationLevel,
            )

            container.applicationRepository.apply(request)
                .onSuccess { result -> _uiState.value = ApplyUiState.Done(result) }
                .onFailure { error ->
                    val message = ErrorMapper.toUserMessage(error)
                    _uiState.value = ApplyUiState.Ready(
                        job = ready.job,
                        needsStudentInfo = ready.needsStudentInfo,
                        defaultFieldName = ready.defaultFieldName,
                        defaultEducationLevel = ready.defaultEducationLevel,
                        defaultFullName = ready.defaultFullName,
                        errorMessage = message,
                    )
                }
        }
    }

    fun clearError() {
        val ready = _uiState.value as? ApplyUiState.Ready ?: return
        _uiState.value = ready.copy(errorMessage = null)
    }
}
package com.stajyeri.android.ui.employer

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.remote.dto.EmployerApplicationDto
import com.stajyeri.android.data.remote.dto.EmployerCompanyDto
import com.stajyeri.android.data.remote.dto.EmployerJobDto
import com.stajyeri.android.data.remote.dto.EmployerProfileDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/** İşveren panelinin sekmeleri. */
enum class EmployerTab(val label: String) {
    JOBS("İlanlar"),
    APPLICATIONS("Başvurular"),
    COMPANY("Şirket"),
}

sealed interface EmployerUiState {
    data object Loading : EmployerUiState

    data class Ready(
        val role: String? = null,
        val profile: EmployerProfileDto? = null,
        val company: EmployerCompanyDto? = null,
        val jobs: List<EmployerJobDto> = emptyList(),
        val applications: List<EmployerApplicationDto> = emptyList(),
        val notice: String? = null,
    ) : EmployerUiState

    data class Error(val message: String) : EmployerUiState
}

/**
 * İşveren Paneli ekran modeli.
 *
 * Veri kaynağı: `company_details` + `job_posts` + `applications`
 * (API_CONTRACT.md §3.5). Canlı DB'de `applications` UPDATE politikası
 * olmadığı için durum değişikliği doğrulanır ve hata dürüstçe bildirilir.
 */
class EmployerViewModel(private val container: AppContainer) : ViewModel() {

    private val _uiState = MutableStateFlow<EmployerUiState>(EmployerUiState.Loading)
    val uiState: StateFlow<EmployerUiState> = _uiState.asStateFlow()

    private var pendingNotice: String? = null

    init {
        load()
    }

    fun load() {
        _uiState.value = EmployerUiState.Loading
        viewModelScope.launch {
            val repository = container.employerRepository
            val profileResult = repository.getProfile()
            val profile = profileResult.getOrNull()
            val role = profile?.userType

            val company = repository.getCompany().getOrNull()
            val jobs = if (company != null) {
                repository.getJobs(company.id).getOrDefault(emptyList())
            } else {
                emptyList()
            }
            val applications = if (company != null) {
                repository.getApplications(company.id).getOrDefault(emptyList())
            } else {
                emptyList()
            }

            val error = profileResult.exceptionOrNull()
            if (error != null && profile == null) {
                _uiState.value = EmployerUiState.Error(ErrorMapper.toUserMessage(error))
                return@launch
            }

            _uiState.value = EmployerUiState.Ready(
                role = role,
                profile = profile,
                company = company,
                jobs = jobs,
                applications = applications,
                notice = pendingNotice,
            )
            pendingNotice = null
        }
    }

    /** Şirket profilini oluşturur veya günceller. */
    fun saveCompany(
        companyName: String,
        city: String,
        district: String,
        taxNumber: String?,
        industrialZone: String?,
        hasMasterTrainer: Boolean,
        website: String?,
    ) {
        viewModelScope.launch {
            val repository = container.employerRepository
            val current = (uiState.value as? EmployerUiState.Ready)?.company
            val result = if (current == null) {
                repository.createCompany(
                    companyName = companyName,
                    city = city,
                    district = district,
                    taxNumber = taxNumber,
                    industrialZone = industrialZone,
                    hasMasterTrainer = hasMasterTrainer,
                    website = website,
                )
            } else {
                repository.updateCompany(
                    companyId = current.id,
                    companyName = companyName,
                    city = city,
                    district = district,
                    taxNumber = taxNumber,
                    industrialZone = industrialZone,
                    hasMasterTrainer = hasMasterTrainer,
                    website = website,
                )
            }
            result.onSuccess {
                pendingNotice = Messages.EMPLOYER_COMPANY_SAVED
                load()
            }.onFailure {
                showNotice(ErrorMapper.toUserMessage(it))
            }
        }
    }

    /** İlanı siler. */
    fun deleteJob(jobId: String) {
        viewModelScope.launch {
            container.employerRepository.deleteJob(jobId)
                .onSuccess {
                    pendingNotice = Messages.EMPLOYER_JOB_DELETED
                    load()
                }
                .onFailure { showNotice(ErrorMapper.toUserMessage(it)) }
        }
    }

    /** Başvuru durumunu günceller ve sonucu doğrular. */
    fun setApplicationStatus(applicationId: String, status: String) {
        viewModelScope.launch {
            container.employerRepository.updateApplicationStatus(applicationId, status)
                .onSuccess {
                    pendingNotice = "Başvuru durumu güncellendi. Değişiklik öğrencinin paneline anında yansır."
                    load()
                }
                .onFailure { showNotice(ErrorMapper.toUserMessage(it)) }
        }
    }

    fun clearNotice() {
        _uiState.value = (_uiState.value as? EmployerUiState.Ready)?.copy(notice = null)
            ?: _uiState.value
    }

    /** Öğrenci rolüyle giriş yapılmış kullanıcılar için uyarı metni. */
    fun roleWarning(role: String?): String? = when (role) {
        AppConstants.USER_TYPE_STUDENT ->
            "Bu hesap öğrenci hesabı. İlan yönetmek için işveren hesabıyla giriş yapın."

        AppConstants.USER_TYPE_EMPLOYER -> null
        else -> null
    }

    private fun showNotice(message: String) {
        val current = _uiState.value as? EmployerUiState.Ready
        _uiState.value = current?.copy(notice = message)
            ?: EmployerUiState.Error(message)
    }
}

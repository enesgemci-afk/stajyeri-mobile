package com.stajyeri.android.ui.employer

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.core.Messages
import com.stajyeri.android.data.remote.dto.EmployerCompanyDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

/** İlan formunun düzenlenebilir alanları. */
data class EmployerJobFormState(
    val loading: Boolean = true,
    val company: EmployerCompanyDto? = null,
    val jobId: String? = null,
    val title: String = "",
    val description: String = "",
    val fieldName: String = "",
    val programType: String = AppConstants.programTypes.first().value,
    val city: String = "",
    val district: String = "",
    val quota: String = "1",
    val hasShuttle: Boolean = false,
    val hasLunch: Boolean = false,
    val wageInfo: String = "",
    val isActive: Boolean = true,
    val saving: Boolean = false,
    val notice: String? = null,
    val error: String? = null,
    val saved: Boolean = false,
) {
    val isEdit: Boolean get() = jobId != null
}

/**
 * İlan ekleme / düzenleme formu modeli.
 *
 * Alanlar web `app/ilan-ver/page.tsx` ile aynı kümede:
 * başlık, alan, program tipi, il, ilçe, kontenjan, servis, yemek, ücret, açıklama.
 */
class EmployerJobFormViewModel(
    private val container: AppContainer,
) : ViewModel() {

    private val _formState = MutableStateFlow(EmployerJobFormState())
    val formState: StateFlow<EmployerJobFormState> = _formState.asStateFlow()

    init {
        load(jobId = null)
    }

    /** Düzenleme için mevcut ilanı yükler. */
    fun load(jobId: String?) {
        viewModelScope.launch {
            val repository = container.employerRepository
            val company = repository.getCompany().getOrNull()
            if (company == null) {
                _formState.value = EmployerJobFormState(
                    loading = false,
                    error = Messages.EMPLOYER_COMPANY_REQUIRED,
                )
                return@launch
            }

            if (jobId.isNullOrBlank()) {
                _formState.value = EmployerJobFormState(
                    loading = false,
                    company = company,
                    city = company.city.orEmpty(),
                )
                return@launch
            }

            val job = repository.getJobs(company.id).getOrDefault(emptyList())
                .firstOrNull { it.id == jobId }
            if (job == null) {
                _formState.value = EmployerJobFormState(
                    loading = false,
                    company = company,
                    error = "İlan bulunamadı.",
                )
                return@launch
            }

            _formState.value = EmployerJobFormState(
                loading = false,
                company = company,
                jobId = job.id,
                title = job.title,
                description = job.description.orEmpty(),
                fieldName = job.fieldName.orEmpty(),
                programType = job.programType ?: AppConstants.programTypes.first().value,
                city = job.city.orEmpty(),
                district = job.district.orEmpty(),
                quota = job.quota?.toString() ?: "1",
                hasShuttle = job.hasShuttle == true,
                hasLunch = job.hasLunch == true,
                wageInfo = job.wageInfo.orEmpty(),
                isActive = job.isActive != false,
            )
        }
    }

    fun updateTitle(value: String) { _formState.value = _formState.value.copy(title = value) }
    fun updateDescription(value: String) { _formState.value = _formState.value.copy(description = value) }
    fun updateFieldName(value: String) { _formState.value = _formState.value.copy(fieldName = value) }
    fun updateProgramType(value: String) { _formState.value = _formState.value.copy(programType = value) }
    fun updateCity(value: String) { _formState.value = _formState.value.copy(city = value) }
    fun updateDistrict(value: String) { _formState.value = _formState.value.copy(district = value) }
    fun updateQuota(value: String) {
        _formState.value = _formState.value.copy(
            quota = value.filter { it.isDigit() }.take(3),
        )
    }
    fun updateShuttle(value: Boolean) { _formState.value = _formState.value.copy(hasShuttle = value) }
    fun updateLunch(value: Boolean) { _formState.value = _formState.value.copy(hasLunch = value) }
    fun updateWage(value: String) { _formState.value = _formState.value.copy(wageInfo = value) }
    fun updateActive(value: Boolean) { _formState.value = _formState.value.copy(isActive = value) }

    fun save() {
        val state = _formState.value
        val company = state.company
        if (company == null) {
            _formState.value = state.copy(error = Messages.EMPLOYER_COMPANY_REQUIRED)
            return
        }
        if (state.title.isBlank()) {
            _formState.value = state.copy(error = Messages.EMPLOYER_TITLE_REQUIRED)
            return
        }
        if (state.city.isBlank()) {
            _formState.value = state.copy(error = Messages.EMPLOYER_CITY_REQUIRED)
            return
        }
        if (state.district.isBlank()) {
            _formState.value = state.copy(error = Messages.EMPLOYER_DISTRICT_REQUIRED)
            return
        }

        _formState.value = state.copy(saving = true, error = null, notice = null)
        viewModelScope.launch {
            val repository = container.employerRepository
            val quota = state.quota.toIntOrNull() ?: 1
            val result = if (state.isEdit) {
                repository.updateJob(
                    jobId = state.jobId.orEmpty(),
                    title = state.title,
                    description = state.description,
                    fieldName = state.fieldName.ifBlank { null },
                    programType = state.programType,
                    city = state.city,
                    district = state.district,
                    quota = quota,
                    hasShuttle = state.hasShuttle,
                    hasLunch = state.hasLunch,
                    wageInfo = state.wageInfo,
                    active = state.isActive,
                )
            } else {
                repository.createJob(
                    companyId = company.id,
                    title = state.title,
                    description = state.description,
                    fieldName = state.fieldName.ifBlank { AppConstants.mesemFields.first() },
                    programType = state.programType,
                    city = state.city,
                    district = state.district,
                    quota = quota,
                    hasShuttle = state.hasShuttle,
                    hasLunch = state.hasLunch,
                    wageInfo = state.wageInfo,
                    active = state.isActive,
                )
            }
            result.onSuccess {
                _formState.value = _formState.value.copy(
                    saving = false,
                    saved = true,
                    notice = if (state.isEdit) Messages.EMPLOYER_JOB_UPDATED else Messages.EMPLOYER_JOB_SAVED,
                )
            }.onFailure {
                _formState.value = _formState.value.copy(
                    saving = false,
                    error = ErrorMapper.toUserMessage(it),
                )
            }
        }
    }

    fun clearError() {
        _formState.value = _formState.value.copy(error = null)
    }
}

package com.stajyeri.android.ui.staj

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.stajyeri.android.core.ErrorMapper
import com.stajyeri.android.data.remote.dto.StajEntryDto
import com.stajyeri.android.di.AppContainer
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

sealed interface StajEntriesUiState {
    data object Loading : StajEntriesUiState
    data class Success(
        val entries: List<StajEntryDto>,
        val notice: String? = null,
        val errorMessage: String? = null,
    ) : StajEntriesUiState

    data class Error(val message: String) : StajEntriesUiState
}

/**
 * Staj Defteri (staj_entries).
 * INSERT yalnızca başvuru `approved` iken çalışır; aynı güne ikinci kayıt 23505 verir.
 */
class StajEntriesViewModel(
    private val container: AppContainer,
    private val applicationId: String,
    private val studentId: String,
) : ViewModel() {

    private val _uiState = MutableStateFlow<StajEntriesUiState>(StajEntriesUiState.Loading)
    val uiState: StateFlow<StajEntriesUiState> = _uiState.asStateFlow()

    private var pendingNotice: String? = null

    init {
        load()
    }

    fun load() {
        _uiState.value = StajEntriesUiState.Loading
        viewModelScope.launch {
            container.stajEntryRepository.getEntries(applicationId)
                .onSuccess {
                    _uiState.value = StajEntriesUiState.Success(
                        entries = it,
                        notice = pendingNotice,
                    )
                    pendingNotice = null
                }
                .onFailure {
                    _uiState.value = StajEntriesUiState.Error(ErrorMapper.toUserMessage(it))
                }
        }
    }

    fun addEntry(entryDate: String, workDone: String, hours: Int?) {
        viewModelScope.launch {
            container.stajEntryRepository.addEntry(
                applicationId = applicationId,
                studentId = studentId,
                entryDate = entryDate,
                workDone = workDone,
                hours = hours,
            ).onSuccess {
                pendingNotice = "Staj defteri kaydı eklendi."
                load()
            }.onFailure { error ->
                setError(ErrorMapper.toUserMessage(error))
            }
        }
    }

    fun updateEntry(entryId: String, entryDate: String, workDone: String, hours: Int?) {
        viewModelScope.launch {
            container.stajEntryRepository.updateEntry(
                entryId = entryId,
                entryDate = entryDate,
                workDone = workDone,
                hours = hours,
            ).onSuccess {
                pendingNotice = "Staj defteri kaydı güncellendi."
                load()
            }.onFailure { error ->
                setError(ErrorMapper.toUserMessage(error))
            }
        }
    }

    fun deleteEntry(entryId: String) {
        viewModelScope.launch {
            container.stajEntryRepository.deleteEntry(entryId)
                .onSuccess {
                    pendingNotice = "Staj defteri kaydı silindi."
                    load()
                }
                .onFailure { error ->
                    setError(ErrorMapper.toUserMessage(error))
                }
        }
    }

    private fun setError(message: String) {
        val current = _uiState.value as? StajEntriesUiState.Success
        _uiState.value = current?.copy(errorMessage = message)
            ?: StajEntriesUiState.Success(entries = emptyList(), errorMessage = message)
    }

    fun clearError() {
        val current = _uiState.value as? StajEntriesUiState.Success ?: return
        _uiState.value = current.copy(errorMessage = null)
    }
}
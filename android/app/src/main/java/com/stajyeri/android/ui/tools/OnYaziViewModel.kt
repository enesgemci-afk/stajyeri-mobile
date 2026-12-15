package com.stajyeri.android.ui.tools

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class OnYaziUiState(
    val copiedId: String? = null,
)

class OnYaziViewModel : ViewModel() {

    private val _state = MutableStateFlow(OnYaziUiState())
    val state: StateFlow<OnYaziUiState> = _state.asStateFlow()

    fun markCopied(id: String) {
        _state.value = OnYaziUiState(copiedId = id)
    }

    fun clearCopied() {
        _state.value = OnYaziUiState()
    }
}

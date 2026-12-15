package com.stajyeri.android.ui.tools

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class InterviewUiState(
    val selectedField: String? = null,
)

class InterviewViewModel : ViewModel() {

    private val _state = MutableStateFlow(InterviewUiState())
    val state: StateFlow<InterviewUiState> = _state.asStateFlow()

    fun selectField(field: String?) {
        _state.value = InterviewUiState(selectedField = field)
    }
}

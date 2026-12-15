package com.stajyeri.android.ui.tools

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class BlogUiState(
    val selectedCategory: String? = null,
)

class BlogViewModel : ViewModel() {

    private val _state = MutableStateFlow(BlogUiState())
    val state: StateFlow<BlogUiState> = _state.asStateFlow()

    fun toggleCategory(category: String) {
        val current = _state.value
        _state.value = BlogUiState(
            selectedCategory = if (current.selectedCategory == category) null else category,
        )
    }

    fun clearCategory() {
        _state.value = BlogUiState()
    }
}

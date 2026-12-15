package com.stajyeri.android.ui.tools

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class PatikaUiState(
    /** 0 = tanıtım, 1 = durum, 2 = hedef + alan, 3 = patika sonucu. */
    val step: Int = 0,
    val durum: PatikaDurum? = null,
    val hedef: PatikaHedef? = null,
    val alan: String? = null,
    /** Patika özeti panoya kopyalandı mı? */
    val copied: Boolean = false,
)

class PatikaViewModel : ViewModel() {

    private val _state = MutableStateFlow(PatikaUiState())
    val state: StateFlow<PatikaUiState> = _state.asStateFlow()

    fun start() {
        _state.value = _state.value.copy(step = 1)
    }

    fun selectDurum(durum: PatikaDurum) {
        _state.value = _state.value.copy(durum = durum, step = 2)
    }

    fun selectHedef(hedef: PatikaHedef) {
        _state.value = _state.value.copy(hedef = hedef)
    }

    fun selectAlan(alan: String?) {
        _state.value = _state.value.copy(alan = alan)
    }

    fun showResult() {
        val current = _state.value
        if (current.durum == null || current.hedef == null) return
        _state.value = current.copy(step = 3)
    }

    fun back() {
        val current = _state.value
        val nextStep = when (current.step) {
            1 -> 0
            2 -> 1
            3 -> 2
            else -> 0
        }
        _state.value = current.copy(step = nextStep)
    }

    /** Patika özeti kopyalandı — buton "Kopyalandı" gösterir. */
    fun markCopied() {
        _state.value = _state.value.copy(copied = true)
    }

    fun restart() {
        // copied de sıfırlanır: yeni patikada "Kopyalandı" yazmamalı.
        _state.value = PatikaUiState()
    }
}

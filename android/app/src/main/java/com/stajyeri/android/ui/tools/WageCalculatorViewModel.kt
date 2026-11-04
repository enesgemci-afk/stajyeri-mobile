package com.stajyeri.android.ui.tools

import androidx.lifecycle.ViewModel
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.formatPercent
import com.stajyeri.android.core.formatTl
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class WageResult(
    val educationLevel: String,
    val city: String,
    val category: String,
    val ratio: Double,
    val grossMonthly: Double,
    val netMonthly: Double,
    val legalBasis: String,
)

sealed interface WageUiState {
    data object Idle : WageUiState
    data class Success(val result: WageResult) : WageUiState
    data class Error(val message: String) : WageUiState
}

/**
 * Staj Ücretleri hesaplayıcı — 3308 sayılı Kanun kapsamında asgari ücret üzerinden:
 * Çırak %30, Kalfa %50 (yaklaşık net/brüt).
 */
class WageCalculatorViewModel : ViewModel() {

    private val _uiState = kotlinx.coroutines.flow.MutableStateFlow<WageUiState>(WageUiState.Idle)
    val uiState: kotlinx.coroutines.flow.StateFlow<WageUiState> = _uiState.asStateFlow()

    fun calculate(educationLevel: String?, city: String?) {
        if (educationLevel.isNullOrBlank()) {
            _uiState.value = WageUiState.Error("Lütfen eğitim seviyeni seç.")
            return
        }

        val (category, ratio, legalBasis) = when (educationLevel) {
            "MESEM (Çırak - 9, 10, 11. Sınıf)" ->
                Triple("Çırak", AppConstants.APPRAISE_RATIO_CIRAK, "3308 sayılı Kanun — çırak ücreti")

            "MESEM (Kalfa - 12. Sınıf)" ->
                Triple("Kalfa", AppConstants.APPRAISE_RATIO_KALFA, "3308 sayılı Kanun — kalfa ücreti")

            "Meslek Lisesi (12. Sınıf Stajyeri)" ->
                Triple("Stajyer", AppConstants.APPRAISE_RATIO_CIRAK, "3308 sayılı Kanun — stajyer ücreti")

            else ->
                Triple("Stajyer (Üniversite)", AppConstants.APPRAISE_RATIO_KALFA, "Staj ücreti — yaklaşık uygulama")
        }

        _uiState.value = WageUiState.Success(
            result = WageResult(
                educationLevel = educationLevel,
                city = city ?: "Tüm Türkiye",
                category = category,
                ratio = ratio,
                grossMonthly = AppConstants.MIN_WAGE_GROSS * ratio,
                netMonthly = AppConstants.MIN_WAGE_NET * ratio,
                legalBasis = legalBasis,
            )
        )
    }

    fun clear() {
        _uiState.value = WageUiState.Idle
    }

    companion object {
        fun formatRatio(ratio: Double): String = formatPercent(ratio)
        fun formatMoney(amount: Double): String = formatTl(amount)
    }
}
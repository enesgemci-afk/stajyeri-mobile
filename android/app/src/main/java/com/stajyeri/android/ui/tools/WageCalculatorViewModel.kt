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
    /**
     * Kanuni taban var mı?
     *
     * false → 3308 kapsamı dışı (üniversite stajı): ücret kanunen zorunlu
     * değildir, işletmeyle serbestçe belirlenir. Bu durumda tutar gösterilmez.
     */
    val hasLegalMinimum: Boolean = true,
)

sealed interface WageUiState {
    data object Idle : WageUiState
    data class Success(val result: WageResult) : WageUiState
    data class Error(val message: String) : WageUiState
}

/**
 * Staj Ücretleri hesaplayıcı — 3308 sayılı Kanun kapsamında asgari ücret üzerinden:
 * Çırak %30, Kalfa %50 (yaklaşık net/brüt).
 *
 * Üniversite (MYO / Lisans) stajı 3308 kapsamı DIŞINDADIR: ücret kanunen
 * zorunlu değildir ve işletmeyle serbestçe belirlenir. Bu yüzden üniversite
 * seçilirse kanuni taban hesaplanmaz; uyarı bilgisi gösterilir.
 * (Web: /staj-ucretleri — "Üniversite stajı" bölümü.)
 */
class WageCalculatorViewModel : ViewModel() {

    private val _uiState = MutableStateFlow<WageUiState>(WageUiState.Idle)
    val uiState: StateFlow<WageUiState> = _uiState.asStateFlow()

    fun calculate(educationLevel: String?, city: String?) {
        if (educationLevel.isNullOrBlank()) {
            _uiState.value = WageUiState.Error("Lütfen eğitim seviyini seç.")
            return
        }

        // Açık eşleme: yeni bir seviye eklendiğinde "else" dalına düşmesin.
        val (category, ratio, legalBasis) = when (educationLevel) {
            "MESEM (Çırak - 9, 10, 11. Sınıf)" ->
                Triple("Çırak", AppConstants.APPRAISE_RATIO_CIRAK, "3308 sayılı Kanun — çırak ücreti")

            "MESEM (Kalfa - 12. Sınıf)" ->
                Triple("Kalfa", AppConstants.APPRAISE_RATIO_KALFA, "3308 sayılı Kanun — kalfa ücreti")

            "Meslek Lisesi (12. Sınıf Stajyeri)" ->
                Triple("Stajyer", AppConstants.APPRAISE_RATIO_CIRAK, "3308 sayılı Kanun — stajyer ücreti")

            "Üniversite / Önlisans Stajyeri" ->
                Triple(
                    "Stajyer (Üniversite)",
                    0.0,
                    "3308 kapsamı dışı — ücret kanunen zorunlu değildir, işletmeyle serbestçe belirlenir",
                )

            else ->
                Triple("Stajyer", AppConstants.APPRAISE_RATIO_CIRAK, "3308 sayılı Kanun — stajyer ücreti")
        }

        val hasLegalMinimum = ratio > 0.0

        _uiState.value = WageUiState.Success(
            result = WageResult(
                educationLevel = educationLevel,
                city = city ?: "Tüm Türkiye",
                category = category,
                ratio = ratio,
                grossMonthly = if (hasLegalMinimum) AppConstants.MIN_WAGE_GROSS * ratio else 0.0,
                netMonthly = if (hasLegalMinimum) AppConstants.MIN_WAGE_NET * ratio else 0.0,
                legalBasis = legalBasis,
                hasLegalMinimum = hasLegalMinimum,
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

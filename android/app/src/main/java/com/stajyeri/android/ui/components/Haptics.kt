package com.stajyeri.android.ui.components

import androidx.compose.ui.hapticfeedback.HapticFeedback
import androidx.compose.ui.hapticfeedback.HapticFeedbackType

/**
 * Dokunsal geri bildirim (haptic) yardımcıları.
 *
 * iOS `Haptics.swift` ile birebir aynı deneyim:
 * seçim değişimi · kopyalama · başarılı gönderim.
 *
 * Kullanım: `val haptic = LocalHapticFeedback.current` → `Haptics.selection(haptic)`.
 * Sistem ayarı dokunsal geri bildirimi kapatmışsa çağrı sessizce yok sayılır.
 */
object Haptics {

    /** Seçim değişti (çip, test seçeneği, filtre). */
    fun selection(haptic: HapticFeedback) {
        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
    }

    /** Hafif dokunuş (kopyala, favoriye ekle, buton basışı). */
    fun light(haptic: HapticFeedback) {
        haptic.performHapticFeedback(HapticFeedbackType.TextHandleMove)
    }

    /** Orta dokunuş (ana eylem, belirgin geri bildirim). */
    fun medium(haptic: HapticFeedback) {
        haptic.performHapticFeedback(HapticFeedbackType.LongPress)
    }

    /** Başarılı eylem (başvuru gönderildi, değerlendirme kaydedildi). */
    fun success(haptic: HapticFeedback) {
        haptic.performHapticFeedback(HapticFeedbackType.LongPress)
    }

    /** Uyarı (doğrulama hatası, riskli eylem). */
    fun warning(haptic: HapticFeedback) {
        haptic.performHapticFeedback(HapticFeedbackType.LongPress)
    }
}

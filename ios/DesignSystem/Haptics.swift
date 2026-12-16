//
//  Haptics.swift
//  Stajyeri
//
//  Dokunsal geri bildirim (haptic) yardımcıları.
//
//  Amaç: eylemlerin "karşılığı" fiziksel olarak hissedilir. Seçim değişimi,
//  kopyalama ve başarılı gönderim gibi mikro etkileşimler küçük dokunsal
//  ipuçlarıyla pekiştirilir. Android'deki karşılığı `Haptics.kt` (Compose
//  `LocalHapticFeedback`) — iki platform aynı anda hissedilir.
//
//  Erişilebilirlik: kullanıcı ayarlarından dokunsal geri bildirim kapatılmışsa
//  sistem bu çağrıları sessizce yok sayar.
//

import Foundation
import UIKit

enum Haptics {

    /// Seçim değişti (çip, test seçeneği, filtre).
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    /// Hafif dokunuş (kopyala, favoriye ekle, buton basışı).
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Orta dokunuş (ana eylem, belirgin geri bildirim).
    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Başarılı eylem (başvuru gönderildi, değerlendirme kaydedildi).
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    /// Uyarı (doğrulama hatası, riskli eylem).
    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
    }
}

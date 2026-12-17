//
//  FormatUtils.swift
//  Stajyeri
//
//  Ortak biçimlendirme yardımcıları — Android `TextUtil.kt` ile birebir.
//

import Foundation

/// "1.234" biçiminde Türkçe tam sayı gösterimi.
/// Web'deki `Number.toLocaleString('tr-TR')` ve Android `formatTrInt` ile aynı çıktı.
func formatTrInt(_ value: Int) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.locale = Locale(identifier: "tr_TR")
    formatter.maximumFractionDigits = 0
    formatter.minimumFractionDigits = 0
    return formatter.string(from: NSNumber(value: value)) ?? String(value)
}

/// "16 Aralık 2026" biçiminde Türkçe tarih — Android `formatDate` ile birebir.
func formatTrDate(_ date: Date?) -> String {
    guard let date else { return "-" }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "tr_TR")
    formatter.dateFormat = "d MMMM yyyy"
    return formatter.string(from: date)
}

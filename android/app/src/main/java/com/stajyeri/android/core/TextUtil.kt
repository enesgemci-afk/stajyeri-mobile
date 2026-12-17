package com.stajyeri.android.core

import java.time.Instant
import java.time.LocalDate
import java.time.OffsetDateTime
import java.time.Year
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Locale

private val turkishLocale: Locale = Locale.forLanguageTag("tr-TR")

/** Türkçe (tr-TR) küçük harfe çevirme — arama karşılaştırmaları için. */
fun String.trLower(): String = this.lowercase(turkishLocale)

/** İki metni tr-TR duyarlılığıyla, büyük/küçük harf farkını yok sayarak karşılaştırır. */
fun String.containsTr(other: String, ignoreCase: Boolean = true): Boolean {
    if (other.isBlank()) return true
    return if (ignoreCase) this.trLower().contains(other.trLower()) else this.contains(other)
}

/** ISO-8601 UTC tarih string'ini güvenli biçimde Instant'a çevirir. */
fun parseInstant(iso: String?): Instant? {
    if (iso.isNullOrBlank()) return null
    val value = iso.trim()
    return try {
        Instant.parse(value)
    } catch (e: Exception) {
        try {
            OffsetDateTime.parse(value).toInstant()
        } catch (e2: Exception) {
            try {
                LocalDate.parse(value).atStartOfDay(ZoneId.of("UTC")).toInstant()
            } catch (e3: Exception) {
                null
            }
        }
    }
}

fun currentYear(): Int = Year.now().value

private val dateFormatter: DateTimeFormatter =
    DateTimeFormatter.ofPattern("d MMMM yyyy", turkishLocale)
private val dateTimeFormatter: DateTimeFormatter =
    DateTimeFormatter.ofPattern("d MMMM yyyy HH:mm", turkishLocale)

fun formatDate(iso: String?): String {
    val instant = parseInstant(iso) ?: return "-"
    return dateFormatter.format(instant.atZone(ZoneId.systemDefault()))
}

fun formatDateTime(iso: String?): String {
    val instant = parseInstant(iso) ?: return "-"
    return dateTimeFormatter.format(instant.atZone(ZoneId.systemDefault()))
}

/** "Bugün", "Dün", "3 gün önce", "12 Ekim 2026" biçiminde göreli tarih. */
fun formatRelativeDate(iso: String?): String {
    val instant = parseInstant(iso) ?: return "-"
    val date = instant.atZone(ZoneId.systemDefault()).toLocalDate()
    val today = LocalDate.now()
    val days = java.time.temporal.ChronoUnit.DAYS.between(date, today).toInt()
    return when {
        days <= 0 -> "Bugün"
        days == 1 -> "Dün"
        days < 30 -> "$days gün önce"
        else -> dateFormatter.format(date)
    }
}

/**
 * İlan 48 saatten yeni mi?
 *
 * Kartın sağ altında turuncu "Yeni" işareti için kullanılır — öğrencinin gözü
 * en taze ilana gitsin. Web ile aynı eşik (48 saat).
 */
fun isRecentPost(iso: String?, hours: Long = 48): Boolean {
    val instant = parseInstant(iso) ?: return false
    val ageHours = java.time.Duration.between(instant, Instant.now()).toHours()
    return ageHours in 0..hours
}

/** Telefon numarasından rakamları ayırır (uzunluk kontrolü için). */
fun phoneDigits(phone: String?): String = phone?.filter { it.isDigit() }.orEmpty()
fun isValidPhone(phone: String?): Boolean = phoneDigits(phone).length >= 10

fun isValidEmail(email: String?): Boolean {
    val value = email?.trim().orEmpty()
    return value.length >= 5 && value.contains("@") && value.contains(".") &&
        !value.startsWith("@") && !value.endsWith("@") && !value.endsWith(".")
}

/** "33.030,00 TL" biçiminde Türkçe para gösterimi. */
fun formatTl(amount: Double): String {
    val formatter = java.text.NumberFormat.getNumberInstance(turkishLocale).apply {
        minimumFractionDigits = 2
        maximumFractionDigits = 2
    }
    return formatter.format(amount) + " TL"
}

/**
 * "22.104" biçiminde Türkçe tam sayı gösterimi.
 * Web'deki `Number.toLocaleString('tr-TR')` ile **birebir** aynı çıktıyı verir
 * (ondalık yok, binlik ayraç nokta).
 */
fun formatTrInt(amount: Int): String =
    java.text.NumberFormat.getIntegerInstance(turkishLocale).format(amount)

/** Yüzde gösterimi: 0.30 → "%30" */
fun formatPercent(ratio: Double): String {
    val value = Math.round(ratio * 100)
    return "%$value"
}

fun isUnderAge(birthYear: Int?, adultAge: Int = AppConstants.ADULT_AGE): Boolean {
    if (birthYear == null || birthYear <= 0) return false
    return (currentYear() - birthYear) < adultAge
}
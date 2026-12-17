package com.stajyeri.android.core

import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale

/**
 * Staj Defteri analiz motoru — **saf fonksiyon**, ağ/veritabanı bilgisi yok.
 *
 * İOS `Core/JournalAnalysis.swift` ile birebir aynı kuralları uygular.
 * Sözleşme: `shared/JOURNAL_RULES.md`.
 *
 * Amaç: öğrencinin defterini "zorunlu belge" olmaktan çıkarıp günlük
 * kullanılan bir araca dönüştürmek — eksik günü görmek, ilerlemeyi takip
 * etmek, haftalık özet almak ve okula teslim edilebilir belge üretmek.
 */

/** Defter girişi — analiz motorunun kullandığı sadeleştirilmiş kayıt. */
data class JournalDay(
    val date: LocalDate,
    val hours: Int?,
    val work: String,
)

/**
 * Defter analizi.
 *
 * @param totalDays benzersiz kayıt günü sayısı
 * @param totalHours toplam saat
 * @param weekDays bu haftadaki (pazartesi başlangıçlı) kayıt günü
 * @param weekHours bu haftadaki toplam saat
 * @param streakDays kesintisiz gün sayısı (seri)
 * @param missingDays kaydı olmayan hafta içi günler (bugün hariç)
 * @param todayPending bugünün defteri henüz yazılmadı mı
 * @param targetHours öğrencinin belirlediği hedef saat (cihazda saklanır)
 */
data class JournalAnalysis(
    val totalDays: Int = 0,
    val totalHours: Int = 0,
    val weekDays: Int = 0,
    val weekHours: Int = 0,
    val streakDays: Int = 0,
    val missingDays: List<LocalDate> = emptyList(),
    val todayPending: Boolean = false,
    val targetHours: Int? = null,
) {
    /** İlerleme oranı 0..1 — hedef varsa hedefe göre, yoksa haftaya göre. */
    val progress: Float
        get() {
            val target = targetHours
            if (target == null || target <= 0) {
                return (weekDays.toFloat() / 5f).coerceIn(0f, 1f)
            }
            return (totalHours.toFloat() / target.toFloat()).coerceIn(0f, 1f)
        }

    /** Halka etiketi: hedef varsa yüzde, yoksa "N/5". */
    val progressLabel: String
        get() {
            val target = targetHours
            if (target == null || target <= 0) return "$weekDays/5"
            return "%${(progress * 100).toInt()}"
        }

    /** Halkanın altındaki açıklama satırı. */
    val progressCaption: String
        get() {
            val target = targetHours
            if (target == null || target <= 0) return "Bu hafta $weekDays/5 gün"
            return "$totalHours / $target saat"
        }
}

/** Durum bandının rengi — iki platformda aynı anlam. */
enum class JournalStatusTone { INFO, ATTENTION, SUCCESS }

/**
 * Analiz sonucundan ekranda gösterilecek durum bandı.
 * Metinler `shared/JOURNAL_RULES.md` §2.2 ile birebir.
 */
data class JournalStatus(
    val text: String,
    val tone: JournalStatusTone,
)

object JournalAnalysisEngine {

    private val turkishLocale: Locale = Locale.forLanguageTag("tr-TR")

    /** "15.12.2026 Pazartesi" */
    private val dayFormatter: DateTimeFormatter =
        DateTimeFormatter.ofPattern("d.MM.yyyy EEEE", turkishLocale)

    /** "15 Aralık 2026" */
    private val longDateFormatter: DateTimeFormatter =
        DateTimeFormatter.ofPattern("d MMMM yyyy", turkishLocale)

    /** İki platformda da aynı: hafta içi = Pazartesi–Cuma. */
    private const val WEEKDAY_COUNT = 5

    /**
     * Defteri analiz eder.
     *
     * @param entries tüm günlük kayıtları
     * @param excusedDates izin günleri (cihazda saklanır, local-first)
     * @param today bugün (test edilebilirlik için parametre)
     * @param targetHours hedef saat (cihazda saklanır, local-first)
     */
    fun analyze(
        entries: List<JournalDay>,
        excusedDates: Set<LocalDate> = emptySet(),
        today: LocalDate = LocalDate.now(),
        targetHours: Int? = null,
    ): JournalAnalysis {
        val entryDates = entries.map { it.date }.toSet()
        val totalDays = entryDates.size
        val totalHours = entries.sumOf { it.hours ?: 0 }

        val weekStart = today.minusDays((today.dayOfWeek.value - 1).toLong())
        val weekEnd = weekStart.plusDays(6)
        val weekEntries = entries.filter { !it.date.isBefore(weekStart) && !it.date.isAfter(weekEnd) }
        val weekDays = weekEntries.map { it.date }.toSet().size
        val weekHours = weekEntries.sumOf { it.hours ?: 0 }

        val todayPending = entryDates.isNotEmpty() &&
            today.dayOfWeek.value <= WEEKDAY_COUNT &&
            !entryDates.contains(today) &&
            !excusedDates.contains(today)

        val missingDays = if (entryDates.isEmpty()) {
            emptyList()
        } else {
            val start = entryDates.minOrNull() ?: LocalDate.now()
            generateSequence(start) { it.plusDays(1) }
                .takeWhile { !it.isAfter(today.minusDays(1)) }
                .filter { it.dayOfWeek.value <= WEEKDAY_COUNT }
                .filter { !entryDates.contains(it) }
                .filter { !excusedDates.contains(it) }
                .toList()
        }

        val streak = computeStreak(entryDates, today)

        return JournalAnalysis(
            totalDays = totalDays,
            totalHours = totalHours,
            weekDays = weekDays,
            weekHours = weekHours,
            streakDays = streak,
            missingDays = missingDays,
            todayPending = todayPending,
            targetHours = targetHours,
        )
    }

    /**
     * Kesintisiz gün serisi. Bugün için kayıt varsa bugünden, yoksa dünden
     * geriye sayılır; hafta sonu atlanır (seri bozulmaz, sayıya da eklenmez).
     */
    private fun computeStreak(entryDates: Set<LocalDate>, today: LocalDate): Int {
        if (entryDates.isEmpty()) return 0
        val earliest = entryDates.minOrNull() ?: return 0
        var cursor = if (entryDates.contains(today)) today else today.minusDays(1)
        var count = 0
        var guard = 0
        while (!cursor.isBefore(earliest) && guard < MAX_STREAK_GUARD) {
            guard++
            if (cursor.dayOfWeek.value > WEEKDAY_COUNT) {
                cursor = cursor.minusDays(1)
                continue
            }
            if (!entryDates.contains(cursor)) break
            count++
            cursor = cursor.minusDays(1)
        }
        return count
    }

    /** Durum bandı — metin ve renk anlamı iki platformda birebir. */
    fun status(analysis: JournalAnalysis): JournalStatus = when {
        analysis.totalDays == 0 -> JournalStatus(
            text = "Henüz kayıt yok. İlk staj gününü yaz.",
            tone = JournalStatusTone.INFO,
        )

        analysis.todayPending -> JournalStatus(
            text = "Bugün defteri henüz yazılmadı.",
            tone = JournalStatusTone.ATTENTION,
        )

        analysis.missingDays.isNotEmpty() -> JournalStatus(
            text = "${analysis.missingDays.size} gün eksik.",
            tone = JournalStatusTone.ATTENTION,
        )

        else -> JournalStatus(
            text = "Defter güncel — bu hafta ${analysis.weekDays} gün, ${analysis.weekHours} saat.",
            tone = JournalStatusTone.SUCCESS,
        )
    }

    // ---------- Rapor üretimi ----------

    /**
     * Haftalık özet raporu — panoya kopyalanır.
     * Biçim: `shared/JOURNAL_RULES.md` §3.1.
     */
    fun weeklyReport(
        entries: List<JournalDay>,
        analysis: JournalAnalysis,
        companyName: String,
        today: LocalDate = LocalDate.now(),
    ): String {
        val weekStart = today.minusDays((today.dayOfWeek.value - 1).toLong())
        val weekEnd = weekStart.plusDays(6)
        val weekEntries = entries
            .filter { !it.date.isBefore(weekStart) && !it.date.isAfter(weekEnd) }
            .sortedBy { it.date }

        val lines = mutableListOf<String>()
        lines += "STAJ DEFTERİ — HAFTALIK ÖZET"
        lines += "İşletme: ${companyName.ifBlank { "-" }}"
        lines += "Dönem: ${weekRangeText(weekStart, weekEnd)}"
        lines += "Bu hafta: ${analysis.weekDays} gün, ${analysis.weekHours} saat"
        lines += "Toplam: ${analysis.totalDays} gün, ${analysis.totalHours} saat"
        lines += ""
        weekEntries.forEach { entry ->
            lines += entryLine(entry)
            lines += "  ${entry.work.trim()}"
        }
        return lines.joinToString("\n")
    }

    /**
     * Tam defter — okula teslim edilebilir belge.
     * Biçim: `shared/JOURNAL_RULES.md` §3.2.
     */
    fun fullReport(
        entries: List<JournalDay>,
        analysis: JournalAnalysis,
        studentName: String,
        schoolName: String?,
        companyName: String,
        jobTitle: String,
        today: LocalDate = LocalDate.now(),
    ): String {
        val sorted = entries.sortedBy { it.date }
        val first = sorted.firstOrNull()?.date

        val lines = mutableListOf<String>()
        lines += "STAJ DEFTERİ"
        lines += "Öğrenci: ${studentName.ifBlank { "-" }}"
        lines += "Okul: ${schoolName?.trim()?.takeIf { it.isNotBlank() } ?: "-"}"
        lines += "İşletme: ${companyName.ifBlank { "-" }}"
        lines += "İlan: ${jobTitle.ifBlank { "-" }}"
        lines += "Kayıt dönemi: ${first?.let { dayFormatter.format(it) } ?: "-"} – ${dayFormatter.format(today)}"
        lines += "Toplam: ${analysis.totalDays} gün, ${analysis.totalHours} saat"
        lines += ""
        sorted.forEach { entry ->
            lines += entryLine(entry)
            lines += "  ${entry.work.trim()}"
        }
        return lines.joinToString("\n")
    }

    /** "15.12.2026 Pazartesi — 8 saat" */
    private fun entryLine(entry: JournalDay): String {
        val head = dayFormatter.format(entry.date)
        val hours = entry.hours ?: return head
        return "$head — $hours saat"
    }

    /**
     * Hafta aralığı: aynı ay ise "15 – 21 Aralık 2026",
     * farklı ay ise "29 Aralık 2026 – 4 Ocak 2027".
     */
    fun weekRangeText(weekStart: LocalDate, weekEnd: LocalDate): String {
        val start = longDateFormatter.format(weekStart)
        val end = longDateFormatter.format(weekEnd)
        if (weekStart.month == weekEnd.month && weekStart.year == weekEnd.year) {
            return "${weekStart.dayOfMonth} – $end"
        }
        return "$start – $end"
    }

    /** "15 Aralık 2026" — eksik gün satırında gösterilir. */
    fun longDateText(date: LocalDate): String = longDateFormatter.format(date)

    /** "15.12.2026 Pazartesi" — eksik gün satırında gösterilir. */
    fun dayText(date: LocalDate): String = dayFormatter.format(date)

    private const val MAX_STREAK_GUARD = 400
}

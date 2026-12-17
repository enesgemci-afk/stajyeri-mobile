//
//  JournalAnalysis.swift
//  Stajyeri
//
//  Staj Defteri analiz motoru — **saf fonksiyon**, ağ/veritabanı bilgisi yok.
//  Android `core/JournalAnalysis.kt` ile birebir aynı kuralları uygular.
//  Sözleşme: `shared/JOURNAL_RULES.md`.
//
//  Amaç: öğrencinin defterini "zorunlu belge" olmaktan çıkarıp günlük
//  kullanılan bir araca dönüştürmek — eksik günü görmek, ilerlemeyi takip
//  etmek, haftalık özet almak ve okula teslim edilebilir belge üretmek.
//

import Foundation

/// Defter girişi — analiz motorunun kullandığı sadeleştirilmiş kayıt.
struct JournalDay: Equatable {
    let date: Date
    let hours: Int?
    let work: String
}

/// Defter analizi.
struct JournalAnalysis: Equatable {
    /// Benzersiz kayıt günü sayısı.
    var totalDays: Int = 0
    /// Toplam saat.
    var totalHours: Int = 0
    /// Bu haftadaki (pazartesi başlangıçlı) kayıt günü.
    var weekDays: Int = 0
    /// Bu haftadaki toplam saat.
    var weekHours: Int = 0
    /// Kesintisiz gün sayısı (seri).
    var streakDays: Int = 0
    /// Kaydı olmayan hafta içi günler (bugün hariç).
    var missingDays: [Date] = []
    /// Bugünün defteri henüz yazılmadı mı.
    var todayPending: Bool = false
    /// Öğrencinin belirlediği hedef saat (cihazda saklanır).
    var targetHours: Int? = nil

    /// İlerleme oranı 0...1 — hedef varsa hedefe göre, yoksa haftaya göre.
    var progress: Double {
        if let target = targetHours, target > 0 {
            return min(Double(totalHours) / Double(target), 1.0)
        }
        return min(Double(weekDays) / 5.0, 1.0)
    }

    /// Halka etiketi: hedef varsa yüzde, yoksa "N/5".
    var progressLabel: String {
        if let target = targetHours, target > 0 {
            return "%\(Int(progress * 100))"
        }
        return "\(weekDays)/5"
    }

    /// Halkanın altındaki açıklama satırı.
    var progressCaption: String {
        if let target = targetHours, target > 0 {
            return "\(totalHours) / \(target) saat"
        }
        return "Bu hafta \(weekDays)/5 gün"
    }
}

/// Durum bandının rengi — iki platformda aynı anlam.
enum JournalStatusTone {
    case info, attention, success
}

/// Analiz sonucundan ekranda gösterilecek durum bandı.
/// Metinler `shared/JOURNAL_RULES.md` §2.2 ile birebir.
struct JournalStatus: Equatable {
    let text: String
    let tone: JournalStatusTone
}

enum JournalAnalysisEngine {

    /// İki platformda da aynı: hafta içi = Pazartesi–Cuma.
    private static let weekdayCount = 5
    private static let maxStreakGuard = 400

    private static let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: "tr_TR")
        cal.timeZone = .current
        cal.firstWeekday = 2 // Pazartesi
        return cal
    }()

    // MARK: - Biçimlendiriciler

    /// "15.12.2026 Pazartesi"
    static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "tr_TR")
        f.timeZone = .current
        f.dateFormat = "d.MM.yyyy EEEE"
        return f
    }()

    /// "15 Aralık 2026"
    static let longDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "tr_TR")
        f.timeZone = .current
        f.dateFormat = "d MMMM yyyy"
        return f
    }()

    // MARK: - Analiz

    /// Defteri analiz eder.
    ///
    /// - Parameters:
    ///   - entries: tüm günlük kayıtları
    ///   - excusedDates: izin günleri (cihazda saklanır, local-first)
    ///   - today: bugün (test edilebilirlik için parametre)
    ///   - targetHours: hedef saat (cihazda saklanır, local-first)
    static func analyze(
        entries: [JournalDay],
        excusedDates: Set<Date> = [],
        today: Date = Date(),
        targetHours: Int? = nil
    ) -> JournalAnalysis {
        let entryDates = Set(entries.map { startOfDay($0.date) })
        let totalDays = entryDates.count
        let totalHours = entries.reduce(0) { $0 + ($1.hours ?? 0) }

        let weekStart = startOfWeek(containing: today)
        let weekEnd = addDays(6, to: weekStart)
        let weekEntries = entries.filter { entry in
            let day = startOfDay(entry.date)
            return day >= weekStart && day <= weekEnd
        }
        let weekDays = Set(weekEntries.map { startOfDay($0.date) }).count
        let weekHours = weekEntries.reduce(0) { $0 + ($1.hours ?? 0) }

        let todayStart = startOfDay(today)
        let todayPending = !entryDates.isEmpty
            && isoWeekday(todayStart) <= weekdayCount
            && !entryDates.contains(todayStart)
            && !excusedDates.contains(todayStart)

        var missingDays: [Date] = []
        if !entryDates.isEmpty, let first = entryDates.min() {
            let last = addDays(-1, to: todayStart)
            var cursor = first
            while cursor <= last {
                if isoWeekday(cursor) <= weekdayCount
                    && !entryDates.contains(cursor)
                    && !excusedDates.contains(cursor) {
                    missingDays.append(cursor)
                }
                cursor = addDays(1, to: cursor)
            }
        }

        let streak = computeStreak(entryDates: entryDates, today: todayStart)

        return JournalAnalysis(
            totalDays: totalDays,
            totalHours: totalHours,
            weekDays: weekDays,
            weekHours: weekHours,
            streakDays: streak,
            missingDays: missingDays,
            todayPending: todayPending,
            targetHours: targetHours
        )
    }

    /// Kesintisiz gün serisi. Bugün için kayıt varsa bugünden, yoksa dünden
    /// geriye sayılır; hafta sonu atlanır (seri bozulmaz, sayıya da eklenmez).
    private static func computeStreak(entryDates: Set<Date>, today: Date) -> Int {
        guard !entryDates.isEmpty, let earliest = entryDates.min() else { return 0 }
        var cursor = entryDates.contains(today) ? today : addDays(-1, to: today)
        var count = 0
        var guardCounter = 0
        while cursor >= earliest && guardCounter < maxStreakGuard {
            guardCounter += 1
            if isoWeekday(cursor) > weekdayCount {
                cursor = addDays(-1, to: cursor)
                continue
            }
            if !entryDates.contains(cursor) { break }
            count += 1
            cursor = addDays(-1, to: cursor)
        }
        return count
    }

    /// Durum bandı — metin ve renk anlamı iki platformda birebir.
    static func status(_ analysis: JournalAnalysis) -> JournalStatus {
        if analysis.totalDays == 0 {
            return JournalStatus(text: "Henüz kayıt yok. İlk staj gününü yaz.", tone: .info)
        }
        if analysis.todayPending {
            return JournalStatus(text: "Bugün defteri henüz yazılmadı.", tone: .attention)
        }
        if !analysis.missingDays.isEmpty {
            return JournalStatus(text: "\(analysis.missingDays.count) gün eksik.", tone: .attention)
        }
        return JournalStatus(
            text: "Defter güncel — bu hafta \(analysis.weekDays) gün, \(analysis.weekHours) saat.",
            tone: .success
        )
    }

    // MARK: - Rapor üretimi

    /// Haftalık özet raporu — panoya kopyalanır.
    /// Biçim: `shared/JOURNAL_RULES.md` §3.1.
    static func weeklyReport(
        entries: [JournalDay],
        analysis: JournalAnalysis,
        companyName: String,
        today: Date = Date()
    ) -> String {
        let weekStart = startOfWeek(containing: today)
        let weekEnd = addDays(6, to: weekStart)
        let weekEntries = entries
            .filter { entry in
                let day = startOfDay(entry.date)
                return day >= weekStart && day <= weekEnd
            }
            .sorted { startOfDay($0.date) < startOfDay($1.date) }

        var lines: [String] = []
        lines.append("STAJ DEFTERİ — HAFTALIK ÖZET")
        lines.append("İşletme: \(companyName.isEmpty ? "-" : companyName)")
        lines.append("Dönem: \(weekRangeText(weekStart, weekEnd))")
        lines.append("Bu hafta: \(analysis.weekDays) gün, \(analysis.weekHours) saat")
        lines.append("Toplam: \(analysis.totalDays) gün, \(analysis.totalHours) saat")
        lines.append("")
        weekEntries.forEach { entry in
            lines.append(entryLine(entry))
            lines.append("  \(entry.work.trimmingCharacters(in: .whitespacesAndNewlines))")
        }
        return lines.joined(separator: "\n")
    }

    /// Tam defter — okula teslim edilebilir belge.
    /// Biçim: `shared/JOURNAL_RULES.md` §3.2.
    static func fullReport(
        entries: [JournalDay],
        analysis: JournalAnalysis,
        studentName: String,
        schoolName: String?,
        companyName: String,
        jobTitle: String,
        today: Date = Date()
    ) -> String {
        let sorted = entries.sorted { startOfDay($0.date) < startOfDay($1.date) }
        let first = sorted.first.map { startOfDay($0.date) }

        var lines: [String] = []
        let trimmedSchool = schoolName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        lines.append("STAJ DEFTERİ")
        lines.append("Öğrenci: \(studentName.isEmpty ? "-" : studentName)")
        lines.append("Okul: \(trimmedSchool.isEmpty ? "-" : trimmedSchool)")
        lines.append("İşletme: \(companyName.isEmpty ? "-" : companyName)")
        lines.append("İlan: \(jobTitle.isEmpty ? "-" : jobTitle)")
        lines.append("Kayıt dönemi: \(first.map { dayFormatter.string(from: $0) } ?? "-") – \(dayFormatter.string(from: startOfDay(today)))")
        lines.append("Toplam: \(analysis.totalDays) gün, \(analysis.totalHours) saat")
        lines.append("")
        sorted.forEach { entry in
            lines.append(entryLine(entry))
            lines.append("  \(entry.work.trimmingCharacters(in: .whitespacesAndNewlines))")
        }
        return lines.joined(separator: "\n")
    }

    /// "15.12.2026 Pazartesi — 8 saat"
    private static func entryLine(_ entry: JournalDay) -> String {
        let head = dayFormatter.string(from: startOfDay(entry.date))
        guard let hours = entry.hours else { return head }
        return "\(head) — \(hours) saat"
    }

    /// Hafta aralığı: aynı ay ise "15 – 21 Aralık 2026",
    /// farklı ay ise "29 Aralık 2026 – 4 Ocak 2027".
    static func weekRangeText(_ weekStart: Date, _ weekEnd: Date) -> String {
        let start = longDateFormatter.string(from: weekStart)
        let end = longDateFormatter.string(from: weekEnd)
        let startComponents = calendar.dateComponents([.month, .year], from: weekStart)
        let endComponents = calendar.dateComponents([.month, .year], from: weekEnd)
        if startComponents.month == endComponents.month && startComponents.year == endComponents.year {
            let day = calendar.component(.day, from: weekStart)
            return "\(day) – \(end)"
        }
        return "\(start) – \(end)"
    }

    /// "15 Aralık 2026" — eksik gün satırında gösterilir.
    static func longDateText(_ date: Date) -> String {
        longDateFormatter.string(from: startOfDay(date))
    }

    /// "15.12.2026 Pazartesi" — eksik gün satırında gösterilir.
    static func dayText(_ date: Date) -> String {
        dayFormatter.string(from: startOfDay(date))
    }

    // MARK: - Tarih yardımcıları

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func addDays(_ count: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: count, to: date) ?? date
    }

    /// ISO gün numarası: Pazartesi = 1 ... Pazar = 7.
    static func isoWeekday(_ date: Date) -> Int {
        let weekday = calendar.component(.weekday, from: date) // 1 = Pazar ... 7 = Cumartesi
        return (weekday + 5) % 7 + 1
    }

    /// `today`'ı içeren haftanın pazartesi başlangıcı.
    static func startOfWeek(containing date: Date) -> Date {
        let day = startOfDay(date)
        return addDays(-(isoWeekday(day) - 1), to: day)
    }
}

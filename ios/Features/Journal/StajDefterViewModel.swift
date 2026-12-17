//
//  StajDefterViewModel.swift
//  Stajyeri
//
//  Staj Defteri (staj_entries) — API_CONTRACT.md §4.9.
//  ⚠️ INSERT yalnızca başvuru "approved" iken çalışır (RLS).
//
//  Bu ViewModel artık defteri bir "kayıt ekranı" değil, **kontrol merkezi**
//  olarak yönetir: eksik gün tespiti, ilerleme, haftalık özet ve teslim
//  belgesi. Analiz saf fonksiyondur (`Core/JournalAnalysis.swift`).
//  Sözleşme: `shared/JOURNAL_RULES.md`.
//

import Foundation
import Combine

@MainActor
final class StajDefterViewModel: ObservableObject {

    let application: Application

    // MARK: - Liste

    @Published private(set) var entries: [StajEntry] = []
    @Published private(set) var loadState: Loadable<[StajEntry]> = .idle

    // MARK: - Form

    @Published var showEditor = false
    @Published var editingEntry: StajEntry?
    @Published var entryDate = Date()
    @Published var workDone = ""
    @Published var hoursText = ""

    // MARK: - Kontrol merkezi

    /// Defter analizi — eksik gün, ilerleme, seri.
    @Published private(set) var analysis: JournalAnalysis = JournalAnalysis()
    /// Hedef saat alanı (cihazda saklanır — local-first).
    @Published var targetInput: String = ""
    /// Geçici bilgi (kopyalandı gibi).
    @Published var toastMessage: String?

    // MARK: - Durum

    @Published var isSaving = false
    @Published var message: String?

    private let service = StajEntryService()
    private let preferences = JournalPreferences.shared

    init(application: Application) {
        self.application = application
        self.targetInput = JournalPreferences.shared.targetHours(scope: application.id)?.description ?? ""
    }

    var canAddEntry: Bool { application.isApproved }

    var totalHours: Int {
        entries.compactMap(\.hours).reduce(0, +)
    }

    /// Cihaz ayarlarının kapsamı — her başvuru (staj) kendi hedefini tutar.
    private var scope: String { application.id }

    // MARK: - Yükleme

    func loadIfNeeded() async {
        if case .idle = loadState {
            await load()
        }
    }

    func load() async {
        loadState = .loading

        guard let studentId = SessionManager.shared.studentProfileId else {
            entries = []
            loadState = .loaded([])
            refreshAnalysis()
            return
        }

        do {
            let list = try await service.fetchEntries(applicationId: application.id,
                                                      studentId: studentId)
            entries = list
            loadState = .loaded(list)
            refreshAnalysis()
        } catch {
            loadState = .failed(JobListViewModel.message(for: error))
        }
    }

    // MARK: - Form yönetimi

    func openNew() {
        editingEntry = nil
        entryDate = Date()
        workDone = ""
        hoursText = ""
        showEditor = true
    }

    /// Belirli bir güne yaz (eksik gün satırına dokunma / "Bu günü yaz").
    func openNew(on date: Date) {
        editingEntry = nil
        entryDate = date
        workDone = ""
        hoursText = ""
        showEditor = true
    }

    func openEdit(_ entry: StajEntry) {
        editingEntry = entry
        entryDate = entry.date ?? Date()
        workDone = entry.workDone ?? ""
        hoursText = entry.hours.map { String($0) } ?? ""
        showEditor = true
    }

    // MARK: - Kaydet

    func save() async {
        message = nil

        guard let studentId = SessionManager.shared.studentProfileId else {
            message = ErrorTexts.loginRequired
            return
        }
        guard canAddEntry else {
            message = "Staj defterine yalnızca onaylı (Olumlu) başvurular için kayıt ekleyebilirsin."
            return
        }

        let trimmedWork = workDone.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedWork.isEmpty else {
            message = "Yapılan iş alanını doldurun."
            return
        }

        var hours: Int? = nil
        let trimmedHours = hoursText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedHours.isEmpty {
            guard let value = Int(trimmedHours), value >= 0, value <= 24 else {
                message = "Saat bilgisi 0 ile 24 arasında olmalıdır."
                return
            }
            hours = value
        }

        isSaving = true
        defer { isSaving = false }

        let dateString = StajEntry.dateFormatter.string(from: entryDate)

        do {
            if let editing = editingEntry {
                try await service.updateEntry(id: editing.id,
                                              entryDate: dateString,
                                              workDone: trimmedWork,
                                              hours: hours)
                message = "Kayıt güncellendi."
            } else {
                _ = try await service.createEntry(applicationId: application.id,
                                                  studentId: studentId,
                                                  entryDate: dateString,
                                                  workDone: trimmedWork,
                                                  hours: hours)
                message = "Gün eklendi."
            }
            showEditor = false
            await load()
        } catch {
            message = JobListViewModel.message(for: error)
        }
    }

    // MARK: - Sil

    func delete(_ entry: StajEntry) async {
        do {
            try await service.deleteEntry(id: entry.id)
            await load()
        } catch {
            message = JobListViewModel.message(for: error)
        }
    }

    // MARK: - Cihaz ayarları (local-first)

    /// Hedef saati kaydeder (nil → hedefi siler).
    func setTargetHours(_ hours: Int?) {
        let value = hours.map { min(max($0, JournalPreferences.minTargetHours), JournalPreferences.maxTargetHours) }
        preferences.setTargetHours(value, scope: scope)
        refreshAnalysis()
    }

    /// Eksik günü izin günü olarak işaretler / işareti kaldırır.
    func toggleExcused(_ date: Date) {
        let key = StajEntry.dateFormatter.string(from: date)
        let current = preferences.excusedDates(scope: scope)
        let isExcused = current.contains(key)
        preferences.setExcused(!isExcused, date: key, scope: scope)
        refreshAnalysis()
    }

    // MARK: - Raporlar

    /// Haftalık özet — panoya kopyalanır.
    func buildWeeklyReport() -> String {
        JournalAnalysisEngine.weeklyReport(
            entries: journalDays,
            analysis: analysis,
            companyName: application.jobPosts?.companyName ?? ""
        )
    }

    /// Tam defter — okula teslim edilebilir belge.
    func buildFullReport() -> String {
        JournalAnalysisEngine.fullReport(
            entries: journalDays,
            analysis: analysis,
            studentName: SessionManager.shared.profile?.fullName ?? "",
            schoolName: SessionManager.shared.studentProfile?.schoolName,
            companyName: application.jobPosts?.companyName ?? "",
            jobTitle: application.jobPosts?.title ?? ""
        )
    }

    // MARK: - Dahili

    private var journalDays: [JournalDay] {
        entries.compactMap { entry in
            guard let date = entry.date else { return nil }
            return JournalDay(date: date, hours: entry.hours, work: entry.workDone ?? "")
        }
    }

    private func refreshAnalysis() {
        let excused = Set(preferences.excusedDates(scope: scope).compactMap { key -> Date? in
            StajEntry.dateFormatter.date(from: key)
        })
        analysis = JournalAnalysisEngine.analyze(
            entries: journalDays,
            excusedDates: excused,
            today: Date(),
            targetHours: preferences.targetHours(scope: scope)
        )
    }
}

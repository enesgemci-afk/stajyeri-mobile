//
//  StajDefterViewModel.swift
//  Stajyeri
//
//  Staj Defteri (staj_entries) — API_CONTRACT.md §4.9.
//  ⚠️ INSERT yalnızca başvuru "approved" iken çalışır (RLS).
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

    // MARK: - Durum

    @Published var isSaving = false
    @Published var message: String?

    private let service = StajEntryService()

    init(application: Application) {
        self.application = application
    }

    var canAddEntry: Bool { application.isApproved }

    var totalHours: Int {
        entries.compactMap(\.hours).reduce(0, +)
    }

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
            return
        }

        do {
            let list = try await service.fetchEntries(applicationId: application.id,
                                                      studentId: studentId)
            entries = list
            loadState = .loaded(list)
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
}
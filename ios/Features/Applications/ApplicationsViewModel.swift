//
//  ApplicationsViewModel.swift
//  Stajyeri
//
//  Başvurularım — API_CONTRACT.md §4.5.
//

import Foundation
import Combine

@MainActor
final class ApplicationsViewModel: ObservableObject {

    @Published private(set) var applications: [Application] = []
    @Published private(set) var loadState: Loadable<[Application]> = .idle

    private let applicationService = ApplicationService()

    func loadIfNeeded() async {
        if case .idle = loadState {
            await load()
        }
    }

    func load() async {
        loadState = .loading

        guard let studentId = SessionManager.shared.studentProfileId else {
            applications = []
            loadState = .loaded([])
            return
        }

        do {
            let list = try await applicationService.fetchApplications(studentId: studentId)
            applications = list
            loadState = .loaded(list)
        } catch {
            loadState = .failed(JobListViewModel.message(for: error))
        }
    }
}
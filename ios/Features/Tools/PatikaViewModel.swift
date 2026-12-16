//
//  PatikaViewModel.swift
//  Stajyeri
//
//  Staj Patikası akış durumu ve paylaşım metni.
//

import Foundation
import Combine
import UIKit

enum PatikaFlowStep: Int, Equatable {
    case introduction = 0
    case status = 1
    case goal = 2
    case result = 3
}

@MainActor
final class PatikaViewModel: ObservableObject {

    @Published var step: PatikaFlowStep = .introduction
    @Published var selectedStatus: PatikaStatusID?
    @Published var selectedGoal: PatikaGoalID?
    @Published var selectedField = ""
    @Published private(set) var copiedSummary = false

    /// "Kopyalandı" geri bildirimini sıfırlayan görev.
    /// Yeni kopyalama yapıldığında iptal edilir; aksi halde eski görev
    /// yeni kopyayı erken sıfırlar.
    private var copyResetTask: Task<Void, Never>?

    var result: PatikaResult? {
        guard let selectedStatus, let selectedGoal else { return nil }
        return buildPatika(durum: selectedStatus, hedef: selectedGoal)
    }

    var summary: String {
        guard let result else { return "" }
        return buildPatikaSummary(
            durumLabel: result.status.label,
            hedefLabel: result.goal.label,
            stageTitles: result.stages.map(\.title)
        )
    }

    var whatsappURL: URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "wa.me"
        components.path = "/"
        components.queryItems = [URLQueryItem(name: "text", value: summary)]
        return components.url
    }

    func chooseStatus(_ status: PatikaStatusID) {
        selectedStatus = status
        step = .goal
    }

    func chooseGoal(_ goal: PatikaGoalID) {
        selectedGoal = goal
    }

    func showResult() {
        guard selectedStatus != nil, selectedGoal != nil else { return }
        step = .result
    }

    func goBack() {
        switch step {
        case .introduction:
            break
        case .status:
            step = .introduction
        case .goal:
            step = .status
        case .result:
            step = .goal
        }
    }

    func restart() {
        copyResetTask?.cancel()
        copyResetTask = nil
        selectedStatus = nil
        selectedGoal = nil
        selectedField = ""
        copiedSummary = false
        step = .introduction
    }

    func copySummary() {
        let text = summary
        guard !text.isEmpty else { return }

        UIPasteboard.general.string = text
        copiedSummary = true

        // Dokunsal geri bildirim — kopyalandı (Android ile aynı)
        Haptics.light()

        // Önceki geri bildirim görevi iptal edilir — yeni kopyayı erken sıfırlamasın.
        copyResetTask?.cancel()
        copyResetTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            self?.copiedSummary = false
        }
    }
}

//
//  ImepSimulatorViewModel.swift
//  Stajyeri
//
//  3308 / İMEP Teşvik Simülatörü — girdi durumu ve danışmanlık talebi.
//

import Foundation
import SwiftUI

@MainActor
final class ImepSimulatorViewModel: ObservableObject {

    // MARK: - Girdiler

    @Published var internType: ImepInternType = .cirak
    @Published var employeeCountText: String = "10"
    @Published var inOsb: Bool = true
    @Published var extraWagePct: Int = 30

    // MARK: - Danışmanlık talebi

    @Published var leadCompanyName: String = ""
    @Published var leadContactName: String = ""
    @Published var leadPhone: String = ""
    @Published var leadSending: Bool = false
    @Published var leadSent: Bool = false
    @Published var leadError: String?

    private let service = ImepService()

    /// Çalışan sayısı — web `Math.max(1, Math.floor(Number(...) || 1))` ile birebir.
    var employeeCount: Int {
        let parsed = Int(employeeCountText.trimmingCharacters(in: .whitespaces)) ?? 1
        return max(1, parsed)
    }

    /// Hesaplanmış sonuç.
    var result: ImepSimResult {
        ImepSimulator.simulate(ImepSimInput(internType: internType,
                                            employeeCount: employeeCount,
                                            inOsb: inOsb,
                                            extraWagePct: extraWagePct))
    }

    // MARK: - Lead gönderimi

    func submitLead() {
        let name = leadContactName.trimmingCharacters(in: .whitespacesAndNewlines)
        let phone = leadPhone.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !phone.isEmpty else {
            leadError = ErrorTexts.imepLeadInvalid
            return
        }

        leadError = nil
        leadSending = true

        let company = leadCompanyName.trimmingCharacters(in: .whitespacesAndNewlines)
        let current = result
        let request = ImepService.LeadRequest(
            companyName: company.isEmpty ? nil : company,
            contactName: name,
            phone: phone,
            employeeCount: employeeCount,
            internType: internType.rawValue,
            inOsb: inOsb,
            estimatedSupport: "Aylık \(imepFormatInt(current.imepSupport)) TL/öğrenci · yıllık en fazla \(imepFormatInt(current.yearlySupportMax)) TL"
        )

        Task {
            do {
                try await service.submitLead(request)
                leadSending = false
                leadSent = true
                leadError = nil
            } catch {
                leadSending = false
                leadError = error.localizedDescription
            }
        }
    }
}

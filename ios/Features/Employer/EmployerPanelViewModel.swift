//
//  EmployerPanelViewModel.swift
//  Stajyeri
//
//  İşveren Paneli ekran modeli.
//

import Foundation
import SwiftUI

@MainActor
final class EmployerPanelViewModel: ObservableObject {

    enum Tab: String, CaseIterable, Identifiable {
        case jobs, applications, company

        var id: String { rawValue }

        var title: String {
            switch self {
            case .jobs: return "İlanlar"
            case .applications: return "Başvurular"
            case .company: return "Şirket"
            }
        }
    }

    @Published var isLoading = true
    @Published var tab: Tab = .jobs
    @Published var profile: EmployerProfile?
    @Published var company: EmployerCompany?
    @Published var jobs: [EmployerJob] = []
    @Published var applications: [EmployerApplication] = []
    @Published var notice: String?
    @Published var errorMessage: String?

    private let service = EmployerService()
    private let session = SessionManager.shared

    /// Öğrenci rolüyle giriş yapılmış kullanıcılar için uyarı.
    var roleWarning: String? {
        guard profile?.userType == "student" else { return nil }
        return "Bu hesap öğrenci hesabı. İlan yönetmek için işveren hesabıyla giriş yapın."
    }

    var pendingCount: Int {
        applications.filter { $0.status == "pending" }.count
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let userId = session.userId, !userId.isEmpty else {
            errorMessage = ErrorTexts.employerLoginRequired
            return
        }

        do {
            profile = try await service.fetchProfile(userId: userId)
            company = try await service.fetchCompany(profileId: userId)
            if let company {
                jobs = try await service.fetchJobs(companyId: company.id)
                applications = (try? await service.fetchApplications(companyId: company.id)) ?? []
            } else {
                jobs = []
                applications = []
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Şirket

    func saveCompany(companyName: String,
                     city: String,
                     district: String,
                     taxNumber: String,
                     industrialZone: String,
                     hasMasterTrainer: Bool,
                     website: String) {
        Task {
            do {
                let trimmedName = companyName.trimmingCharacters(in: .whitespacesAndNewlines)
                let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
                let trimmedDistrict = district.trimmingCharacters(in: .whitespacesAndNewlines)

                guard !trimmedName.isEmpty else {
                    notice = ErrorTexts.employerCompanyNameRequired
                    return
                }
                guard !trimmedCity.isEmpty else {
                    notice = ErrorTexts.employerCityRequired
                    return
                }
                guard !trimmedDistrict.isEmpty else {
                    notice = ErrorTexts.employerDistrictRequired
                    return
                }

                let optionalTax = taxNumber.trimmingCharacters(in: .whitespacesAndNewlines)
                let optionalZone = industrialZone.trimmingCharacters(in: .whitespacesAndNewlines)
                let optionalSite = website.trimmingCharacters(in: .whitespacesAndNewlines)

                if let current = company {
                    _ = try await service.updateCompany(
                        id: current.id,
                        request: EmployerCompanyUpdateRequest(
                            companyName: trimmedName,
                            city: trimmedCity,
                            district: trimmedDistrict,
                            taxNumber: optionalTax.isEmpty ? nil : optionalTax,
                            industrialZone: optionalZone.isEmpty ? nil : optionalZone,
                            hasMasterTrainer: hasMasterTrainer,
                            website: optionalSite.isEmpty ? nil : optionalSite
                        )
                    )
                } else {
                    guard let userId = session.userId, !userId.isEmpty else {
                        notice = ErrorTexts.employerLoginRequired
                        return
                    }
                    _ = try await service.createCompany(
                        EmployerCompanyCreateRequest(profileId: userId,
                                                    companyName: trimmedName,
                                                    city: trimmedCity,
                                                    district: trimmedDistrict,
                                                    taxNumber: optionalTax.isEmpty ? nil : optionalTax,
                                                    industrialZone: optionalZone.isEmpty ? nil : optionalZone,
                                                    hasMasterTrainer: hasMasterTrainer,
                                                    website: optionalSite.isEmpty ? nil : optionalSite)
                    )
                }
                notice = ErrorTexts.employerCompanySaved
                await load()
            } catch {
                notice = error.localizedDescription
            }
        }
    }

    // MARK: - İlanlar

    func deleteJob(_ job: EmployerJob) {
        Task {
            do {
                try await service.deleteJob(id: job.id)
                notice = ErrorTexts.employerJobDeleted
                await load()
            } catch {
                notice = error.localizedDescription
            }
        }
    }

    // MARK: - Başvurular

    func setStatus(_ application: EmployerApplication, status: String) {
        Task {
            do {
                try await service.updateApplicationStatus(id: application.id, status: status)
                notice = "Başvuru durumu güncellendi. Değişiklik öğrencinin paneline anında yansır."
                await load()
            } catch {
                notice = error.localizedDescription
            }
        }
    }

    func clearNotice() {
        notice = nil
    }
}

//
//  EmployerJobFormViewModel.swift
//  Stajyeri
//
//  İlan ekleme / düzenleme formu modeli.
//

import Foundation
import SwiftUI

@MainActor
final class EmployerJobFormViewModel: ObservableObject {

    @Published var isLoading = true
    @Published var company: EmployerCompany?
    @Published var jobId: String?
    @Published var title = ""
    @Published var description = ""
    @Published var fieldName = ""
    @Published var programType = AppConstants.programTypes.first?.value ?? "MESEM_4_1"
    @Published var city = ""
    @Published var district = ""
    @Published var quota = "1"
    @Published var hasShuttle = false
    @Published var hasLunch = false
    @Published var wageInfo = ""
    @Published var isActive = true
    @Published var isSaving = false
    @Published var notice: String?
    @Published var errorMessage: String?
    @Published var didSave = false

    private let service = EmployerService()
    private let session = SessionManager.shared

    var isEdit: Bool { jobId != nil }

    func load(jobId: String?) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let userId = session.userId, !userId.isEmpty else {
            errorMessage = ErrorTexts.employerLoginRequired
            return
        }

        guard let company = try? await service.fetchCompany(profileId: userId) else {
            errorMessage = ErrorTexts.employerCompanyRequired
            return
        }
        self.company = company

        guard let jobId, !jobId.isEmpty else {
            city = company.city ?? ""
            return
        }

        guard let job = try? await service.fetchJobs(companyId: company.id).first(where: { $0.id == jobId }) else {
            errorMessage = "İlan bulunamadı."
            return
        }

        self.jobId = job.id
        title = job.title
        description = job.description ?? ""
        fieldName = job.fieldName ?? ""
        programType = job.programType ?? self.programType
        city = job.city ?? ""
        district = job.district ?? ""
        quota = job.quota.map(String.init) ?? "1"
        hasShuttle = job.hasShuttle == true
        hasLunch = job.hasLunch == true
        wageInfo = job.wageInfo ?? ""
        isActive = job.isActive != false
    }

    func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDistrict = district.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let company else {
            errorMessage = ErrorTexts.employerCompanyRequired
            return
        }
        guard !trimmedTitle.isEmpty else {
            errorMessage = ErrorTexts.employerTitleRequired
            return
        }
        guard !trimmedCity.isEmpty else {
            errorMessage = ErrorTexts.employerCityRequired
            return
        }
        guard !trimmedDistrict.isEmpty else {
            errorMessage = ErrorTexts.employerDistrictRequired
            return
        }

        isSaving = true
        errorMessage = nil
        let trimmedWage = wageInfo.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedField = fieldName.trimmingCharacters(in: .whitespacesAndNewlines)
        let quotaValue = Int(quota) ?? 1

        Task {
            do {
                if let jobId, isEdit {
                    _ = try await service.updateJob(
                        id: jobId,
                        request: EmployerJobUpdateRequest(
                            title: trimmedTitle,
                            description: description,
                            fieldName: resolvedField.isEmpty ? nil : resolvedField,
                            programType: programType,
                            city: trimmedCity,
                            district: trimmedDistrict,
                            quota: quotaValue,
                            hasShuttle: hasShuttle,
                            hasLunch: hasLunch,
                            wageInfo: trimmedWage.isEmpty ? nil : trimmedWage,
                            isActive: isActive
                        )
                    )
                    notice = ErrorTexts.employerJobUpdated
                } else {
                    _ = try await service.createJob(
                        EmployerJobCreateRequest(
                            companyId: company.id,
                            title: trimmedTitle,
                            description: description,
                            fieldName: resolvedField.isEmpty
                                ? (AppConstants.mesemFields.first ?? "Bilişim Teknolojileri")
                                : resolvedField,
                            programType: programType,
                            city: trimmedCity,
                            district: trimmedDistrict,
                            quota: quotaValue,
                            hasShuttle: hasShuttle,
                            hasLunch: hasLunch,
                            wageInfo: trimmedWage.isEmpty ? nil : trimmedWage,
                            isActive: isActive
                        )
                    )
                    notice = ErrorTexts.employerJobSaved
                }
                isSaving = false
                didSave = true
            } catch {
                isSaving = false
                errorMessage = error.localizedDescription
            }
        }
    }
}

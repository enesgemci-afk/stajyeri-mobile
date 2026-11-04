//
//  StajEntryService.swift
//  Stajyeri
//
//  Staj Defteri — `staj_entries` tablosu (API_CONTRACT.md §2, §4.9).
//  ⚠️ UNIQUE (application_id, entry_date) → aynı güne ikinci kayıt 23505.
//  ⚠️ INSERT yalnızca başvuru status = 'approved' iken mümkündür (RLS).
//  ⚠️ RLS §8: sorgular her zaman kendi student_id'siyle filtrelenir.
//

import Foundation

final class StajEntryService {

    private let client = SupabaseClient.shared

    // MARK: - Listeleme

    /// GET /rest/v1/staj_entries?student_id=eq.<id>&application_id=eq.<id>&order=entry_date.desc
    func fetchEntries(applicationId: String, studentId: String) async throws -> [StajEntry] {
        let query = [
            URLQueryItem(name: "student_id", value: "eq.\(studentId)"),
            URLQueryItem(name: "application_id", value: "eq.\(applicationId)"),
            URLQueryItem(name: "order", value: "entry_date.desc"),
            URLQueryItem(name: "select", value: "*")
        ]
        return try await client.fetch([StajEntry].self, .table("staj_entries", query: query))
    }

    // MARK: - Yeni gün ekle

    /// POST /rest/v1/staj_entries
    func createEntry(applicationId: String,
                     studentId: String,
                     entryDate: String,
                     workDone: String,
                     hours: Int?) async throws -> StajEntry {
        let trimmedWork = workDone.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedWork.isEmpty else {
            throw AppError.unknown("Yapılan iş alanını doldurun.")
        }

        let body = StajEntryCreateRequest(applicationId: applicationId,
                                          studentId: studentId,
                                          entryDate: entryDate,
                                          workDone: trimmedWork,
                                          hours: hours)
        do {
            let created = try await client.fetch([StajEntry].self,
                                                 APIEndpoint.table("staj_entries",
                                                                   method: .post,
                                                                   body: body,
                                                                   preferRepresentation: true))
            if let first = created.first {
                return first
            }
            throw AppError.unknown(ErrorTexts.general)
        } catch let error as AppError {
            if error.sqlState == "23505" {
                throw AppError.unknown("Bu tarih için zaten bir kayıt var. Mevcut kaydı düzenleyebilirsiniz.")
            }
            if error.sqlState == "42501" {
                throw AppError.unknown("Staj defterine yalnızca onaylı (Olumlu) başvurular için kayıt ekleyebilirsin.")
            }
            throw AppError.unknown(error.localizedDescription)
        }
    }

    // MARK: - Düzenle

    /// PATCH /rest/v1/staj_entries?id=eq.<id>
    func updateEntry(id: String,
                     entryDate: String?,
                     workDone: String?,
                     hours: Int?) async throws {
        let trimmedWork = workDone?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let trimmedWork, trimmedWork.isEmpty {
            throw AppError.unknown("Yapılan iş alanını doldurun.")
        }

        let body = StajEntryUpdateRequest(entryDate: entryDate,
                                          workDone: trimmedWork,
                                          hours: hours)
        do {
            _ = try await client.perform(
                APIEndpoint.table("staj_entries",
                                  method: .patch,
                                  query: [URLQueryItem(name: "id", value: "eq.\(id)")],
                                  body: body,
                                  preferRepresentation: true)
            )
        } catch let error as AppError {
            if error.sqlState == "23505" {
                throw AppError.unknown("Bu tarih için zaten bir kayıt var. Farklı bir gün seçin.")
            }
            throw AppError.unknown(error.localizedDescription)
        }
    }

    // MARK: - Sil

    /// DELETE /rest/v1/staj_entries?id=eq.<id>
    func deleteEntry(id: String) async throws {
        _ = try await client.perform(
            APIEndpoint.table("staj_entries",
                              method: .delete,
                              query: [URLQueryItem(name: "id", value: "eq.\(id)")])
        )
    }
}
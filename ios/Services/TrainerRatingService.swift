//
//  TrainerRatingService.swift
//  Stajyeri
//
//  Staj Kalite Puanı — `trainer_ratings` tablosu (API_CONTRACT.md §2, §4.10).
//  ⚠️ application_id UNIQUE → ikinci değerlendirme 23505.
//  ⚠️ INSERT yalnızca başvuru status='approved' iken mümkündür (RLS).
//  ⚠️ RLS §8: sorgular her zaman kendi verisiyle filtrelenir.
//

import Foundation

final class TrainerRatingService {

    private let client = SupabaseClient.shared

    /// Yalnızca SAYISAL boyutlar seçilir — yorum ve isimler toplanmaz (gizlilik).
    private static let dimensionsSelect = "id,company_id,safety,education_quality,respect,wage_order,would_recommend"

    // MARK: - Boyut dökümü

    /// GET /rest/v1/trainer_ratings?company_id=eq.<id>&select=<boyutlar>
    /// ⚠️ Bu uç anon'a kapalıdır; üye oturumu ile çağrılmalıdır.
    func fetchCompanyRatings(companyId: String) async throws -> [TrainerRating] {
        let query = [
            URLQueryItem(name: "company_id", value: "eq.\(companyId)"),
            URLQueryItem(name: "select", value: Self.dimensionsSelect)
        ]
        return try await client.fetch([TrainerRating].self, .table("trainer_ratings", query: query))
    }

    // MARK: - Kendi değerlendirmesi

    /// GET /rest/v1/trainer_ratings?application_id=eq.<id>&select=*
    func fetchMyRating(applicationId: String) async throws -> TrainerRating? {
        let query = [
            URLQueryItem(name: "application_id", value: "eq.\(applicationId)"),
            URLQueryItem(name: "select", value: "*")
        ]
        let rows = try await client.fetch([TrainerRating].self, .table("trainer_ratings", query: query))
        return rows.first
    }

    // MARK: - Kaydet

    /// POST /rest/v1/trainer_ratings
    func createRating(_ request: TrainerRatingCreateRequest) async throws -> TrainerRating {
        do {
            let created = try await client.fetch([TrainerRating].self,
                                                 APIEndpoint.table("trainer_ratings",
                                                                   method: .post,
                                                                   body: request,
                                                                   preferRepresentation: true))
            if let first = created.first {
                return first
            }
            throw AppError.unknown(ErrorTexts.general)
        } catch let error as AppError {
            if error.sqlState == "23505" {
                throw AppError.unknown("Bu staj için zaten bir değerlendirme yaptın.")
            }
            if error.sqlState == "42501" {
                throw AppError.unknown("Değerlendirme yapabilmek için stajının onaylanmış (Olumlu) olması gerekir.")
            }
            throw AppError.unknown(error.localizedDescription)
        }
    }
}

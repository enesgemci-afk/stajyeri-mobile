//
//  ImepService.swift
//  Stajyeri
//
//  3308 / İMEP Teşvik Simülatörü — danışmanlık talebi (lead) gönderimi.
//
//  Web karşılığı: `app/tesvik-simulasyon/page.tsx` → `simulator_leads` insert.
//
//  ⚠️ Canlı veritabanı gerçeği (2026-12-16): `simulator_leads` tablosunda
//  INSERT politikası yalnızca işveren tipindeki `authenticated` rollere açık.
//  Öğrenci oturumuyla (ve anon ile) yazma denemesi **42501** ile reddedilir.
//  Mobil bu durumda hata mesajını gizlemez; kullanıcıya durumu açıkça söyler ve
//  web formuna yönlendirir. Sözleşme: `shared/API_CONTRACT.md` §3.4.
//

import Foundation

final class ImepService {

    private let client = SupabaseClient.shared

    /// Danışmanlık talebi gövdesi — web `simulator_leads` insert ile birebir.
    struct LeadRequest: Encodable {
        let companyName: String?
        let contactName: String
        let phone: String
        let employeeCount: Int?
        let internType: String?
        let inOsb: Bool
        let estimatedSupport: String?
    }

    /// Lead'i kaydeder. Yetki hatasında `AppError.unknown` + kullanıcı metni.
    func submitLead(_ request: LeadRequest) async throws {
        do {
            _ = try await client.perform(
                APIEndpoint.table("simulator_leads",
                                  method: .post,
                                  body: request,
                                  preferRepresentation: true)
            )
        } catch let error as AppError {
            let raw = (error.errorDescription ?? "").lowercased()
            let isPolicyError = error.sqlState == "42501"
                || raw.contains("row-level security")
                || raw.contains("permission denied")
            if isPolicyError {
                throw AppError.unknown(ErrorTexts.imepLeadForbidden)
            }
            throw error
        }
    }
}

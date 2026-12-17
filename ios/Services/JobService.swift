//
//  JobService.swift
//  Stajyeri
//
//  `job_posts` sorguları, benzer ilanlar ve güven skoru RPC'si.
//  API_CONTRACT.md §4.1, §4.2, §3.
//

import Foundation

final class JobService {

    private let client = SupabaseClient.shared

    /// Liste sorgusu (API_CONTRACT.md §4.1) — web ile birebir.
    /// has_master_trainer liste satırlarındaki TrustBadge rozeti için eklenmiştir.
    static let listSelect = "id,title,field_name,program_type,city,district,quota,has_lunch,has_shuttle,wage_info,created_at,company_details(company_name,has_master_trainer,logo_url,logo_color)"

    /// Detay sorgusu (API_CONTRACT.md §4.2).
    static let detailSelect = "*,company_details(company_name,has_master_trainer,logo_url,logo_color)"

    /// Başvuru sayısı için `applications` select'i — **yalnızca** `job_id`.
    /// Gizlilik: telefon / mesaj / doğum yılı hiçbir zaman okunmaz.
    static let applicationJobIdSelect = "job_id"

    // MARK: - İlanlar

    /// GET /rest/v1/job_posts?is_active=eq.true&...&order=created_at.desc
    /// Filtreleme istemci tarafında yapılır (§4.1).
    func fetchJobs() async throws -> [JobPost] {
        let query = [
            URLQueryItem(name: "is_active", value: "eq.true"),
            URLQueryItem(name: "select", value: Self.listSelect),
            URLQueryItem(name: "order", value: "created_at.desc")
        ]
        return try await client.fetch([JobPost].self, .table("job_posts", query: query))
    }

    /// GET /rest/v1/job_posts?id=eq.<id> (detay)
    func fetchJob(id: String) async throws -> JobPost? {
        let query = [
            URLQueryItem(name: "id", value: "eq.\(id)"),
            URLQueryItem(name: "select", value: Self.detailSelect),
            URLQueryItem(name: "limit", value: "1")
        ]
        let jobs = try await client.fetch([JobPost].self, .table("job_posts", query: query))
        return jobs.first
    }

    /// Benzer ilanlar (§4.2): aynı `field_name`, yoksa aynı `city`,
    /// `neq id`, `limit 6` → ilk 3'ü.
    func fetchSimilarJobs(to job: JobPost) async throws -> [JobPost] {
        let base = [
            URLQueryItem(name: "is_active", value: "eq.true"),
            URLQueryItem(name: "id", value: "neq.\(job.id)"),
            URLQueryItem(name: "select", value: Self.listSelect),
            URLQueryItem(name: "order", value: "created_at.desc"),
            URLQueryItem(name: "limit", value: "6")
        ]

        if let fieldName = job.fieldName, !fieldName.isEmpty {
            var query = base
            query.insert(URLQueryItem(name: "field_name", value: "eq.\(fieldName)"), at: 1)
            let sameField = try await client.fetch([JobPost].self, .table("job_posts", query: query))
            if !sameField.isEmpty {
                return Array(sameField.prefix(3))
            }
        }

        if let city = job.city, !city.isEmpty {
            var query = base
            query.insert(URLQueryItem(name: "city", value: "eq.\(city)"), at: 1)
            let sameCity = try await client.fetch([JobPost].self, .table("job_posts", query: query))
            return Array(sameCity.prefix(3))
        }

        return []
    }

    /// Son N günün ilanları (§4.6 — iş uyarısı eşleşmeleri).
    func fetchRecentJobs(lastDays: Int,
                         fieldName: String? = nil,
                         city: String? = nil,
                         limit: Int = 9) async throws -> [JobPost] {
        let since = Calendar.current.date(byAdding: .day, value: -lastDays, to: Date()) ?? Date()
        var query = [
            URLQueryItem(name: "is_active", value: "eq.true"),
            URLQueryItem(name: "created_at", value: "gte.\(ISO8601DateFormatter.apiFractional.string(from: since))"),
            URLQueryItem(name: "select", value: Self.listSelect),
            URLQueryItem(name: "order", value: "created_at.desc"),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let fieldName, !fieldName.isEmpty {
            query.append(URLQueryItem(name: "field_name", value: "eq.\(fieldName)"))
        }
        if let city, !city.isEmpty {
            query.append(URLQueryItem(name: "city", value: "eq.\(city)"))
        }
        return try await client.fetch([JobPost].self, .table("job_posts", query: query))
    }

    // MARK: - Başvuru sayısı (kart sosyal kanıtı)

    /// Gerçek başvuru sayısı (API_CONTRACT §4.1.1).
    ///
    /// Kartlardaki sosyal kanıt **gerçek** veridir: `applications` tablosundan
    /// yalnızca `job_id` kolonu okunur (telefon/mesaj/doğum yılı asla seçilmez).
    /// Görünen ilanların id'leri tek toplu istekte gönderilir.
    ///
    /// Hata veya boş yanıt → boş harita (kart sayı satırı gösterilmez).
    func fetchApplicantCounts(jobIds: [String]) async throws -> [String: Int] {
        guard !jobIds.isEmpty else { return [:] }
        let list = jobIds.joined(separator: ",")
        let query = [
            URLQueryItem(name: "select", value: Self.applicationJobIdSelect),
            URLQueryItem(name: "job_id", value: "in.(\(list))")
        ]
        let rows = try await client.fetch([ApplicationJobId].self,
                                         .table("applications", query: query))
        var result: [String: Int] = [:]
        for row in rows {
            guard let jobId = row.jobId, !jobId.isEmpty else { continue }
            result[jobId, default: 0] += 1
        }
        return result
    }

    // MARK: - Güven skoru

    /// POST /rest/v1/rpc/get_company_trust_scores { p_company_id }
    func fetchTrustScores(companyId: String) async throws -> [TrustScore] {
        let body = TrustScoreArgs(pCompanyId: companyId)
        return try await client.fetch([TrustScore].self, .rpc("get_company_trust_scores", body: body))
    }

    // MARK: - Yanıt hızı (§3 — ilan detayı rozeti)

    /// POST /rest/v1/rpc/get_company_response_time { p_company_id }
    /// Şema proje göre değişebildiği için yanıt esnek çözülür (TrustScore).
    func fetchCompanyResponseTime(companyId: String) async throws -> [CompanyResponseTime] {
        let body = TrustScoreArgs(pCompanyId: companyId)
        return try await client.fetch([CompanyResponseTime].self, .rpc("get_company_response_time", body: body))
    }
}

/// RPC argümanı → JSON: { "p_company_id": "..." }
private struct TrustScoreArgs: Encodable {
    let pCompanyId: String
}
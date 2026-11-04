//
//  APIEndpoint.swift
//  Stajyeri
//
//  Supabase (GoTrue / PostgREST / Storage) uçlarını tanımlar.
//

import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case patch = "PATCH"
    case put = "PUT"
    case delete = "DELETE"
    case head = "HEAD"
}

/// Tek bir API isteğinin tanımı. İstek `SupabaseClient` tarafından gönderilir.
struct APIEndpoint {

    /// Base URL'e göreli yol, ör. "/rest/v1/job_posts" veya "/auth/v1/token"
    var path: String

    var method: HTTPMethod = .get

    /// Sorgu parametreleri (PostgREST filtreleri vb.)
    var query: [URLQueryItem] = []

    /// JSON gövde (Codable). `rawBody` verilmişse yok sayılır.
    var body: (any Encodable)? = nil

    /// Ham gövde (ör. storage'a dosya yükleme).
    var rawBody: Data? = nil

    /// Authorization başlığı: true ise erişim token'ı, false ise anon key kullanılır.
    var authorized: Bool = true

    /// Yazma isteklerinde "Prefer: return=representation" gönderilir.
    var preferRepresentation: Bool = false

    /// PostgREST `count=exact` ile satır sayımı (HEAD istekleri için).
    var preferCountExact: Bool = false

    /// Storage isteklerinde Accept-Profile gönderilmez.
    var includeProfileHeader: Bool = true

    /// Ek başlıklar (ör. Content-Type).
    var headers: [String: String] = [:]

    // MARK: - Kısayollar

    /// PostgREST tablo sorgusu.
    static func table(_ name: String,
                      method: HTTPMethod = .get,
                      query: [URLQueryItem] = [],
                      body: (any Encodable)? = nil,
                      preferRepresentation: Bool = false) -> APIEndpoint {
        APIEndpoint(path: "/rest/v1/\(name)",
                    method: method,
                    query: query,
                    body: body,
                    preferRepresentation: preferRepresentation)
    }

    /// PostgREST RPC çağrısı.
    static func rpc(_ name: String, body: (any Encodable)? = nil) -> APIEndpoint {
        APIEndpoint(path: "/rest/v1/rpc/\(name)",
                    method: .post,
                    body: body,
                    preferRepresentation: true)
    }

    /// GoTrue auth ucu.
    static func auth(_ name: String,
                     query: [URLQueryItem] = [],
                     body: (any Encodable)? = nil) -> APIEndpoint {
        APIEndpoint(path: "/auth/v1/\(name)",
                    method: .post,
                    query: query,
                    body: body,
                    authorized: false)
    }
}
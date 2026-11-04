//
//  SupabaseClient.swift
//  Stajyeri
//
//  URLSession + async/await tabanlı, elle yazılmış Supabase istemcisi.
//  Üçüncü parti ağ kütüphanesi kullanılmaz.
//
//  Zorunlu başlıklar (API_CONTRACT.md §0):
//    apikey            → anon key
//    Authorization     → Bearer <access_token | anon key>
//    Accept-Profile    → public
//

import Foundation

// MARK: - JSON Kodlama

extension ISO8601DateFormatter {
    /// Milisaniyeli ISO-8601 (2026-11-03T18:19:02.512Z)
    static let apiFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    /// Milisaniyesiz ISO-8601 (2026-11-03T18:19:02Z)
    static let apiStandard: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
}

extension JSONDecoder {
    /// API yanıtları için standart çözücü.
    static var api: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let raw = try container.decode(String.self)
            if let date = ISO8601DateFormatter.apiFractional.date(from: raw) {
                return date
            }
            if let date = ISO8601DateFormatter.apiStandard.date(from: raw) {
                return date
            }
            throw DecodingError.dataCorrupted(
                DecodingError.Context(codingPath: decoder.codingPath,
                                      debugDescription: "Geçersiz tarih formatı: \(raw)")
            )
        }
        return decoder
    }
}

extension JSONEncoder {
    /// API istekleri için standart kodlayıcı.
    static var api: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            try container.encode(ISO8601DateFormatter.apiFractional.string(from: date))
        }
        return encoder
    }
}

// MARK: - SupabaseClient

final class SupabaseClient {

    static let shared = SupabaseClient()

    private let baseURL: URL
    private let anonKey: String
    private let session: URLSession

    /// 401 alındığında oturum yenilemeyi dener; true dönerse istek tekrarlanır.
    var onUnauthorized: (() async -> Bool)?

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: configuration)

        let url = Secrets.supabaseURL
        self.baseURL = URL(string: url.isEmpty ? "https://invalid.supabase.co" : url)
            ?? URL(string: "https://invalid.supabase.co")!
        self.anonKey = Secrets.supabaseAnonKey
    }

    /// Secrets.xcconfig yapılandırması geçerli mi?
    var isConfigured: Bool {
        Secrets.isConfigured
    }

    // MARK: - Genel istek

    /// İsteği gönderir ve ham yanıt gövdesini döndürür.
    @discardableResult
    func perform(_ endpoint: APIEndpoint) async throws -> Data {
        guard isConfigured else {
            throw AppError.configuration
        }

        let (data, response) = try await send(endpoint)

        if response.statusCode == 401, endpoint.authorized {
            if let onUnauthorized, await onUnauthorized() {
                let (retryData, retryResponse) = try await send(endpoint)
                try validate(retryResponse, data: retryData)
                return retryData
            }
            throw AppError.notLoggedIn
        }

        try validate(response, data: data)
        return data
    }

    /// İsteği gönderir ve yanıtı Codable model olarak çözer.
    func fetch<T: Decodable>(_ type: T.Type, _ endpoint: APIEndpoint) async throws -> T {
        let data = try await perform(endpoint)
        do {
            return try JSONDecoder.api.decode(type, from: data)
        } catch {
            throw AppError.decoding
        }
    }

    /// HEAD isteği ile tam satır sayısı döndürür (Prefer: count=exact).
    func fetchCount(_ endpoint: APIEndpoint) async throws -> Int {
        var headEndpoint = endpoint
        headEndpoint.method = .head
        headEndpoint.preferCountExact = true
        guard isConfigured else {
            throw AppError.configuration
        }
        let (_, response) = try await send(headEndpoint)
        guard (200..<300).contains(response.statusCode) else {
            throw AppError.server(status: response.statusCode,
                                  message: ErrorTexts.general,
                                  code: nil)
        }
        return Self.parseContentRange(response.value(forHTTPHeaderField: "Content-Range"))
    }

    // MARK: - Yardımcılar

    /// "Content-Range: 0-0/12" başlığından toplam sayıyı okur.
    static func parseContentRange(_ value: String?) -> Int {
        guard let value, let slash = value.lastIndex(of: "/") else {
            return 0
        }
        let total = value[value.index(after: slash)...]
            .trimmingCharacters(in: .whitespaces)
        if total == "*" {
            return 0
        }
        return Int(total) ?? 0
    }

    private func validate(_ response: HTTPURLResponse, data: Data) throws {
        guard !(200..<300).contains(response.statusCode) else {
            return
        }
        let payload = Self.errorPayload(from: data)
        throw AppError.server(status: response.statusCode,
                              message: payload.message,
                              code: payload.code)
    }

    /// Farklı biçimlerdeki hata gövdelerini (PostgREST / GoTrue) okur.
    /// Ör: { "message": "...", "code": "23505", "hint": null, "details": null }
    static func errorPayload(from data: Data) -> (message: String, code: String?) {
        guard !data.isEmpty,
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return (ErrorTexts.general, nil)
        }

        let message = (object["message"] as? String)
            ?? (object["msg"] as? String)
            ?? (object["error_description"] as? String)
            ?? (object["error_description"] as? String)
            ?? (object["error"] as? String)
            ?? (object["hint"] as? String)
            ?? ErrorTexts.general

        var code: String?
        if let stringCode = object["code"] as? String {
            code = stringCode
        } else if let intCode = object["code"] as? Int {
            code = String(intCode)
        } else if let errorCode = object["error_code"] as? String {
            code = errorCode
        }

        return (message, code)
    }

    private func makeURL(_ endpoint: APIEndpoint) -> URL? {
        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            return nil
        }
        let basePath = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        components.path = "/\(basePath)\(endpoint.path)"
        if !endpoint.query.isEmpty {
            components.queryItems = endpoint.query
        }
        return components.url
    }

    private func send(_ endpoint: APIEndpoint) async throws -> (Data, HTTPURLResponse) {
        guard let url = makeURL(endpoint) else {
            throw AppError.configuration
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue

        // Zorunlu başlıklar (API_CONTRACT.md §0)
        request.setValue(anonKey, forHTTPHeaderField: "apikey")
        let token = KeychainStore.shared.get(.accessToken)
        let bearer = (endpoint.authorized ? (token ?? anonKey) : anonKey)
        request.setValue("Bearer \(bearer)", forHTTPHeaderField: "Authorization")
        if endpoint.includeProfileHeader {
            request.setValue("public", forHTTPHeaderField: "Accept-Profile")
        }

        if endpoint.preferCountExact {
            request.setValue("count=exact", forHTTPHeaderField: "Prefer")
        } else if endpoint.preferRepresentation {
            request.setValue("return=representation", forHTTPHeaderField: "Prefer")
        }

        // Gövde
        if let rawBody = endpoint.rawBody {
            request.httpBody = rawBody
            request.setValue(endpoint.headers["Content-Type"] ?? "application/octet-stream",
                             forHTTPHeaderField: "Content-Type")
        } else if let body = endpoint.body {
            request.httpBody = try JSONEncoder.api.encode(AnyEncodable(body))
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        for (key, value) in endpoint.headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw AppError.unknown(ErrorTexts.general)
            }
            return (data, http)
        } catch let error as AppError {
            throw error
        } catch let error as URLError where error.code == .cancelled {
            throw AppError.cancelled
        } catch is CancellationError {
            throw AppError.cancelled
        } catch {
            throw AppError.network
        }
    }
}

/// `any Encodable` gövdeleri tek tip içinde kodlamak için sarmalayıcı.
private struct AnyEncodable: Encodable {
    private let encodeClosure: (Encoder) throws -> Void

    init(_ wrapped: any Encodable) {
        self.encodeClosure = { encoder in
            try wrapped.encode(to: encoder)
        }
    }

    func encode(to encoder: Encoder) throws {
        try encodeClosure(encoder)
    }
}
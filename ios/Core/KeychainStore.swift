//
//  KeychainStore.swift
//  Stajyeri
//
//  Oturum token'ları (access_token, refresh_token) ve kullanıcı id'si
//  iOS Keychain içinde güvenli biçimde saklanır. Token'lar ASLA log'lanmaz.
//

import Foundation
import Security

final class KeychainStore {

    static let shared = KeychainStore()

    /// Saklanan değerlerin anahtarları (API kontratı ile aynı isimler).
    enum Key: String {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case userId = "user_id"
    }

    private let service = "net.stajyeri.ios.session"

    private init() {}

    // MARK: - Public API

    func set(_ value: String, for key: Key) {
        guard !value.isEmpty else {
            remove(key)
            return
        }
        let data = Data(value.utf8)
        let query = baseQuery(for: key)

        var attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecSuccess {
            return
        }
        if status == errSecItemNotFound {
            attributes.merge(query) { _, new in new }
            SecItemAdd(attributes as CFDictionary, nil)
        }
    }

    func get(_ key: Key) -> String? {
        var query = baseQuery(for: key)
        query[kSecReturnData as String] = kCFBooleanTrue
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    func remove(_ key: Key) {
        SecItemDelete(baseQuery(for: key) as CFDictionary)
    }

    /// Tüm oturum bilgilerini siler (çıkış işlemi).
    func clearSession() {
        remove(.accessToken)
        remove(.refreshToken)
        remove(.userId)
    }

    // MARK: - Helpers

    private func baseQuery(for key: Key) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue
        ]
    }
}
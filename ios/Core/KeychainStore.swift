//
//  KeychainStore.swift
//  Stajyeri
//
//  Oturum token'ları (access_token, refresh_token) ve kullanıcı id'si
//  iOS Keychain içinde güvenli biçimde saklanır. Token'lar ASLA log'lanmaz.
//
//  NEDEN bellek yedeği var:
//  Bazı simülatör/CI ortamlarında (ör. appetize.io) SecItemAdd sessizce
//  başarısız olur. Bu durumda uygulama giriş yapmış görünürken
//  `userId` nil döner ve "giriş yapmalısın" hatası alınır. Bu yüzden
//  Keychain'e yazılamazsa değer oturum boyunca bellekte tutulur.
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

    /// Keychain erişimi başarısız olursa oturum boyunca çalışır.
    private var memoryCache: [Key: String] = [:]

    /// Keychain işlemi son kez başarılı oldu mu?
    /// (Görsel teşhis için; değer ASLA saklanmaz/paylaşılmaz.)
    private(set) var isKeychainAvailable = true

    private let lock = NSLock()

    private init() {}

    // MARK: - Public API

    func set(_ value: String, for key: Key) {
        guard !value.isEmpty else {
            remove(key)
            return
        }

        lock.lock()
        memoryCache[key] = value
        lock.unlock()

        let data = Data(value.utf8)
        let query = baseQuery(for: key)

        var attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]

        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if updateStatus == errSecSuccess {
            markKeychainAvailable()
            return
        }
        if updateStatus == errSecItemNotFound {
            attributes.merge(query) { _, new in new }
            let addStatus = SecItemAdd(attributes as CFDictionary, nil)
            if addStatus == errSecSuccess {
                markKeychainAvailable()
            } else {
                markKeychainUnavailable()
            }
        } else {
            markKeychainUnavailable()
        }
    }

    func get(_ key: Key) -> String? {
        var query = baseQuery(for: key)
        query[kSecReturnData as String] = kCFBooleanTrue
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecSuccess, let data = result as? Data,
           let value = String(data: data, encoding: .utf8), !value.isEmpty {
            markKeychainAvailable()
            // Keychain doğru kaynaktır; belleği senkronla.
            lock.lock()
            memoryCache[key] = value
            lock.unlock()
            return value
        }

        if status != errSecSuccess && status != errSecItemNotFound {
            markKeychainUnavailable()
        }

        // Keychain yanıt vermediyse bellekteki oturum değerine düş.
        lock.lock()
        let cached = memoryCache[key]
        lock.unlock()
        return cached
    }

    func remove(_ key: Key) {
        lock.lock()
        memoryCache.removeValue(forKey: key)
        lock.unlock()

        let status = SecItemDelete(baseQuery(for: key) as CFDictionary)
        if status != errSecSuccess && status != errSecItemNotFound {
            markKeychainUnavailable()
        }
    }

    /// Tüm oturum bilgilerini siler (çıkış işlemi).
    func clearSession() {
        remove(.accessToken)
        remove(.refreshToken)
        remove(.userId)

        lock.lock()
        memoryCache.removeAll()
        lock.unlock()
    }

    // MARK: - Helpers

    private func markKeychainAvailable() {
        if !isKeychainAvailable {
            isKeychainAvailable = true
        }
    }

    private func markKeychainUnavailable() {
        // Değerleri ASLA yazma; yalnızca bir kez uyarı ver.
        guard isKeychainAvailable else { return }
        isKeychainAvailable = false
    }

    private func baseQuery(for key: Key) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key.rawValue
        ]
    }
}
//
//  Secrets.swift
//  Stajyeri
//
//  Build-time yapılandırmasını Info.plist üzerinden okur.
//  Değerler Secrets.xcconfig içinden Info.plist'a aktarılır (bkz. README.md).
//  Gizli anahtarlar kaynak koda gömülmez.
//

import Foundation

enum Secrets {

    /// Info.plist anahtar adları
    private enum InfoKey {
        static let supabaseURL = "SUPABASE_URL"
        static let supabaseAnonKey = "SUPABASE_ANON_KEY"
    }

    /// Supabase proje base URL'i (sonunda "/" olmamalı).
    static var supabaseURL: String {
        let raw = stringValue(for: InfoKey.supabaseURL)
        return raw.hasSuffix("/") ? String(raw.dropLast()) : raw
    }

    /// Supabase anon (public) API anahtarı.
    static var supabaseAnonKey: String {
        stringValue(for: InfoKey.supabaseAnonKey)
    }

    /// Yapılandırmanın eksiksiz olup olmadığını döndürür.
    static var isConfigured: Bool {
        !supabaseURL.isEmpty && !supabaseAnonKey.isEmpty &&
        supabaseURL.hasPrefix("http") && !supabaseAnonKey.hasPrefix("buraya")
    }

    private static func stringValue(for key: String) -> String {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String else {
            return ""
        }
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        // xcconfig değeri çözülmediyse "$(SUPABASE_URL)" gibi görünür.
        if value.hasPrefix("$(") || value.isEmpty {
            return ""
        }
        return value
    }
}
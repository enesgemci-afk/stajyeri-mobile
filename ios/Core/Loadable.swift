//
//  Loadable.swift
//  Stajyeri
//
//  Listeler ve ekranlar için loading / empty / error durum yönetimi.
//

import Foundation

/// Bir ekranın yükleme durumunu temsil eder.
enum Loadable<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(String)

    var value: Value? {
        if case .loaded(let value) = self {
            return value
        }
        return nil
    }

    var isLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }

    var errorMessage: String? {
        if case .failed(let message) = self {
            return message
        }
        return nil
    }
}
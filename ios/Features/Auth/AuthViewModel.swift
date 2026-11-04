//
//  AuthViewModel.swift
//  Stajyeri
//
//  Giriş / Kayıt / Şifremi Unuttum ekranlarının ortak ViewModel'i.
//

import Foundation
import Combine

@MainActor
final class AuthViewModel: ObservableObject {

    // MARK: - Form alanları

    @Published var fullName = ""
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var schoolName = ""

    // MARK: - Durum

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var infoMessage: String?

    // MARK: - Navigasyon

    @Published var showRegister = false
    @Published var showForgotPassword = false

    private var session: SessionManager { SessionManager.shared }

    // MARK: - Giriş

    func login() async {
        clearMessages()
        let mail = trimmedEmail

        guard isValidEmail(mail) else {
            errorMessage = "Geçerli bir e-posta adresi girin."
            return
        }
        guard !password.isEmpty else {
            errorMessage = "Şifrenizi girin."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            try await session.signIn(email: mail, password: password)
        } catch {
            errorMessage = Self.message(for: error)
        }
    }

    // MARK: - Kayıt

    func register() async {
        clearMessages()

        let name = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let mail = trimmedEmail

        guard !name.isEmpty else {
            errorMessage = "Ad soyad alanını doldurun."
            return
        }
        guard isValidEmail(mail) else {
            errorMessage = "Geçerli bir e-posta adresi girin."
            return
        }
        guard password.count >= 6 else {
            errorMessage = "Şifreniz en az 6 karakter olmalıdır."
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Şifreler birbiriyle uyuşmuyor."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            try await session.signUp(fullName: name,
                                     email: mail,
                                     password: password,
                                     schoolName: schoolName.trimmingCharacters(in: .whitespacesAndNewlines))
        } catch {
            errorMessage = Self.message(for: error)
        }
    }

    // MARK: - Şifremi unuttum

    func sendRecoveryLink() async {
        clearMessages()

        let mail = trimmedEmail
        guard isValidEmail(mail) else {
            errorMessage = "Geçerli bir e-posta adresi girin."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            try await AuthService().recoverPassword(email: mail)
            infoMessage = "Şifre sıfırlama bağlantısı e-posta adresinize gönderildi."
        } catch {
            errorMessage = Self.message(for: error)
        }
    }

    // MARK: - Yardımcılar

    private var trimmedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func clearMessages() {
        errorMessage = nil
        infoMessage = nil
    }

    func isValidEmail(_ value: String) -> Bool {
        let pattern = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return value.range(of: pattern, options: .regularExpression) != nil
    }

    /// Hata mesnetlarını kullanıcı dostu metne çevirir (API_CONTRACT.md §5).
    static func message(for error: Error) -> String {
        if let appError = error as? AppError {
            return appError.localizedDescription
        }
        return ErrorTexts.general
    }
}
//
//  ForgotPasswordView.swift
//  Stajyeri
//
//  Şifremi unuttum — POST /auth/v1/recover
//
//  Yeni tasarım dili: çok sade — başlık, tek e-posta alanı, tek buton.
//  Başarılı durumda yeşil onay banner'ı. AuthViewModel.sendRecoveryLink() aynen korunur.
//

import SwiftUI
import UIKit

struct ForgotPasswordView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                header

                if let errorMessage = viewModel.errorMessage {
                    NoticeBanner(text: errorMessage, style: .danger, icon: "exclamationmark.circle")
                        .padding(.horizontal, AppSpacing.md)
                }

                if viewModel.infoMessage != nil {
                    NoticeBanner(text: "Sıfırlama bağlantısı e-postana gönderildi.",
                                 style: .success,
                                 icon: "checkmark.circle")
                        .padding(.horizontal, AppSpacing.md)
                }

                emailGroup
                submitButton
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Şifremi Unuttum")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Başlık

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(AppColor.primarySoft)
                    .frame(width: 72, height: 72)
                Image(systemName: "lock.rotation")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundColor(AppColor.primary)
            }
            .accessibilityHidden(true)

            Text("Şifreni sıfırla")
                .fontScreenTitle()
                .foregroundColor(AppColor.textStrong)

            Text("E-posta adresini gir; sana şifre sıfırlama bağlantısı gönderelim.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Tek alan

    private var emailGroup: some View {
        ListGroup {
            FormFieldRow(icon: "envelope",
                         title: "E-posta",
                         placeholder: "ornek@eposta.com",
                         text: $viewModel.email,
                         keyboardType: .emailAddress,
                         autocapitalization: .never,
                         textContentType: .username,
                         submitLabel: .done,
                         disableAutocorrection: true,
                         onSubmit: submitRecovery)
        }
    }

    // MARK: - Tek buton

    private var submitButton: some View {
        PrimaryButton(title: "Sıfırlama Bağlantısı Gönder",
                      isLoading: viewModel.isLoading) {
            submitRecovery()
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Akış (AuthViewModel.sendRecoveryLink() aynen korunur)

    private func submitRecovery() {
        resignKeyboard()
        Task { await viewModel.sendRecoveryLink() }
    }
}

// MARK: - Kutusuz form satırı

/// ListRow diliyle uyumlu, çerçevesiz giriş satırı: ikon + etiket + alan.
private struct FormFieldRow: View {
    var icon: String? = nil
    var iconColor: Color = AppColor.primary
    var iconBackground: Color = AppColor.primarySoft
    let title: String
    var placeholder: String = ""
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var textContentType: UITextContentType? = nil
    var submitLabel: SubmitLabel = .done
    var disableAutocorrection: Bool = false
    var onSubmit: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            if let icon {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                        .fill(iconBackground)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                .frame(width: 29, height: 29)
                .accessibilityHidden(true)
            }

            Text(title)
                .font(.system(size: 15.5, weight: .regular))
                .foregroundColor(AppColor.textMuted)
                .lineLimit(1)

            Spacer(minLength: AppSpacing.sm)

            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .fontBody()
            .foregroundColor(AppColor.textStrong)
            .multilineTextAlignment(.trailing)
            .keyboardType(keyboardType)
            .textInputAutocapitalization(autocapitalization)
            .textContentType(textContentType)
            .autocorrectionDisabled(disableAutocorrection)
            .submitLabel(submitLabel)
            .onSubmit { onSubmit?() }
            .accessibilityLabel(title)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: 50)
    }
}

struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ForgotPasswordView()
        }
        .environmentObject(SessionManager.shared)
    }
}
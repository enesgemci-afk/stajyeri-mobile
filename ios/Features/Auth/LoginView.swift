//
//  LoginView.swift
//  Stajyeri
//
//  Giriş ekranı — POST /auth/v1/token?grant_type=password
//

import SwiftUI

struct LoginView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = AuthViewModel()
    @FocusState private var focusedField: Field?

    private enum Field {
        case email, password
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    heroHeader
                    formCard
                    footerLinks
                }
                .padding(AppSpacing.screen)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationDestination(isPresented: $viewModel.showRegister) {
                RegisterView()
            }
            .navigationDestination(isPresented: $viewModel.showForgotPassword) {
                ForgotPasswordView()
            }
            .onAppear {
                focusedField = nil
            }
        }
    }

    // MARK: - Hero

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(AppConstants.brandName)
                .fontHero()
                .foregroundColor(.white)

            Text("Doğru Stajı Keşfet")
                .fontScreenTitle()
                .foregroundColor(AppColor.cyan)

            Text(AppConstants.tagline)
                .fontBody()
                .foregroundColor(.white.opacity(0.85))
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [AppColor.navy, AppColor.primaryDark],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
        )
        .cornerRadius(AppRadius.xl)
        .heroShadow()
        .accessibilityElement(children: .combine)
    }

    // MARK: - Form

    private var formCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Giriş Yap")
                .fontScreenTitle()
                .foregroundColor(AppColor.navy)

            if session.configurationMissing {
                NoticeBanner(
                    text: "Uygulama yapılandırması eksik. Geliştirici Secrets.xcconfig dosyasını ayarlamalıdır.",
                    style: .danger,
                    icon: "exclamationmark.triangle"
                )
            }

            if let errorMessage = viewModel.errorMessage {
                NoticeBanner(text: errorMessage, style: .danger, icon: "exclamationmark.circle")
            }
            if let infoMessage = viewModel.infoMessage {
                NoticeBanner(text: infoMessage, style: .success, icon: "checkmark.circle")
            }

            AppTextField(
                label: "E-posta",
                placeholder: "ornek@eposta.com",
                text: $viewModel.email,
                keyboardType: .emailAddress,
                autocapitalization: .never,
                textContentType: .username
            )
            .focused($focusedField, equals: .email)

            AppTextField(
                label: "Şifre",
                placeholder: "Şifreniz",
                text: $viewModel.password,
                isSecure: true,
                autocapitalization: .never,
                textContentType: .password
            )
            .focused($focusedField, equals: .password)

            HStack {
                Spacer()
                Button("Şifremi unuttum") {
                    viewModel.showForgotPassword = true
                }
                .fontMeta()
                .foregroundColor(AppColor.primary)
                .frame(minHeight: 44)
                .accessibilityLabel("Şifremi unuttum")
            }

            PrimaryButton(title: "Giriş Yap", isLoading: viewModel.isLoading) {
                focusedField = nil
                Task { await viewModel.login() }
            }
        }
        .padding(AppSpacing.xl)
        .background(AppColor.surface)
        .cornerRadius(AppRadius.xl)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .cardShadow()
    }

    // MARK: - Alt bağlantılar

    private var footerLinks: some View {
        VStack(spacing: AppSpacing.md) {
            HStack(spacing: 4) {
                Text("Hesabın yok mu?")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
                Button("Kayıt ol") {
                    viewModel.showRegister = true
                }
                .fontMeta()
                .foregroundColor(AppColor.primary)
                .frame(minHeight: 44)
                .accessibilityLabel("Kayıt ol")
            }

            Link("KVKK Aydınlatma Metni", destination: AppConstants.kvkkURL)
                .fontMeta()
                .foregroundColor(AppColor.textFaint)
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(SessionManager.shared)
    }
}
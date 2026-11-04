//
//  ForgotPasswordView.swift
//  Stajyeri
//
//  Şifremi unuttum — POST /auth/v1/recover
//

import SwiftUI

struct ForgotPasswordView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xxl) {
                headerCard
                formCard
            }
            .padding(AppSpacing.screen)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Şifremi Unuttum")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(AppColor.primarySoft)
                    .frame(width: 72, height: 72)
                Image(systemName: "lock.rotation")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundColor(AppColor.primary)
            }

            Text("Şifreni sıfırla")
                .fontScreenTitle()
                .foregroundColor(AppColor.navy)

            Text("E-posta adresini gir; sana şifre sıfırlama bağlantısı gönderelim.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var formCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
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

            PrimaryButton(title: "Sıfırlama Bağlantısı Gönder",
                          isLoading: viewModel.isLoading) {
                Task { await viewModel.sendRecoveryLink() }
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
}

struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ForgotPasswordView()
        }
        .environmentObject(SessionManager.shared)
    }
}
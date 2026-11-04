//
//  RegisterView.swift
//  Stajyeri
//
//  Kayıt ekranı — POST /auth/v1/signup → POST /rest/v1/profiles (upsert)
//  { id, full_name, user_type: "student" }  (API_CONTRACT.md §1)
//

import SwiftUI

struct RegisterView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = AuthViewModel()
    @FocusState private var focusedField: Field?

    private enum Field {
        case name, email, password, confirm
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xxl) {
                headerCard
                formCard
                legalNote
            }
            .padding(AppSpacing.screen)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Kayıt Ol")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Başlık

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Aramıza katıl")
                .fontScreenTitle()
                .foregroundColor(AppColor.navy)
            Text("Stajyeri.net hesabını ücretsiz oluştur; MESEM ve meslek lisesi staj ilanlarına hemen başvur.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Form

    private var formCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            if let errorMessage = viewModel.errorMessage {
                NoticeBanner(text: errorMessage, style: .danger, icon: "exclamationmark.circle")
            }
            if let infoMessage = viewModel.infoMessage {
                NoticeBanner(text: infoMessage, style: .success, icon: "checkmark.circle")
            }

            AppTextField(
                label: "Ad Soyad",
                placeholder: "Adınız ve soyadınız",
                text: $viewModel.fullName,
                autocapitalization: .words,
                textContentType: .name
            )
            .focused($focusedField, equals: .name)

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
                label: "Okul Adı (İsteğe Bağlı)",
                placeholder: "Okulunuzun adı",
                text: $viewModel.schoolName,
                autocapitalization: .words
            )

            AppTextField(
                label: "Şifre",
                placeholder: "En az 6 karakter",
                text: $viewModel.password,
                isSecure: true,
                autocapitalization: .never,
                textContentType: .newPassword
            )
            .focused($focusedField, equals: .password)

            AppTextField(
                label: "Şifre (Tekrar)",
                placeholder: "Şifrenizi tekrar girin",
                text: $viewModel.confirmPassword,
                isSecure: true,
                autocapitalization: .never,
                textContentType: .newPassword
            )
            .focused($focusedField, equals: .confirm)

            PrimaryButton(title: "Hesap Oluştur", isLoading: viewModel.isLoading) {
                focusedField = nil
                Task { await viewModel.register() }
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

    // MARK: - Yasal not

    private var legalNote: some View {
        VStack(spacing: AppSpacing.sm) {
            Text("Kayıt olarak KVKK Aydınlatma Metni'ni okuduğunuzu ve kişisel verilerinizin işlenmesini kabul ettiğinizi beyan edersiniz.")
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Link("KVKK Aydınlatma Metni", destination: AppConstants.kvkkURL)
                .fontMeta()
                .foregroundColor(AppColor.primary)
        }
    }
}

struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            RegisterView()
        }
        .environmentObject(SessionManager.shared)
    }
}
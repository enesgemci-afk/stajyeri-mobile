//
//  RegisterView.swift
//  Stajyeri
//
//  Kayıt ekranı — POST /auth/v1/signup → POST /rest/v1/profiles (upsert)
//  { id, full_name, user_type: "student" }  (API_CONTRACT.md §1)
//
//  Yeni tasarım dili: bölümler ListGroup + header; alanlar kutusuz satır;
//  KVKK onayı sağda toggle olan tek satır. AuthViewModel.register() aynen korunur.
//

import SwiftUI
import UIKit

struct RegisterView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = AuthViewModel()

    /// Meslek alanı seçimi (DesignSystem/FieldPicker.swift → FieldPickerSheet).
    @State private var fieldName = ""
    @State private var showFieldPicker = false

    /// KVKK onayı — hesap oluşturmadan önce işaretlenmelidir.
    @State private var kvkkAccepted = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                header

                if let errorMessage = viewModel.errorMessage {
                    NoticeBanner(text: errorMessage, style: .danger, icon: "exclamationmark.circle")
                        .padding(.horizontal, AppSpacing.md)
                }
                if let infoMessage = viewModel.infoMessage {
                    NoticeBanner(text: infoMessage, style: .success, icon: "checkmark.circle")
                        .padding(.horizontal, AppSpacing.md)
                }

                personalGroup
                schoolGroup
                passwordGroup
                legalGroup
                createButton
                kvkkLink
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Kayıt Ol")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showFieldPicker) {
            FieldPickerSheet(selection: $fieldName, allowsClear: true)
        }
    }

    // MARK: - Başlık

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("Aramıza katıl")
                .fontScreenTitle()
                .foregroundColor(AppColor.textStrong)

            Text("Stajyeri.net hesabını ücretsiz oluştur; MESEM ve meslek lisesi staj ilanlarına hemen başvur.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Bölümler

    private var personalGroup: some View {
        ListGroup(header: "Kişisel bilgiler") {
            FormFieldRow(icon: "person",
                         title: "Ad Soyad",
                         placeholder: "Adın ve soyadın",
                         text: $viewModel.fullName,
                         autocapitalization: .words,
                         textContentType: .name,
                         submitLabel: .next,
                         disableAutocorrection: true)

            ListDivider()

            FormFieldRow(icon: "envelope",
                         title: "E-posta",
                         placeholder: "ornek@eposta.com",
                         text: $viewModel.email,
                         keyboardType: .emailAddress,
                         autocapitalization: .never,
                         textContentType: .username,
                         submitLabel: .next,
                         disableAutocorrection: true)
        }
    }

    private var schoolGroup: some View {
        ListGroup(header: "Okul") {
            FormFieldRow(icon: "building.columns",
                         title: "Okul Adı",
                         placeholder: "Okulunun adı",
                         text: $viewModel.schoolName,
                         autocapitalization: .words,
                         submitLabel: .next,
                         disableAutocorrection: true)

            ListDivider()

            ListRow(icon: "books.vertical",
                     title: "Meslek Alanı",
                     value: fieldName.isEmpty ? "Seçiniz" : fieldName,
                     showsChevron: true,
                     action: { showFieldPicker = true })
        }
    }

    private var passwordGroup: some View {
        ListGroup(header: "Şifre", footer: "Şifren en az 6 karakter olmalı.") {
            FormFieldRow(icon: "lock",
                         title: "Şifre",
                         placeholder: "En az 6 karakter",
                         text: $viewModel.password,
                         isSecure: true,
                         autocapitalization: .never,
                         textContentType: .newPassword,
                         submitLabel: .next,
                         disableAutocorrection: true)

            ListDivider()

            FormFieldRow(icon: "lock.rotation",
                         title: "Şifre (Tekrar)",
                         placeholder: "Şifreni tekrar gir",
                         text: $viewModel.confirmPassword,
                         isSecure: true,
                         autocapitalization: .never,
                         textContentType: .newPassword,
                         submitLabel: .done,
                         disableAutocorrection: true,
                         onSubmit: submitRegister)
        }
    }

    // MARK: - KVKK onayı (satır içi toggle)

    private var legalGroup: some View {
        ListGroup(
            header: "Yasal onay",
            footer: "Hesabını oluşturarak KVKK Aydınlatma Metni'ni okuduğunu ve kişisel verilerinin işlenmesini kabul ettiğini beyan edersin."
        ) {
            FormToggleRow(icon: "hand.raised",
                          title: "KVKK onayı",
                          subtitle: "Kişisel verilerimin hesap oluşturulması amacıyla işlenmesini kabul ediyorum.",
                          isOn: $kvkkAccepted)
        }
    }

    // MARK: - Birincil eylem

    private var createButton: some View {
        VStack(spacing: AppSpacing.xs) {
            PrimaryButton(title: "Hesap Oluştur",
                          isLoading: viewModel.isLoading,
                          isEnabled: kvkkAccepted) {
                submitRegister()
            }

            if !kvkkAccepted {
                Text("Devam etmek için KVKK onayını işaretle.")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private var kvkkLink: some View {
        HStack {
            Spacer()
            Link("KVKK Aydınlatma Metni", destination: AppConstants.kvkkURL)
                .fontMeta()
                .foregroundColor(AppColor.primary)
                .frame(minHeight: 44)
            Spacer()
        }
    }

    // MARK: - Akış (AuthViewModel.register() aynen korunur)

    private func submitRegister() {
        resignKeyboard()
        Task { await viewModel.register() }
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

// MARK: - Toggle satırı

/// ListRow diliyle uyumlu onay satırı: ikon + başlık + açıklama + sağda toggle.
private struct FormToggleRow: View {
    var icon: String? = nil
    var iconColor: Color = AppColor.primary
    var iconBackground: Color = AppColor.primarySoft
    let title: String
    var subtitle: String? = nil
    @Binding var isOn: Bool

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

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(title)
                    .font(.system(size: 15.5, weight: .regular))
                    .foregroundColor(AppColor.textStrong)
                    .lineLimit(1)

                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: AppSpacing.sm)

            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .tint(AppColor.primary)
                .accessibilityLabel(title)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: 50)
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
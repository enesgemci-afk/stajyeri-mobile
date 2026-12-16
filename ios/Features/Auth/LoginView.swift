//
//  LoginView.swift
//  Stajyeri
//
//  Giriş ekranı — POST /auth/v1/token?grant_type=password
//
//  Yeni tasarım dili (bkz. JobDetailView / ProfileView):
//    • Nefes alan karşılama: küçük marka, büyük başlık, kısa alt metin.
//    • Alanlar kutusuz — ListGroup içinde temiz satırlar (ListRow dili).
//    • Teal = eylem, gri = pasif. Karanlık mod için AppColor.* kullanılır.
//

import SwiftUI
import UIKit

struct LoginView: View {

    @EnvironmentObject private var session: SessionManager
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xl) {
                    brandSection
                    titleSection

                    if session.configurationMissing {
                        NoticeBanner(
                            text: "Uygulama yapılandırması eksik. Geliştirici Secrets.xcconfig dosyasını ayarlamalıdır.",
                            style: .danger,
                            icon: "exclamationmark.triangle"
                        )
                        .padding(.horizontal, AppSpacing.md)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        NoticeBanner(text: errorMessage, style: .danger, icon: "exclamationmark.circle")
                            .padding(.horizontal, AppSpacing.md)
                    }
                    if let infoMessage = viewModel.infoMessage {
                        NoticeBanner(text: infoMessage, style: .success, icon: "checkmark.circle")
                            .padding(.horizontal, AppSpacing.md)
                    }

                    appleSection
                    orDivider
                    fieldsGroup
                    forgotLink
                    loginButton
                    registerFooter
                    kvkkLink
                }
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.xxxl)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    // Misafir modu: göz atmaya devam et.
                    Button {
                        dismiss()
                    } label: {
                        Text("Vazgeç")
                            .foregroundColor(AppColor.textSoft)
                    }
                    .accessibilityLabel("Girişi kapat, göz atmaya devam et")
                }
            }
            .navigationDestination(isPresented: $viewModel.showRegister) {
                RegisterView()
            }
            .navigationDestination(isPresented: $viewModel.showForgotPassword) {
                ForgotPasswordView()
            }
        }
    }

    // MARK: - Marka + başlık

    private var brandSection: some View {
        VStack(spacing: AppSpacing.md) {
            // Amblem — marka rengiyle yumuşak zemin üzerinde
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [AppColor.primary, AppColor.navyDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 76, height: 76)
                    .shadow(color: AppColor.primary.opacity(0.28), radius: 16, x: 0, y: 8)

                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundColor(.white)
            }
            .accessibilityHidden(true)

            // Gerçek kelime markası (açık/koyu modda doğru varyant)
            BrandWordmark(height: 26)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, AppSpacing.sm)
    }

    private var titleSection: some View {
        VStack(spacing: AppSpacing.xs) {
            Text("Hoş geldin")
                .fontScreenTitle()
                .foregroundColor(AppColor.textStrong)
                .multilineTextAlignment(.center)

            Text("Başvuruların, favorilerin ve CV'n tek hesapta. Giriş yaparak devam et.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, AppSpacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Tekrar hoş geldin. Staj yolculuğuna devam et.")
    }

    // MARK: - Apple ile devam et

    /// Apple ile giriş akışı henüz bağlı değil; buton bilinçli olarak pasif
    /// ve altında küçük bir not var. Bozuk akış bırakmamak için en temiz yol bu.
    private var appleSection: some View {
        VStack(spacing: AppSpacing.xs) {
            Button(action: {}) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 17, weight: .medium))
                    Text("Apple ile devam et")
                        .fontAppButton()
                }
                // Apple marka kuralı: açık görünümde siyah, koyu görünümde beyaz zemin.
                // AppColor.textStrong / AppColor.bg çifti bu ters dönmeyi karanlık modda
                // otomatik sağlar (hex renk yazılmaz).
                .foregroundColor(AppColor.bg)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 50)
                .background(AppColor.textStrong)
                .cornerRadius(AppRadius.md)
            }
            .buttonStyle(.plain)
            .disabled(true)
            .opacity(0.55)
            .accessibilityLabel("Apple ile devam et")
            .accessibilityHint("Apple ile giriş yakında eklenecek")

            Text("Apple ile giriş yakında eklenecek. Şimdilik e-posta ile devam edebilirsin.")
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppSpacing.md)
        }
        .padding(.horizontal, AppSpacing.md)
    }

    /// "veya" ayracı — ince çizgi + ortada küçük metin.
    private var orDivider: some View {
        HStack(spacing: AppSpacing.sm) {
            Rectangle()
                .fill(AppColor.border)
                .frame(height: 0.5)

            Text("veya")
                .fontMeta()
                .foregroundColor(AppColor.textFaint)

            Rectangle()
                .fill(AppColor.border)
                .frame(height: 0.5)
        }
        .padding(.horizontal, AppSpacing.md)
        .accessibilityHidden(true)
    }

    // MARK: - Alanlar

    private var fieldsGroup: some View {
        ListGroup {
            FormFieldRow(icon: "envelope",
                         title: "E-posta",
                         placeholder: "ornek@eposta.com",
                         text: $viewModel.email,
                         keyboardType: .emailAddress,
                         autocapitalization: .never,
                         textContentType: .username,
                         submitLabel: .next,
                         disableAutocorrection: true)

            ListDivider()

            FormFieldRow(icon: "lock",
                         title: "Şifre",
                         placeholder: "Şifren",
                         text: $viewModel.password,
                         isSecure: true,
                         autocapitalization: .never,
                         textContentType: .password,
                         submitLabel: .go,
                         disableAutocorrection: true,
                         onSubmit: submitLogin)
        }
    }

    private var forgotLink: some View {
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
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Birincil eylem

    private var loginButton: some View {
        PrimaryButton(title: "Giriş Yap", isLoading: viewModel.isLoading) {
            submitLogin()
        }
        .padding(.horizontal, AppSpacing.md)
        .accessibilityHint("E-posta ve şifrenle giriş yapar")
    }

    private var registerFooter: some View {
        HStack(spacing: AppSpacing.xxs) {
            Text("Hesabın yok mu?")
                .fontBody()
                .foregroundColor(AppColor.textSoft)

            Button("Kayıt ol") {
                viewModel.showRegister = true
            }
            .fontAppButton()
            .foregroundColor(AppColor.primary)
            .frame(minHeight: 44)
            .accessibilityLabel("Kayıt ol")
        }
        .frame(maxWidth: .infinity)
    }

    private var kvkkLink: some View {
        Link("KVKK Aydınlatma Metni", destination: AppConstants.kvkkURL)
            .fontMeta()
            .foregroundColor(AppColor.textFaint)
            .frame(minHeight: 44)
    }

    // MARK: - Akış (AuthViewModel.login() aynen korunur)

    private func submitLogin() {
        resignKeyboard()
        Task { await viewModel.login() }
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

// MARK: - Klavye yardımcısı

/// Klavyeyi kapatır (butonla gönderimde odak temizliği için).
func resignKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                    to: nil, from: nil, for: nil)
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(SessionManager.shared)
    }
}
//
//  ProfileView.swift
//  Stajyeri
//
//  Profil: bilgi düzenleme, CV Oluştur, araçlar, KVKK ve çıkış.
//

import SwiftUI

struct ProfileView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = ProfileViewModel()

    @State private var showSignOutConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    headerCard
                    personalCard
                    educationCard
                    saveSection
                    linksCard
                    signOutButton
                    footerNote
                }
                .padding(AppSpacing.screen)
                .padding(.bottom, AppSpacing.xxxl)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle("Profil")
            .task {
                await viewModel.load()
            }
            .alert("Bilgi", isPresented: Binding(
                get: { viewModel.message != nil },
                set: { if !$0 { viewModel.message = nil } }
            )) {
                Button("Tamam", role: .cancel) { viewModel.message = nil }
            } message: {
                Text(viewModel.message ?? "")
            }
            .confirmationDialog("Çıkış yapmak istediğine emin misin?",
                                isPresented: $showSignOutConfirmation,
                                titleVisibility: .visible) {
                Button("Çıkış Yap", role: .destructive) {
                    Task { await session.signOut() }
                }
                Button("Vazgeç", role: .cancel) {}
            }
        }
    }

    // MARK: - Başlık kartı

    private var headerCard: some View {
        CardView(padding: AppSpacing.xl) {
            HStack(spacing: AppSpacing.lg) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(colors: [AppColor.primary, AppColor.primaryDark],
                                           startPoint: .topLeading,
                                           endPoint: .bottomTrailing)
                        )
                        .frame(width: 64, height: 64)
                    Text(initials)
                        .font(AppFont.font(size: 22, weight: .heavy))
                        .foregroundColor(.white)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.fullName.isEmpty ? "Öğrenci" : viewModel.fullName)
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)

                    if !viewModel.email.isEmpty {
                        Text(viewModel.email)
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                    }

                    BadgeView(text: "Öğrenci", style: .primary, systemImage: "graduationcap")
                }

                Spacer(minLength: 0)
            }
        }
    }

    private var initials: String {
        let parts = viewModel.fullName
            .split(separator: " ")
            .prefix(2)
            .map { $0.prefix(1).uppercased(with: Locale(identifier: "tr_TR")) }
        return parts.isEmpty ? "Ö" : parts.joined()
    }

    // MARK: - Kişisel bilgiler

    private var personalCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                Text("Kişisel Bilgiler")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)

                AppTextField(label: "Ad Soyad",
                             placeholder: "Adınız ve soyadınız",
                             text: $viewModel.fullName,
                             autocapitalization: .words,
                             textContentType: .name)

                AppTextField(label: "Telefon",
                             placeholder: "05XX XXX XX XX",
                             text: $viewModel.phone,
                             keyboardType: .phonePad,
                             textContentType: .telephoneNumber)

                AppTextField(label: "E-posta",
                             placeholder: "ornek@eposta.com",
                             text: $viewModel.email,
                             keyboardType: .emailAddress,
                             autocapitalization: .never,
                             textContentType: .username)
            }
        }
    }

    // MARK: - Eğitim bilgileri

    private var educationCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                Text("Eğitim Bilgileri")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)

                FieldPickerField(label: "Meslek Alanı",
                                 selection: $viewModel.fieldName,
                                 placeholder: "Alanınızı seçin")

                AppPickerField(label: "Eğitim Seviyesi",
                               options: AppConstants.educationLevels,
                               selection: $viewModel.educationLevel,
                               placeholder: "Seviyenizi seçin")

                AppTextField(label: "Okul Adı",
                             placeholder: "Okulunuzun adı",
                             text: $viewModel.schoolName,
                             autocapitalization: .words)
            }
        }
    }

    private var saveSection: some View {
        PrimaryButton(title: "Bilgileri Kaydet", isLoading: viewModel.isSaving) {
            Task { await viewModel.save() }
        }
    }

    // MARK: - Bağlantılar

    private var linksCard: some View {
        CardView(padding: AppSpacing.sm) {
            VStack(spacing: 0) {
                NavigationLink {
                    CVView()
                } label: {
                    ProfileLinkRow(icon: "doc.text", iconColor: AppColor.primary, title: "CV Oluştur")
                }
                .buttonStyle(.plain)

                Divider().padding(.leading, 60)

                NavigationLink {
                    NotificationsView()
                } label: {
                    ProfileLinkRow(icon: "bell", iconColor: AppColor.accent, title: "Bildirimler")
                }
                .buttonStyle(.plain)

                Divider().padding(.leading, 60)

                NavigationLink {
                    WageCalculatorView()
                } label: {
                    ProfileLinkRow(icon: "wallet.pass", iconColor: AppColor.success, title: "Staj Ücretleri Hesaplayıcı")
                }
                .buttonStyle(.plain)

                Divider().padding(.leading, 60)

                NavigationLink {
                    FieldTestView()
                } label: {
                    ProfileLinkRow(icon: "list.clipboard", iconColor: AppColor.info, title: "Alan Seçim Testi")
                }
                .buttonStyle(.plain)

                Divider().padding(.leading, 60)

                Link(destination: AppConstants.kvkkURL) {
                    ProfileLinkRow(icon: "hand.raised", iconColor: AppColor.textMuted, title: "KVKK Aydınlatma Metni")
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Çıkış

    private var signOutButton: some View {
        Button(role: .destructive) {
            showSignOutConfirmation = true
        } label: {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 15, weight: .semibold))
                Text("Çıkış Yap")
                    .fontCardTitle()
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .background(AppColor.danger.opacity(0.08))
            .foregroundColor(AppColor.danger)
            .cornerRadius(AppRadius.md)
        }
        .accessibilityLabel("Çıkış yap")
    }

    private var footerNote: some View {
        Text("4904 sayılı Kanun gereği öğrencilerden iş bulma karşılığı ücret alınmaz.\nStajyeri.net • Sürüm 1.0")
            .fontMeta()
            .foregroundColor(AppColor.textFaint)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - Satır bileşeni

private struct ProfileLinkRow: View {
    let icon: String
    let iconColor: Color
    let title: String

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(iconColor)
            }
            .accessibilityHidden(true)

            Text(title)
                .fontBody()
                .foregroundColor(AppColor.textStrong)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(AppColor.textFaint)
        }
        .padding(.horizontal, AppSpacing.md)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(SessionManager.shared)
    }
}
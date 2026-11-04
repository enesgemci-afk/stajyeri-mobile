//
//  ApplyView.swift
//  Stajyeri
//
//  Başvuru formu: ad soyad, telefon, doğum yılı, mesaj; 18 yaş altıysa veli
//  bilgileri; KVKK onayı zorunlu. Akış ApplicationService içinde §4.4
//  sırasına göre uygulanır; 18 yaş altı başvurularda veli onay bağlantısı
//  ShareLink ile paylaşılabilir.
//

import SwiftUI

struct ApplyView: View {

    let job: JobPost

    @StateObject private var viewModel: ApplyViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?

    init(job: JobPost) {
        self.job = job
        _viewModel = StateObject(wrappedValue: ApplyViewModel(job: job))
    }

    private enum Field {
        case name, phone, birthYear, guardianName, guardianPhone, message
    }

    var body: some View {
        NavigationStack {
            Group {
                if let result = viewModel.successResult {
                    successView(result)
                } else if SessionManager.shared.userId == nil {
                    // Oturum yoksa formu hiç gösterme: kullanıcı formu doldurup
                    // en son adımda "giriş yapmalısın" hatasıyla karşılaşmasın.
                    loginRequiredView
                } else {
                    formView
                }
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle(viewModel.successResult == nil ? "Başvuru Yap" : "Başvurun Alındı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") { dismiss() }
                        .fontMeta()
                        .foregroundColor(AppColor.textMuted)
                        .frame(minWidth: 44, minHeight: 44)
                        .accessibilityLabel("Kapat")
                }
            }
        }
    }

    // MARK: - Giriş gerekli ekranı

    /// Oturum yokken gösterilir. Kullanıcı formu doldurmadan durumu anlar
    /// ve doğrudan giriş ekranına gidebilir (§5 metni ile uyumlu).
    private var loginRequiredView: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                Spacer(minLength: AppSpacing.xxxl)

                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(.system(size: 52, weight: .light))
                    .foregroundColor(AppColor.accent)
                    .accessibilityHidden(true)

                Text("Giriş yapmalısın")
                    .fontScreenTitle()
                    .foregroundColor(AppColor.navy)

                Text("Bu ilana başvuru yapabilmek için hesabınla giriş yapmalısın. Hesabın yoksa giriş ekranından hemen ücretsiz oluşturabilirsin.")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.md)

                NoticeBanner(text: ErrorTexts.loginRequired,
                             style: .accent,
                             icon: "info.circle")
                    .padding(.horizontal, AppSpacing.md)

                PrimaryButton(title: "Giriş Yap") {
                    // RootView oturum durumuna göre LoginView gösterir.
                    Task {
                        await SessionManager.shared.signOut()
                        dismiss()
                    }
                }
                .padding(.horizontal, AppSpacing.md)

                Button("Şimdilik vazgeç") { dismiss() }
                    .fontMeta()
                    .foregroundColor(AppColor.textMuted)
                    .frame(minWidth: 44, minHeight: 44)

                Spacer(minLength: AppSpacing.xxxl)
            }
            .frame(maxWidth: .infinity)
            .padding(AppSpacing.screen)
        }
    }

    // MARK: - Form

    private var formView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                jobSummaryCard
                personalInfoCard
                if viewModel.requiresGuardian {
                    guardianCard
                }
                kvkkCard
                submitSection
            }
            .padding(AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
    }

    private var jobSummaryCard: some View {
        CardView(padding: AppSpacing.lg) {
            HStack(spacing: AppSpacing.md) {
                CompanyLogoView(logoUrl: job.companyDetails?.logoUrl,
                                logoColor: job.companyDetails?.logoColor,
                                initial: job.companyDetails?.initial ?? "S",
                                size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(job.title)
                        .fontCardTitle()
                        .foregroundColor(AppColor.navy)
                        .lineLimit(2)
                    Text(job.companyName ?? "İşletme")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var personalInfoCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                Text("Başvuru Bilgileri")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)

                if let errorMessage = viewModel.errorMessage {
                    NoticeBanner(text: errorMessage, style: .danger, icon: "exclamationmark.circle")
                }

                AppTextField(label: "Ad Soyad",
                             placeholder: "Adınız ve soyadınız",
                             text: $viewModel.fullName,
                             autocapitalization: .words,
                             textContentType: .name)
                    .focused($focusedField, equals: .name)

                AppTextField(label: "Telefon",
                             placeholder: "05XX XXX XX XX",
                             text: $viewModel.phone,
                             keyboardType: .phonePad,
                             textContentType: .telephoneNumber)
                    .focused($focusedField, equals: .phone)

                AppTextField(label: "Doğum Yılı",
                             placeholder: "Örn. 2008",
                             text: $viewModel.birthYearText,
                             keyboardType: .numberPad)
                    .focused($focusedField, equals: .birthYear)

                if let year = viewModel.birthYear, year >= 1900 {
                    Text("Yaşınız: \(AppConstants.age(fromBirthYear: year))")
                        .fontMeta()
                        .foregroundColor(viewModel.requiresGuardian ? AppColor.accent : AppColor.textSoft)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("İşletmeye Mesajınız")
                        .fontMeta()
                        .foregroundColor(AppColor.textMuted)

                    TextEditor(text: $viewModel.message)
                        .fontBody()
                        .foregroundColor(AppColor.textStrong)
                        .frame(minHeight: 110)
                        .padding(8)
                        .background(AppColor.bg)
                        .cornerRadius(AppRadius.md)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                .stroke(AppColor.border, lineWidth: 1)
                        )
                        .focused($focusedField, equals: .message)
                        .accessibilityLabel("İşletmeye mesajınız")
                }
            }
        }
    }

    // MARK: - Veli bilgileri (18 yaş altı)

    private var guardianCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "person.2.badge.gearshape")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColor.accent)
                    Text("Veli Bilgileri")
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)
                }

                NoticeBanner(text: ErrorTexts.guardianRequired, style: .accent, icon: "exclamationmark.shield")

                AppTextField(label: "Veli Adı Soyadı",
                             placeholder: "Velinizin adı ve soyadı",
                             text: $viewModel.guardianName,
                             autocapitalization: .words)
                    .focused($focusedField, equals: .guardianName)

                AppTextField(label: "Veli Telefonu",
                             placeholder: "05XX XXX XX XX",
                             text: $viewModel.guardianPhone,
                             keyboardType: .phonePad)
                    .focused($focusedField, equals: .guardianPhone)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Yakınlık Derecesi")
                        .fontMeta()
                        .foregroundColor(AppColor.textMuted)

                    HStack(spacing: AppSpacing.sm) {
                        ForEach(viewModel.guardianRelations, id: \.self) { relation in
                            ChipView(title: relation,
                                     isSelected: viewModel.guardianRelation == relation) {
                                viewModel.guardianRelation = relation
                            }
                        }
                    }
                }

                Text(ErrorTexts.guardianPhone)
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - KVKK

    private var kvkkCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "checkmark.shield")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                    Text("KVKK Onayı")
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)
                }

                Toggle(isOn: $viewModel.kvkkAccepted) {
                    Text("KVKK Aydınlatma Metni'ni okudum, kişisel verilerimin başvurum kapsamında işlenmesini onaylıyorum.")
                        .fontBody()
                        .foregroundColor(AppColor.textStrong)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .toggleStyle(SwitchToggleStyle(tint: AppColor.primary))
                .accessibilityLabel("KVKK Aydınlatma Metni onayı (zorunlu)")

                Link("KVKK Aydınlatma Metni'ni incele", destination: AppConstants.kvkkURL)
                    .fontMeta()
                    .foregroundColor(AppColor.primary)

                if !viewModel.kvkkAccepted {
                    NoticeBanner(text: ErrorTexts.kvkk, style: .accent, icon: "exclamationmark.circle")
                }

                Text("Başvuru kaydınızda onay zamanınız (kvkk_consented_at) saklanır. 4904 sayılı Kanun gereği öğrencilerden ücret talep edilmez.")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var submitSection: some View {
        VStack(spacing: AppSpacing.md) {
            PrimaryButton(title: "Başvuruyu Gönder",
                          isLoading: viewModel.isLoading,
                          isEnabled: viewModel.canSubmit) {
                focusedField = nil
                Task { await viewModel.submit() }
            }

            if !viewModel.kvkkAccepted {
                Text("Devam etmek için KVKK onayını işaretle.")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
            }
        }
    }

    // MARK: - Başarı ekranı

    private func successView(_ result: ApplyResult) -> some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                ZStack {
                    Circle()
                        .fill(AppColor.success.opacity(0.12))
                        .frame(width: 96, height: 96)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 48, weight: .regular))
                        .foregroundColor(AppColor.success)
                }
                .accessibilityHidden(true)

                VStack(spacing: AppSpacing.sm) {
                    Text("Başvurun alındı! 🎉")
                        .fontScreenTitle()
                        .foregroundColor(AppColor.navy)
                        .multilineTextAlignment(.center)

                    Text("\(job.companyName ?? "İşletme") başvurunu inceleyecek. Durumunu Başvurularım sayfasından takip edebilirsin.")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let guardianLink = viewModel.guardianLink {
                    CardView(padding: AppSpacing.lg) {
                        VStack(alignment: .leading, spacing: AppSpacing.md) {
                            NoticeBanner(
                                text: "18 yaş altında olduğun için veli onayı gerekiyor. Aşağıdaki bağlantıyı veline gönder; onayladıktan sonra başvurun işleme alınacak.",
                                style: .accent,
                                icon: "person.2"
                            )

                            ShareLink(item: guardianLink,
                                      subject: Text("Stajyeri.net Veli Onayı"),
                                      message: Text("Merhaba, \(viewModel.fullName) için veli onayınızı bekliyoruz. Lütfen bağlantıya tıklayarak onaylayın.")) {
                                HStack {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 15, weight: .semibold))
                                    Text("Veli Onay Bağlantısını Paylaş")
                                        .fontCardTitle()
                                }
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 48)
                                .background(AppColor.accentSoft)
                                .foregroundColor(AppColor.accent)
                                .cornerRadius(AppRadius.md)
                            }
                            .accessibilityLabel("Veli onay bağlantısını paylaş")

                            Text(guardianLink.absoluteString)
                                .fontMeta()
                                .foregroundColor(AppColor.textFaint)
                                .lineLimit(2)
                        }
                    }
                }

                PrimaryButton(title: "Kapat") {
                    dismiss()
                }
            }
            .padding(AppSpacing.screen)
            .padding(.top, AppSpacing.xxxl)
        }
    }
}

struct ApplyView_Previews: PreviewProvider {
    static var previews: some View {
        ApplyView(job: JobPost(id: "1", title: "Örnek Staj İlanı"))
            .environmentObject(SessionManager.shared)
    }
}
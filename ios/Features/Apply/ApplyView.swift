//
//  ApplyView.swift
//  Stajyeri
//
//  Başvuru formu: ad soyad, telefon, doğum yılı, not; 18 yaş altıysa veli
//  bilgileri; KVKK onayı zorunlu. Akış ApplicationService içinde §4.4
//  sırasına göre uygulanır; 18 yaş altı başvurularda veli onay bağlantısı
//  ShareLink ile paylaşılabilir. ApplyViewModel'in tüm akışı aynen korunur;
//  yalnızca görsel katman yeni tasarım diline geçirilmiştir.
//
//  Yer sabitliği sözleşmesi (bkz. JobDetailView / ApplicationTrackingView):
//    • Üstte: Vazgeç (gri) · "Başvuru" · Gönder (teal, form eksikse pasif).
//    • Birincil eylem altta: BottomActionBar içinde tek BarPrimaryButton.
//    • Bölümler ListGroup ile; kutu/çizgi yok. 18 yaş altı bilgisi
//      CollapsibleSection ile gizlenir (3-4 aksiyon kuralı).
//

import SwiftUI
import UIKit

struct ApplyView: View {

    let job: JobPost

    @StateObject private var viewModel: ApplyViewModel
    @Environment(\.dismiss) private var dismiss

    /// Başarı ekranından "Benzer ilanları gör" → ilan tarayıcı.
    @State private var showBrowseJobs = false

    init(job: JobPost) {
        self.job = job
        _viewModel = StateObject(wrappedValue: ApplyViewModel(job: job))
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
            .navigationTitle("Başvuru")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $showBrowseJobs) {
                SimilarJobsBrowser()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if viewModel.successResult == nil {
                        Button("Vazgeç") { dismiss() }
                            .fontMeta()
                            .foregroundColor(AppColor.textMuted)
                            .frame(minWidth: 44, minHeight: 44)
                            .accessibilityLabel("Başvurudan vazgeç")
                    } else {
                        Button("Kapat") { dismiss() }
                            .fontMeta()
                            .foregroundColor(AppColor.textMuted)
                            .frame(minWidth: 44, minHeight: 44)
                            .accessibilityLabel("Kapat")
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    if viewModel.successResult == nil && SessionManager.shared.userId != nil {
                        Button("Gönder") {
                            submitForm()
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(isFormComplete ? AppColor.primary : AppColor.textFaint)
                        .frame(minWidth: 44, minHeight: 44)
                        .disabled(!isFormComplete || viewModel.isLoading)
                        .accessibilityLabel("Başvuruyu gönder")
                    }
                }
            }
        }
    }

    // MARK: - Form

    private var formView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                heroSection
                introNote

                if let errorMessage = viewModel.errorMessage {
                    NoticeBanner(text: errorMessage, style: .danger, icon: "exclamationmark.circle")
                        .padding(.horizontal, AppSpacing.md)
                }

                personalGroup
                noteGroup

                if viewModel.requiresGuardian {
                    guardianSection
                }

                legalGroup
                kvkkLink
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.bottomBar)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
    }

    // MARK: - İlan özeti + kısa açıklama

    private var heroSection: some View {
        HStack(spacing: AppSpacing.md) {
            CompanyLogoView(logoUrl: job.companyDetails?.logoUrl,
                            name: job.companyName,
                            size: 48,
                            cornerRadius: 13)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(job.title)
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(job.companyName ?? "İşletme")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppSpacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(job.title), \(job.companyName ?? "İşletme")")
    }

    private var introNote: some View {
        Text("Bilgilerin işletmeyle paylaşılacak. Kısa tutman başvurunu güçlendirir.")
            .fontBody()
            .foregroundColor(AppColor.textMuted)
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, AppSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("Bilgilerin işletmeyle paylaşılacak. Kısa tutman başvurunu güçlendirir.")
    }

    // MARK: - Kişisel bilgiler

    private var personalGroup: some View {
        ListGroup(header: "Kişisel bilgiler", footer: ageFooter) {
            FormFieldRow(icon: "person",
                         title: "Ad Soyad",
                         placeholder: "Adın ve soyadın",
                         text: $viewModel.fullName,
                         autocapitalization: .words,
                         textContentType: .name,
                         submitLabel: .next,
                         disableAutocorrection: true)

            ListDivider()

            FormFieldRow(icon: "phone",
                         title: "Telefon",
                         placeholder: "05XX XXX XX XX",
                         text: $viewModel.phone,
                         keyboardType: .phonePad,
                         textContentType: .telephoneNumber,
                         submitLabel: .next)

            ListDivider()

            FormFieldRow(icon: "calendar",
                         title: "Doğum Yılı",
                         placeholder: "Örn. 2008",
                         text: $viewModel.birthYearText,
                         keyboardType: .numberPad,
                         submitLabel: .next)
        }
    }

    /// Yaş bilgisi; 18 yaş altıysa veli gerekliliğini de hatırlatır.
    private var ageFooter: String? {
        guard let year = viewModel.birthYear, year >= 1900 else {
            return "Doğum yılın, veli gerekliliğini belirler."
        }
        let age = AppConstants.age(fromBirthYear: year)
        return viewModel.requiresGuardian
            ? "Yaşın: \(age). 18 yaş altında olduğun için veli bilgisi gerekli."
            : "Yaşın: \(age)."
    }

    // MARK: - İşletmeye notun (çok satırlı)

    private var noteGroup: some View {
        ListGroup(header: "İşletmeye notun",
                  footer: "Kendini tanıtan 2-3 cümle yeterli.") {
            NoteField(text: $viewModel.message,
                      placeholder: "Neden bu stajı istiyorsun? Kendinden kısaca bahset.")
                .padding(AppSpacing.sm)
        }
    }

    // MARK: - Veli bilgileri (18 yaş altı — kademeli açılım)

    private var guardianSection: some View {
        CollapsibleSection(title: "Veli bilgileri", systemImage: "person.2") {
            VStack(spacing: AppSpacing.sm) {
                NoticeBanner(text: ErrorTexts.guardianRequired,
                             style: .accent,
                             icon: "exclamationmark.shield")

                VStack(spacing: 0) {
                    FormFieldRow(icon: "person.2",
                                 title: "Veli Adı Soyadı",
                                 placeholder: "Velinin adı ve soyadı",
                                 text: $viewModel.guardianName,
                                 autocapitalization: .words,
                                 submitLabel: .next,
                                 disableAutocorrection: true)

                    ListDivider()

                    FormFieldRow(icon: "phone",
                                 title: "Veli Telefonu",
                                 placeholder: "05XX XXX XX XX",
                                 text: $viewModel.guardianPhone,
                                 keyboardType: .phonePad,
                                 submitLabel: .next)

                    ListDivider()

                    relationRow
                }
                .background(AppColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
            }
        }
    }

    private var relationRow: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Yakınlık derecesi")
                .fontMeta()
                .foregroundColor(AppColor.textSoft)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: AppSpacing.xs)],
                      spacing: AppSpacing.xs) {
                ForEach(viewModel.guardianRelations, id: \.self) { relation in
                    ChipView(title: relation,
                             isSelected: viewModel.guardianRelation == relation) {
                        viewModel.guardianRelation = relation
                    }
                }
            }
        }
        .padding(AppSpacing.md)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Velinin yakınlık derecesi")
    }

    // MARK: - Yasal onay

    private var legalGroup: some View {
        ListGroup(
            header: "Yasal onay",
            footer: "Başvuru kaydında onay zamanın saklanır. 4904 sayılı Kanun gereği öğrencilerden ücret talep edilmez."
        ) {
            FormToggleRow(icon: "hand.raised",
                          title: "KVKK onayı",
                          subtitle: "Kişisel verilerimin başvuru amacıyla işlenmesini kabul ediyorum.",
                          isOn: $viewModel.kvkkAccepted)
        }
    }

    private var kvkkLink: some View {
        Link("KVKK Aydınlatma Metni'ni incele", destination: AppConstants.kvkkURL)
            .fontMeta()
            .foregroundColor(AppColor.primary)
            .frame(minHeight: 44)
            .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Alt eylem çubuğu (tek birincil buton)

    private var bottomBar: some View {
        BottomActionBar {
            VStack(spacing: AppSpacing.xxs) {
                if !viewModel.kvkkAccepted {
                    Text("Devam etmek için KVKK onayını işaretle.")
                        .fontMeta()
                        .foregroundColor(AppColor.accent)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel("Devam etmek için KVKK onayını işaretle.")
                }

                BarPrimaryButton(title: "Başvuruyu Gönder",
                                 isEnabled: viewModel.canSubmit,
                                 isLoading: viewModel.isLoading) {
                    submitForm()
                }
            }
        }
    }

    // MARK: - Form bütünlüğü (üstteki "Gönder" için)

    /// Zorunlu alanlar doluysa üstteki "Gönder" aktif olur.
    /// Doğrulamaların kendisi ApplyViewModel.submit() içinde aynen çalışır.
    private var isFormComplete: Bool {
        let nameOK = !viewModel.fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let phoneOK = viewModel.phoneDigits.count >= 10

        guard let year = viewModel.birthYear,
              year >= 1900,
              year <= Calendar.current.component(.year, from: Date()) - 10 else {
            return false
        }
        guard nameOK, phoneOK, viewModel.kvkkAccepted else { return false }

        if viewModel.requiresGuardian {
            guard !viewModel.guardianName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  viewModel.guardianPhoneDigits.count >= 10 else {
                return false
            }
        }
        return true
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
                    .foregroundColor(AppColor.textStrong)
                    .multilineTextAlignment(.center)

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
                    Text("Başvurun Alındı")
                        .fontScreenTitle()
                        .foregroundColor(AppColor.textStrong)
                        .multilineTextAlignment(.center)

                    Text("\(job.companyName ?? "İşletme") başvurunu inceleyecek. Durumunu Başvurularım sayfasından takip edebilirsin.")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    if let applicationId = result.applicationId {
                        Text("Başvuru no: \(applicationId)")
                            .fontMeta()
                            .foregroundColor(AppColor.textFaint)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, AppSpacing.md)

                if let guardianLink = viewModel.guardianLink {
                    guardianLinkGroup(guardianLink)
                }

                PrimaryButton(title: "Benzer ilanları gör") {
                    showBrowseJobs = true
                }
                .padding(.horizontal, AppSpacing.md)
            }
            .padding(.top, AppSpacing.xxl)
            .padding(.bottom, AppSpacing.xxxl)
        }
    }

    /// 18 yaş altı başvurularda veli onay bağlantısı + Paylaş.
    private func guardianLinkGroup(_ link: URL) -> some View {
        ListGroup(header: "Veli onayı") {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text("18 yaş altında olduğun için veli onayı gerekiyor. Bağlantıyı veline gönder; onayladıktan sonra başvurun işleme alınacak.")
                    .fontBody()
                    .foregroundColor(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true)

                Text(link.absoluteString)
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
                    .lineLimit(2)

                ShareLink(item: link,
                          subject: Text("Stajyeri.net Veli Onayı"),
                          message: Text("Merhaba, \(viewModel.fullName) için veli onayınızı bekliyoruz. Lütfen bağlantıya tıklayarak onaylayın.")) {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Paylaş")
                            .fontAppButton()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(AppColor.accentSoft)
                    .foregroundColor(AppColor.accent)
                    .cornerRadius(AppRadius.md)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Veli onay bağlantısını paylaş")
            }
            .padding(AppSpacing.md)
        }
    }

    // MARK: - Gönderim (ApplyViewModel.submit() aynen korunur)

    private func submitForm() {
        resignKeyboard()
        Task { await viewModel.submit() }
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

// MARK: - Çok satırlı not alanı

/// AppTextField'in çok satırlı karşılığı: çerçevesiz, yumuşak dolgulu editör.
private struct NoteField: View {
    @Binding var text: String
    var placeholder: String = ""

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .fontBody()
                    .foregroundColor(AppColor.textFaint)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, AppSpacing.sm + AppSpacing.xxs)
                    .padding(.vertical, AppSpacing.sm + AppSpacing.xxs)
                    .accessibilityHidden(true)
            }

            TextEditor(text: $text)
                .fontBody()
                .foregroundColor(AppColor.textStrong)
                .frame(minHeight: 110)
                .scrollContentBackground(.hidden)
                .padding(AppSpacing.xxs)
                .accessibilityLabel("İşletmeye notun")
        }
        .background(AppColor.fill2)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
    }
}

// MARK: - İlan tarayıcı ("Benzer ilanları gör")

/// İlan listesi içeriği — JobListView'ın sekme kökü içindeki hâli.
private struct SimilarJobsBrowser: View {
    @StateObject private var viewModel = JobListViewModel()

    var body: some View {
        JobListContent(viewModel: viewModel)
            .navigationTitle("İlanlar")
            .jobDetailDestination()
    }
}

struct ApplyView_Previews: PreviewProvider {
    static var previews: some View {
        ApplyView(job: JobPost(id: "1", title: "Örnek Staj İlanı"))
            .environmentObject(SessionManager.shared)
    }
}
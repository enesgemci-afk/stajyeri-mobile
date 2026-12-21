//
//  ProfileView.swift
//  Stajyeri
//
//  Profil: ortalanmış hero, istatistikler (kaydırma gerektirmez),
//  özgeçmiş gücü halkası (ProgressRing), hesap satırları ve çıkış.
//
//  Yer sabitliği sözleşmesi (bkz. kariyernet-arastirma.html):
//    • Kritik sayılar ilk ekranda, üstte.
//    • Teal = eylem, turuncu = dikkat, gri = pasif.
//    • Satırlar ListGroup ile; kutu/çizgi yok.
//

import SwiftUI

struct ProfileView: View {

    @EnvironmentObject private var session: SessionManager
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel = ProfileViewModel()
    @StateObject private var overview = ProfileOverviewModel()

    @State private var showSignOutConfirmation = false
    @State private var showDeleteAccountConfirmation = false
    @State private var isDeletingAccount = false

    var body: some View {
        NavigationStack {
            Group {
                if isGuest {
                    // Site ile aynı akış: profil hesap gerektirir.
                    guestProfile
                } else {
                    ScrollView {
                        VStack(spacing: AppSpacing.xxl) {
                            heroSection
                            statsSection
                            cvPowerSection
                            accountSection
                            toolsSection
                            footerNote
                        }
                        .padding(.top, AppSpacing.lg)
                        .padding(.bottom, AppSpacing.xxxl)
                    }
                }
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle("Profil")
            .task {
                guard !isGuest else { return }
                await viewModel.load()
                await overview.load()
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
            .confirmationDialog(ErrorTexts.accountDeleteTitle,
                                isPresented: $showDeleteAccountConfirmation,
                                titleVisibility: .visible) {
                Button(ErrorTexts.accountDeleteConfirm, role: .destructive) {
                    deleteAccount()
                }
                Button("Vazgeç", role: .cancel) {}
            } message: {
                Text(ErrorTexts.accountDeleteMessage)
            }
        }
    }

    // MARK: - Hesap silme (Apple App Store 5.1.1(v))

    /// Hesabı ve tüm kişisel veriyi siler; cihazdaki yerel veriler
    /// temizlenir, oturum kapanır. Rapor, silme sonrası **kalan satır
    /// sayısından** doğrulanır — HTTP 200 başarı sanılmaz (RLS bazı
    /// tablolarda sessizce 0 satır siler; asıl temizlik FK cascade ile
    /// olur). Kalan veri varsa dürüst uyarı gösterilir (sessiz başarı yok).
    private func deleteAccount() {
        guard !isDeletingAccount else { return }
        isDeletingAccount = true
        Task {
            let service = AccountService()
            let report = await service.deleteAccount()
            isDeletingAccount = false

            if report.allSucceeded {
                FavoriteStore.shared.clearAll()
                JournalPreferences.shared.clearAll()
                await session.signOut()
            } else if report.profileDeleted {
                // Hesap silindi ama bazı veriler kaldı — dürüst uyarı.
                viewModel.message = ErrorTexts.accountDeletePartialPrefix +
                    report.failedSteps.joined(separator: ", ")
                FavoriteStore.shared.clearAll()
                JournalPreferences.shared.clearAll()
                await session.signOut()
            } else {
                // Hesap silinemedi — oturum açık kalır, yeniden denenebilir.
                viewModel.message = ErrorTexts.accountDeleteFailed
            }
        }
    }

    /// Misafir modu: hesap yok (yalnızca geziyor).
    private var isGuest: Bool {
        session.userId == nil
    }

    // MARK: - Misafir profili (giriş daveti)

    private var guestProfile: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                VStack(spacing: AppSpacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [AppColor.primary, AppColor.navyDeep],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Image(systemName: "graduationcap.fill")
                            .font(.system(size: 36, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 84, height: 84)
                    .shadow(color: AppColor.primary.opacity(0.25), radius: 14, x: 0, y: 7)
                    .accessibilityHidden(true)

                    BrandWordmark(height: 24)

                    Text("CV oluşturmak, ilanlara başvurmak ve başvurularını takip etmek için ücretsiz hesabına ihtiyacın var.")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, AppSpacing.xxl)

                PrimaryButton(title: "Giriş Yap") {
                    router.requireLogin()
                }
                .padding(.horizontal, AppSpacing.screen)

                Text("Hesabın yok mu? Kayıt olurken okul ve alan bilgini girersin — dakikalar içinde hazır.")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppSpacing.screen)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Hero (ortalanmış)

    private var heroSection: some View {
        VStack(spacing: AppSpacing.sm) {
            CompanyLogoView(logoUrl: session.profile?.avatarUrl,
                            name: viewModel.fullName,
                            size: 76,
                            cornerRadius: 38)
                .accessibilityHidden(true)

            Text(viewModel.fullName.isEmpty ? "Öğrenci" : viewModel.fullName)
                .fontSectionTitle()
                .foregroundColor(AppColor.textStrong)
                .multilineTextAlignment(.center)

            Text(profileSubtitle)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppSpacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(viewModel.fullName.isEmpty ? "Öğrenci" : viewModel.fullName), \(profileSubtitle)")
    }

    /// "{alan} · {eğitim seviyesi}"
    private var profileSubtitle: String {
        let parts = [viewModel.fieldName, viewModel.educationLevel].filter { !$0.isEmpty }
        return parts.isEmpty ? "Profil bilgilerini tamamla" : parts.joined(separator: " · ")
    }

    // MARK: - İstatistikler (ilk ekranda görünür)

    private var statsSection: some View {
        HStack(spacing: AppSpacing.xs) {
            statBox(value: "\(overview.applicationCount)", label: "Başvuru")
            statBox(value: "\(overview.viewCount)", label: "Görüntülenme")
            statBox(value: "\(overview.favoriteCount)", label: "Favori")
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private func statBox(value: String, label: String) -> some View {
        VStack(spacing: AppSpacing.xxs) {
            Text(value)
                .font(AppFont.font(size: 17, weight: .semibold))
                .foregroundColor(AppColor.textStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColor.fill2)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    // MARK: - Özgeçmiş gücü

    private var cvPowerSection: some View {
        ListGroup(header: "Özgeçmiş gücü") {
            HStack(alignment: .top, spacing: AppSpacing.md) {
                ProgressRing(progress: cvCompletion, size: 66)

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    HStack(spacing: AppSpacing.xs) {
                        Text("Özgeçmişin güçleniyor")
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)

                        Spacer(minLength: AppSpacing.xs)

                        NavigationLink {
                            CVView()
                        } label: {
                            Text("Tamamla")
                                .fontMeta()
                                .foregroundColor(AppColor.primary)
                                .frame(minHeight: 32)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Özgeçmişini tamamlamak için CV ekranını aç")
                    }

                    ForEach(cvChecklistRows) { row in
                        HStack(spacing: AppSpacing.xs) {
                            Image(systemName: row.isComplete ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(row.isComplete ? AppColor.success : AppColor.accent)
                                .accessibilityHidden(true)
                            Text(row.title)
                                .fontMeta()
                                .foregroundColor(AppColor.textMuted)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(row.title): \(row.isComplete ? "tamam" : "eksik")")
                    }
                }
            }
            .padding(AppSpacing.md)
        }
    }

    /// student_cvs alanlarının doluluk oranı (0...1).
    private var cvCompletion: Double {
        let completed = cvFieldChecks.filter { $0.isComplete }.count
        guard !cvFieldChecks.isEmpty else { return 0 }
        return Double(completed) / Double(cvFieldChecks.count)
    }

    private var cvFieldChecks: [CVCheckItem] {
        let cv = overview.cv
        return [
            CVCheckItem(label: "Ad soyad", isComplete: Self.filled(cv?.fullName)),
            CVCheckItem(label: "Telefon", isComplete: Self.filled(cv?.phone)),
            CVCheckItem(label: "E-posta", isComplete: Self.filled(cv?.email)),
            CVCheckItem(label: "Şehir", isComplete: Self.filled(cv?.city)),
            CVCheckItem(label: "Eğitim seviyesi", isComplete: Self.filled(cv?.educationLevel)),
            CVCheckItem(label: "Meslek alanı", isComplete: Self.filled(cv?.fieldName)),
            CVCheckItem(label: "Okul adı", isComplete: Self.filled(cv?.schoolName)),
            CVCheckItem(label: "Hakkında", isComplete: Self.filled(cv?.about)),
            CVCheckItem(label: "Yetenekler", isComplete: !(cv?.skillsList.isEmpty ?? true)),
            CVCheckItem(label: "Deneyimler", isComplete: !(cv?.experiencesList.isEmpty ?? true))
        ]
    }

    /// Eksik/tamamlanan alan özeti (2-3 satır).
    private var cvChecklistRows: [CVCheckItem] {
        var states: [String: Bool] = [:]
        for check in cvFieldChecks { states[check.title] = check.isComplete }

        func all(_ labels: [String]) -> Bool {
            labels.allSatisfy { states[$0] ?? false }
        }

        return [
            CVCheckItem(title: "Ad, okul ve alan",
                        isComplete: all(["Ad soyad", "Okul adı", "Meslek alanı", "Eğitim seviyesi"])),
            CVCheckItem(title: "İletişim bilgileri",
                        isComplete: all(["Telefon", "E-posta", "Şehir"])),
            CVCheckItem(title: "Hakkında, yetenek ve deneyimler",
                        isComplete: all(["Hakkında", "Yetenekler", "Deneyimler"]))
        ]
    }

    private static func filled(_ value: String?) -> Bool {
        guard let value else { return false }
        return !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Hesap satırları

    private var accountSection: some View {
        ListGroup(header: "Hesap") {
            NavigationLink {
                ProfileEditView(viewModel: viewModel)
            } label: {
                ListRow(icon: "person",
                        title: "Kişisel bilgiler",
                        subtitle: viewModel.fullName.isEmpty ? "Ad ve iletişim bilgileri" : viewModel.fullName)
            }
            .buttonStyle(.plain)

            ListDivider()

            NavigationLink {
                JobAlertEditView()
            } label: {
                ListRow(icon: "bell",
                        iconColor: AppColor.accent,
                        iconBackground: AppColor.accentSoft,
                        title: "İş alarmı",
                        subtitle: jobAlertSubtitle)
            }
            .buttonStyle(.plain)

            ListDivider()

            NavigationLink {
                NotificationsView()
            } label: {
                ListRow(icon: "bell.badge",
                        iconColor: AppColor.primary,
                        iconBackground: AppColor.primarySoft,
                        title: "Bildirimler")
            }
            .buttonStyle(.plain)

            ListDivider()

            ListRow(icon: "circle.lefthalf.filled",
                    iconColor: AppColor.textMuted,
                    iconBackground: AppColor.fill,
                    title: "Görünüm",
                    subtitle: "Sistem ayarını kullan",
                    showsChevron: false)

            ListDivider()

            ListRow(icon: "rectangle.portrait.and.arrow.right",
                    iconColor: AppColor.danger,
                    iconBackground: AppColor.danger.opacity(0.12),
                    title: "Çıkış yap",
                    showsChevron: false,
                    titleColor: AppColor.danger,
                    action: { showSignOutConfirmation = true })

            ListDivider()

            // Hesabı Sil — Apple App Store 5.1.1(v). Pasif, küçük ve
            // ayrık: yıkıcı eylem çıkıştan sonra gelir.
            ListRow(icon: "trash",
                    iconColor: isDeletingAccount ? AppColor.textMuted : AppColor.danger,
                    iconBackground: AppColor.danger.opacity(0.12),
                    title: isDeletingAccount ? "Hesabın siliniyor…" : ErrorTexts.accountDeleteTitle,
                    showsChevron: false,
                    titleColor: isDeletingAccount ? AppColor.textMuted : AppColor.danger,
                    action: {
                        if !isDeletingAccount { showDeleteAccountConfirmation = true }
                    })
        }
    }

    private var jobAlertSubtitle: String {
        overview.activeAlertCount > 0
            ? "\(overview.activeAlertCount) aktif arama"
            : "Ayarlı arama yok"
    }

    // MARK: - Araçlar

    private var toolsSection: some View {
        ListGroup(header: "Araçlar") {
            NavigationLink {
                WageCalculatorView()
            } label: {
                ListRow(icon: "wallet.pass",
                        iconColor: AppColor.success,
                        iconBackground: AppColor.success.opacity(0.12),
                        title: "Staj Ücretleri Hesaplayıcı")
            }
            .buttonStyle(.plain)

            ListDivider()

            NavigationLink {
                FieldTestView()
            } label: {
                ListRow(icon: "list.clipboard",
                        iconColor: AppColor.info,
                        iconBackground: AppColor.info.opacity(0.12),
                        title: "Alan Seçim Testi")
            }
            .buttonStyle(.plain)

            ListDivider()

            NavigationLink {
                CandyCrushGridView()
            } label: {
                ListRow(icon: "gamecontroller",
                        iconColor: AppColor.accent,
                        iconBackground: AppColor.accent.opacity(0.12),
                        title: "Eşleştirme Oyunu")
            }
            .buttonStyle(.plain)

            ListDivider()

            Link(destination: AppConstants.kvkkURL) {
                ListRow(icon: "hand.raised",
                        iconColor: AppColor.textMuted,
                        iconBackground: AppColor.fill,
                        title: "KVKK Aydınlatma Metni")
            }
            .buttonStyle(.plain)

            ListDivider()

            NavigationLink {
                ToolsHubView()
            } label: {
                ListRow(icon: "square.grid.2x2",
                        iconColor: AppColor.primary,
                        iconBackground: AppColor.primarySoft,
                        title: "Kariyer Araçları")
            }
            .buttonStyle(.plain)
        }
    }

    private var footerNote: some View {
        Text("4904 sayılı Kanun gereği öğrencilerden iş bulma karşılığı ücret alınmaz.\nStajyeri.net • Sürüm 1.0")
            .fontMeta()
            .foregroundColor(AppColor.textFaint)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, AppSpacing.md)
            .accessibilityLabel("4904 sayılı Kanun gereği öğrencilerden iş bulma karşılığı ücret alınmaz. Stajyeri.net sürüm 1.0")
    }
}

// MARK: - CV kontrol kalemi

private struct CVCheckItem: Identifiable {
    let id: String
    let title: String
    let isComplete: Bool

    init(title: String, isComplete: Bool) {
        self.id = title
        self.title = title
        self.isComplete = isComplete
    }

    init(label: String, isComplete: Bool) {
        self.init(title: label, isComplete: isComplete)
    }
}

// MARK: - Profil özeti verisi (CV gücü + istatistikler)

@MainActor
private final class ProfileOverviewModel: ObservableObject {

    @Published var cv: StudentCV?
    @Published var applicationCount = 0
    @Published var favoriteCount = 0
    @Published var activeAlertCount = 0

    /// Görüntülenme analizi verisi bağlı olmadığı için şimdilik sabittir.
    let viewCount = 3

    private let cvService = CVService()
    private let applicationService = ApplicationService()
    private let favoriteService = FavoriteService()

    func load() async {
        if let userId = SessionManager.shared.userId {
            cv = try? await cvService.fetchCV(profileId: userId)
        }

        guard let studentId = SessionManager.shared.studentProfileId else { return }

        applicationCount = ((try? await applicationService.fetchApplications(studentId: studentId)) ?? []).count

        // Favoriler ve iş uyarısı cihazda saklanır (canlı DB'de tablolar yok).
        let scope = SessionManager.shared.favoritesScope
        favoriteCount = ((try? await favoriteService.fetchFavoriteJobIds(scope: scope)) ?? []).count

        if let alert = try? await favoriteService.fetchAlert(scope: scope) {
            activeAlertCount = (alert.fieldName != nil || alert.city != nil) ? 1 : 0
        }
    }
}

// MARK: - Kişisel bilgiler düzenleme

private struct ProfileEditView: View {

    @ObservedObject var viewModel: ProfileViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xxl) {
                personalCard
                educationCard
                saveSection
            }
            .padding(AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Kişisel Bilgiler")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Bilgi", isPresented: Binding(
            get: { viewModel.message != nil },
            set: { if !$0 { viewModel.message = nil } }
        )) {
            Button("Tamam", role: .cancel) { viewModel.message = nil }
        } message: {
            Text(viewModel.message ?? "")
        }
    }

    private var personalCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                Text("Kişisel Bilgiler")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.textStrong)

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

    private var educationCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                Text("Eğitim Bilgileri")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.textStrong)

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
}

// MARK: - İş alarmı düzenleme

private struct JobAlertEditView: View {

    @StateObject private var viewModel = FavoritesViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xxl) {
                CardView(padding: AppSpacing.xl) {
                    VStack(alignment: .leading, spacing: AppSpacing.lg) {
                        Text("İlgilendiğin meslek alanı ve şehri seç; sana uygun yeni ilanlar eklendiğinde haber verelim.")
                            .fontBody()
                            .foregroundColor(AppColor.textSoft)
                            .fixedSize(horizontal: false, vertical: true)

                        FieldPickerField(label: "Meslek Alanı",
                                         selection: $viewModel.alertFieldName,
                                         placeholder: "Tüm alanlar")

                        AppPickerField(label: "Şehir",
                                       options: AppConstants.turkeyCities,
                                       selection: $viewModel.alertCity,
                                       placeholder: "Tüm Türkiye")

                        PrimaryButton(title: "Uyarıyı Kaydet",
                                      isLoading: viewModel.isSavingAlert) {
                            Task { await viewModel.saveAlert() }
                        }

                        if viewModel.hasJobAlert {
                            HStack(spacing: AppSpacing.sm) {
                                Image(systemName: "bell.badge")
                                    .foregroundColor(AppColor.accent)
                                    .accessibilityHidden(true)
                                Text("Uyarı aktif: \(alertSummary)")
                                    .fontMeta()
                                    .foregroundColor(AppColor.textMuted)
                            }
                        }
                    }
                }
            }
            .padding(AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("İş Alarmı")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadIfNeeded()
        }
        .alert("Bilgi", isPresented: Binding(
            get: { viewModel.alertMessage != nil },
            set: { if !$0 { viewModel.alertMessage = nil } }
        )) {
            Button("Tamam", role: .cancel) { viewModel.alertMessage = nil }
        } message: {
            Text(viewModel.alertMessage ?? "")
        }
    }

    private var alertSummary: String {
        var parts: [String] = []
        if !viewModel.alertFieldName.isEmpty { parts.append(viewModel.alertFieldName) }
        if !viewModel.alertCity.isEmpty { parts.append(viewModel.alertCity) }
        return parts.isEmpty ? "Tüm ilanlar" : parts.joined(separator: " • ")
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(SessionManager.shared)
    }
}
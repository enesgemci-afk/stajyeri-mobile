//
//  HomeView.swift
//  Stajyeri
//
//  Ana Sayfa — YER SABİTLİĞİ SÖZLEŞMESİ §1, §4.
//  Düzen (kariyernet-arastirma.html "Ana Sayfa" mockup'ı):
//    a) Üst alan: avatar (sol üst) + bildirim zili (sağ üst, rozetli)
//    b) Large Title "Merhaba, {ad}" + "Alanına uygun X yeni ilan var."
//    c) Arama — TEK alan; tıklayınca İlanlar sekmesine gider
//    d) Özgeçmiş gücü — ProgressRing + eksik alan ipucu → Profil sekmesi
//    e) Sana özel — son 6 ilan (JobRowView: hızlı başvuru + rozetler)
//    f) Araçlar — 2 kart (Staj Ücretleri, Alan Seçim Testi)
//  Aksiyonlar: Ara · İlan aç · Hızlı başvur · Araç seç (fazlası yok).
//

import SwiftUI

struct HomeView: View {

    @EnvironmentObject private var session: SessionManager
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel = HomeViewModel()

    // MARK: - Özgeçmiş gücü

    @State private var cvProgress: Double = 0
    @State private var cvHint = "Özgeçmişini oluşturunca hızlı başvuru açılır."

    // MARK: - Alanına uygun yeni ilan sayısı (son 30 gün)

    @State private var matchingNewCount = 0
    @State private var didLoadInsights = false

    // MARK: - Hızlı başvuru

    @State private var applyJob: JobPost?
    @State private var showLoginAlert = false

    private let cvService = CVService()
    private let jobService = JobService()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    topBar
                    titleBlock
                    searchButton
                    cvPowerSection
                    featuredSection
                    toolsSection
                }
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, AppSpacing.bottomBar)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationDestination(for: JobPost.self) { job in
                JobDetailView(job: job)
            }
            .sheet(item: $applyJob) { job in
                ApplyView(job: job)
            }
            .alert("Giriş Gerekli", isPresented: $showLoginAlert) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text("Hızlı başvuru yapabilmek için hesabınla giriş yapmalısın.")
            }
            .task {
                await viewModel.loadIfNeeded()
                await loadInsights()
            }
        }
    }

    // MARK: - a) Üst alan: avatar + bildirim zili

    private var topBar: some View {
        HStack(spacing: AppSpacing.md) {
            Button {
                router.openProfile()
            } label: {
                CompanyLogoView(logoUrl: nil,
                                name: session.profile?.fullName,
                                size: 42,
                                cornerRadius: 21)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profil sekmesini aç")

            Spacer()

            NavigationLink {
                NotificationsView()
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColor.textStrong)
                        .frame(minWidth: 44, minHeight: 44)

                    if session.unreadNotificationCount > 0 {
                        Text(session.unreadNotificationCount > 9 ? "9+" : "\(session.unreadNotificationCount)")
                            .fontTag()
                            .foregroundColor(.white)
                            .frame(minWidth: 18, minHeight: 18)
                            .background(AppColor.accent)
                            .clipShape(Circle())
                            .offset(x: 8, y: 2)
                    }
                }
            }
            .accessibilityLabel(session.unreadNotificationCount > 0
                                ? "Bildirimler, \(session.unreadNotificationCount) okunmamış"
                                : "Bildirimler")
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - b) Large Title + karşılama

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text(greeting)
                .fontScreenTitle()
                .foregroundColor(AppColor.textStrong)

            Text(newJobsLine)
                .fontBody()
                .foregroundColor(AppColor.textSoft)
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    private var greeting: String {
        if let name = session.profile?.fullName, !name.isEmpty {
            let firstName = name.split(separator: " ").first.map(String.init) ?? name
            return "Merhaba, \(firstName)"
        }
        return "Merhaba, Öğrenci"
    }

    private var newJobsLine: String {
        if let field = session.studentProfile?.fieldName, !field.isEmpty {
            return "Alanına uygun \(matchingNewCount) yeni ilan var."
        }
        return "Son 30 günde \(matchingNewCount) yeni ilan var."
    }

    // MARK: - c) Arama (tek alan → İlanlar sekmesi)

    private var searchButton: some View {
        Button {
            router.openJobs()
        } label: {
            SearchField(placeholder: "İlan, işletme veya alan ara...",
                        text: .constant(""))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, AppSpacing.screen)
        .accessibilityLabel("İlanlarda ara")
    }

    // MARK: - d) Özgeçmiş gücü

    private var cvPowerSection: some View {
        ListGroup(header: "Özgeçmiş Gücü") {
            Button {
                router.openProfile()
            } label: {
                HStack(spacing: AppSpacing.md) {
                    ProgressRing(progress: cvProgress, size: 66, lineWidth: 8)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                        Text("Özgeçmişin %\(Int(cvProgress * 100)) dolu")
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)

                        Text(cvHint)
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: AppSpacing.xs)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppColor.textFaint)
                        .accessibilityHidden(true)
                }
                .padding(AppSpacing.md)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Özgeçmişin yüzde \(Int(cvProgress * 100)) dolu. \(cvHint)")
            .accessibilityAddTraits(.isButton)
        }
    }

    // MARK: - e) Sana özel (son 6 ilan)

    private var featuredSection: some View {
        ListGroup(header: "Sana Özel") {
            switch viewModel.loadState {
            case .idle, .loading:
                VStack(spacing: AppSpacing.md) {
                    ForEach(0..<2, id: \.self) { _ in
                        SkeletonBlock(height: 96, cornerRadius: AppRadius.md)
                    }
                }
                .padding(AppSpacing.md)

            case .failed(let message):
                ErrorStateView(title: "İlanlar yüklenemedi", message: message) {
                    Task { await viewModel.load() }
                }

            case .loaded(let jobs):
                if jobs.isEmpty {
                    EmptyStateView(
                        icon: "briefcase",
                        title: "Henüz ilan yok",
                        message: "Yeni staj ilanları eklendiğinde burada göreceksin."
                    )
                } else {
                    ForEach(Array(jobs.enumerated()), id: \.element.id) { index, job in
                        JobRowView(job: job,
                                   socialProof: JobRowView.socialProof(at: index)) {
                            if session.userId == nil {
                                showLoginAlert = true
                            } else {
                                applyJob = job
                            }
                        }
                        if index < jobs.count - 1 {
                            ListDivider()
                        }
                    }
                }
            }
        }
    }

    // MARK: - f) Araçlar (2 kart)

    private var toolsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("ARAÇLAR")
                .fontTag()
                .foregroundColor(AppColor.textSoft)
                .padding(.horizontal, AppSpacing.screen)

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: AppSpacing.sm),
                GridItem(.flexible(), spacing: AppSpacing.sm)
            ], spacing: AppSpacing.sm) {
                NavigationLink {
                    WageCalculatorView()
                } label: {
                    ToolTile(icon: "wallet.pass",
                             title: "Staj Ücretleri",
                             subtitle: "Ne kadar alırım? Hesapla")
                }
                .buttonStyle(.plain)

                NavigationLink {
                    FieldTestView()
                } label: {
                    ToolTile(icon: "list.clipboard",
                             title: "Alan Seçim Testi",
                             subtitle: "6 soruda sana uygun alanı keşfet")
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, AppSpacing.screen)
        }
    }

    // MARK: - Veri: özgeçmiş tamamlanma + eşleşen ilan sayısı

    @MainActor
    private func loadInsights() async {
        guard !didLoadInsights else { return }
        didLoadInsights = true

        // Son 30 günde, öğrencinin alanına uygun ilan sayısı
        let field = session.studentProfile?.fieldName
        matchingNewCount = (try? await jobService.fetchRecentJobs(lastDays: 30,
                                                                  fieldName: field,
                                                                  limit: 100))?.count ?? 0

        // Özgeçmiş tamamlanma oranı (student_cvs → 10 alan)
        if let userId = session.userId,
           let cv = try? await cvService.fetchCV(profileId: userId) {
            applyCV(cv)
        }
    }

    private func applyCV(_ cv: StudentCV) {
        var filled = 0
        var missing: [String] = []

        func check(_ isFilled: Bool, _ label: String) {
            if isFilled {
                filled += 1
            } else {
                missing.append(label)
            }
        }

        check(cv.fullName?.isEmpty == false, "Ad Soyad")
        check(cv.phone?.isEmpty == false, "Telefon")
        check(cv.email?.isEmpty == false, "E-posta")
        check(cv.city?.isEmpty == false, "Şehir")
        check(cv.educationLevel?.isEmpty == false, "Eğitim Seviyesi")
        check(cv.fieldName?.isEmpty == false, "Alan")
        check(cv.schoolName?.isEmpty == false, "Okul")
        check(cv.about?.isEmpty == false, "Hakkımda")
        check(!(cv.skills ?? []).isEmpty, "Yetenekler")
        check(!(cv.experiences ?? []).isEmpty, "Deneyimler")

        cvProgress = Double(filled) / 10.0

        if missing.isEmpty {
            cvHint = "Özgeçmişin tamamlandı — hızlı başvuru açık."
        } else if missing.contains("Deneyimler") {
            cvHint = "\(missing.count) alan eksik. Deneyim alanını doldurunca hızlı başvuru açılır."
        } else {
            cvHint = "\(missing.count) alan eksik: \(missing.joined(separator: ", "))"
        }
    }
}

// MARK: - Araç kartı (2 sütunlu ızgara)

private struct ToolTile: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        CardView(padding: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .fill(AppColor.primarySoft)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                }
                .frame(width: 40, height: 40)
                .accessibilityHidden(true)

                Text(title)
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)
                    .lineLimit(1)

                Text(subtitle)
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title). \(subtitle)")
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(SessionManager.shared)
            .environmentObject(AppRouter())
    }
}
//
//  HomeView.swift
//  Stajyeri
//
//  Ana Sayfa — YER SABİTLİĞİ SÖZLEŞMESİ §1, §4.
//  Düzen (stajyeri.net ana sayfası ile aynı yönde):
//    a) Üst alan: avatar + bildirim zili (üye) / marka + Giriş (misafir)
//    b) Large Title — üye: "Merhaba, {ad}" / misafir: site hero başlığı
//    c) Arama — TEK alan; tıklayınca İlanlar sekmesine gider
//    d) Misafir: site istatistik şeridi (41 alan · %30–50 ücret · 4+1)
//    e) Üye: Özgeçmiş gücü — ProgressRing + eksik alan ipucu
//    f) Öne Çıkan İlanlar (üye: "Sana Özel") — JobRowView
//    g) Kariyer Araçları — 3 kart + 4904 ücretsizlik notu (site ile aynı)
//    h) MESEM rehberi — site içerik kartı (kademeli açılım)
//  Aksiyonlar: Ara · İlan aç · Hızlı başvur · Araç seç (fazlası yok).
//

import SwiftUI

struct HomeView: View {

    @EnvironmentObject private var session: SessionManager
    @EnvironmentObject private var router: AppRouter
    @StateObject private var viewModel = HomeViewModel()

    /// Misafir modu: hesap yok (yalnızca geziyor).
    private var isGuest: Bool {
        session.userId == nil
    }

    // MARK: - Özgeçmiş gücü

    @State private var cvProgress: Double = 0
    @State private var cvHint = "Özgeçmişini oluşturunca hızlı başvuru açılır."

    // MARK: - Alanına uygun yeni ilan sayısı (son 30 gün)

    @State private var matchingNewCount = 0
    @State private var didLoadInsights = false

    // MARK: - Meslek seçimi rehberi sheet'i

    @State private var showProfessionGuide = false

    // MARK: - Hızlı başvuru

    @State private var applyJob: JobPost?

    private let cvService = CVService()
    private let jobService = JobService()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    topBar
                    titleBlock
                    searchButton
                    if isGuest {
                        guestStatsSection
                    } else {
                        cvPowerSection
                    }
                    featuredSection
                    toolsSection
                    mesemSection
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
            .task {
                await viewModel.loadIfNeeded()
                await loadInsights()
            }
        }
    }

    // MARK: - a) Üst alan: üye → avatar + zil / misafir → marka + Giriş

// MARK: - y) Meslek seçimi rehberi (yeni: kartlı özet + kademeli açılım)

    private var topBar: some View {
        HStack(spacing: AppSpacing.md) {
            if isGuest {
                // Misafir: gerçek marka logosu + giriş daveti (site üst çubuğu gibi).
                HStack(spacing: AppSpacing.xs) {
                    BrandMark(size: 32)
                    BrandWordmark(height: 20)
                }

                Spacer()

                Button {
                    router.requireLogin()
                } label: {
                    Text("Giriş Yap")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.xs + 2)
                        .background(AppColor.primary)
                        .clipShape(Capsule())
                }
                .accessibilityLabel("Giriş yap veya hesap oluştur")
            } else {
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
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - b) Large Title + görselKarışkar karşılama

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack {
                Text(greeting)
                    .fontScreenTitle()
                    .foregroundColor(AppColor.textStrong)

                Spacer()

                // Meslek seviyesi badge (misafir için giriş daveti)
                if isGuest {
                    BadgePill(text: "Meslek Seç", background: AppColor.primary) {
                        router.openProfessionGuide()
                    }
                    .accessibilityLabel("Meslek seçimi rehberi aç")
                }
            }

            Text(newJobsLine)
                .fontBody()
                .foregroundColor(AppColor.textSoft)
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    /// Site hero'su (misafir) veya kişisel karşılama (üye).
    private var greeting: String {
        if isGuest {
            return "Geleceğin mesleğini\nsahada öğren"
        }
        if let name = session.profile?.fullName, !name.isEmpty {
            let firstName = name.split(separator: " ").first.map(String.init) ?? name
            return "Merhaba, \(firstName)"
        }
        return "Merhaba, Öğrenci"
    }

    private var newJobsLine: String {
        if isGuest {
            return "3308 sayılı Kanun güvencesiyle onaylı işletmelerde stajını bul."
        }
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

    // MARK: - d) Misafir: improved statistic bar + profession guide

    /// Misafir ekranı için görsel statistic bar + meslek seçimi gateway.
    private var guestStatsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            // Önceki istatistikler yatay satıra alınıyor (isteğe bağlı).
            HStack(spacing: AppSpacing.sm) {
                GuestStatTile(value: "41", label: "Meslek\nalanı")
                GuestStatTile(value: "%30–50", label: "Garantili\nöğrenci ücreti")
                GuestStatTile(value: "4+1", label: "İşletme +\nokul modeli")
            }

            // Meslek seçimi çağrısı — öğrenciye "hangi alanı seçmelisin?" yönlendiriyor.
            Button {
                showProfessionGuide = true
            } label: {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Meslek Seçimi Rehberi")
                        .fontTag()
                        .foregroundColor(.white)
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.xs + 2)
                .background(AppColor.primary)
                .clipShape(Capsule())
            }
            .accessibilityLabel("Meslek seçimi rehberi — hangi mesleği seçmeliyim")
            .sheet(isPresented: $showProfessionGuide) {
                ProfessionGuideView()
            }
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - d) Üye: Özgeçmiş gücü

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

    // MARK: - e) Öne Çıkan İlanlar (üye: Sana Özel)

    private var featuredSection: some View {
        ListGroup(header: isGuest ? "Öne Çıkan İlanlar" : "Sana Özel") {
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
                            if isGuest {
                                router.requireLogin()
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

    // MARK: - f) Kariyer Araçları (site ile aynı: giriş gerektirmez)

    private var toolsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text("KARİYER ARAÇLARI")
                    .fontTag()
                    .foregroundColor(AppColor.textSoft)
                Text("Giriş yapmana gerek yok — hemen dene.")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
            }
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
                             subtitle: "3308 haklarını hesapla")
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

                if isGuest {
                    // CV hesap gerektirir; misafir için giriş daveti.
                    Button {
                        router.requireLogin()
                    } label: {
                        ToolTile(icon: "doc.badge.plus",
                                 title: "CV Oluştur",
                                 subtitle: "Dakikalar içinde stajyer CV'si")
                    }
                    .buttonStyle(.plain)
                } else {
                    NavigationLink {
                        CVView()
                    } label: {
                        ToolTile(icon: "doc.badge.plus",
                                 title: "CV Oluştur",
                                 subtitle: "Dakikalar içinde stajyer CV'si")
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppSpacing.screen)

            // Site notu: 4904 — tüm araçlar ücretsiz.
            Text("4904 sayılı kanun gereğince öğrencilerden iş bulma karşılığında ücret alınmaz — tüm araçlar ücretsizdir.")
                .fontMeta()
                .foregroundColor(AppColor.textFaint)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, AppSpacing.screen)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - g) MESEM rehberi (site içerik kartı)

    private var mesemSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("MESEM NEDİR?")
                .fontTag()
                .foregroundColor(AppColor.textSoft)
                .padding(.horizontal, AppSpacing.screen)

            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.md) {
                    MesemStat(value: "41", label: "Meslek alanı")
                    MesemStat(value: "4+1", label: "İşletme + okul")
                    MesemStat(value: "%30–50", label: "Ücret tabanı")
                    MesemStat(value: "12 ay", label: "Kesintisiz eğitim")
                }

                CollapsibleSection(title: "MESEM nedir, nasıl başvurulur?",
                                   systemImage: "book") {
                    Text("MESEM (Mesleki Eğitim Merkezi), haftada 4 gün işletmede çalışıp 1 gün okula giderek mesleği sahada öğrendiğin, çırak olarak ücret aldığın resmî eğitim modelidir. Kimler başvurabilir, kayıt şartları neler, kalfalık ve ustalık belgesi nasıl alınır — hepsi tek rehberde.")
                        .fontBody()
                        .foregroundColor(AppColor.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, AppSpacing.md)
                }
            }
            .padding(AppSpacing.md)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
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

private struct ToolTile: View {    let icon: String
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

// MARK: - Misafir istatistik kartı (site hero şeridi)

private struct GuestStatTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: AppSpacing.xxs) {
            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(AppColor.primary)
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColor.primarySoft.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value), \(label.replacingOccurrences(of: "\n", with: " "))")
    }
}

// MARK: - MESEM rehberi istatistiği (site: 41 · 4+1 · %30–50 · 12 ay)

private struct MesemStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(AppColor.textStrong)
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value), \(label)")
    }
}

// MARK: - Pill etiket (tek satır, renkli)

private struct BadgePill: View {
    let text: String
    let background: Color
    let action: (() -> Void)?

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            Text(text)
                .fontTag()
                .foregroundColor(.white)
            if let action = action {
                Image(systemName: "chevron.right")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.xs + 2)
        .background(background)
        .clipShape(Capsule())
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(SessionManager.shared)
            .environmentObject(AppRouter())
    }
}

// MARK: - Meslek Seçimi Rehberi (inline sheet)

// Seçilen mesleğin yönlendirilmesi için basit model
struct ProfessionGuideItem: Identifiable {
    let id = UUID()
    let title: String
    let shortLabel: String
    let systemImage: String
}

private struct ProfessionGuideView: View {
    @EnvironmentObject private var session: SessionManager
    @EnvironmentObject private var router: AppRouter
    @State private var selected: ProfessionGuideItem? = nil

    let items = [
        ProfessionGuideItem(title: "Bilişim Teknolojileri", shortLabel: "Bilgisayar", systemImage: "network"),
        ProfessionGuideItem(title: "Mimarlık ve Tasarım", shortLabel: "Mimari", systemImage: "pencil"),
        ProfessionGuideItem(title: "Sağlık Hizmetleri", shortLabel: "Doktor", systemImage: "stethoscope"),
        ProfessionGuideItem(title: "Müfredat ve Finans", shortLabel: "Muhasebe", systemImage: "creditcard"),
        ProfessionGuideItem(title: "Eğitim ve Öğretim", shortLabel: "Öğretmen", systemImage: "book"),
        ProfessionGuideItem(title: "Yapı ve İnşaat", shortLabel: "Mimari", systemImage: "hammer"),
    ]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                // Başlık
                Text("Hangisi sizin için?")
                    .fontScreenTitle()
                    .foregroundColor(AppColor.textStrong)
                    .padding(.horizontal, AppSpacing.screen)

                // Kartlı seçim listesi
                ScrollView {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        ForEach(items) { item in
                            Button {
                                selected = item
                                // Mesleğe göre ilan filtreleme yap
                                router.openJobs(search: item.shortLabel)
                                showProfessionGuide = false
                            } label: {
                                HStack(spacing: AppSpacing.md) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                            .fill(AppColor.primarySoft)
                                        Image(systemName: item.systemImage)
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(AppColor.primary)
                                    }
                                    .frame(width: 50, height: 50)

                                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                        Text(item.title)
                                            .fontCardTitle()
                                            .foregroundColor(AppColor.textStrong)
                                        Text(item.shortLabel)
                                            .fontMeta()
                                            .foregroundColor(AppColor.textSoft)
                                    }

                                    Spacer()

                                    if selected?.id == item.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(AppColor.primary)
                                    }
                                }
                                .padding(AppSpacing.md)
                                .background(AppColor.surface)
                                .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
                                .accessibilityElement(children: .combine)
                                .accessibilityLabel(item.title + " seçildi")
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, AppSpacing.screen)
                }

                // Kapat butonu
                Button("Kapat") {
                    showProfessionGuide = false
                }
                .fontAppButton()
                .foregroundColor(AppColor.primary)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, AppSpacing.screen)
                .padding(.bottom, AppSpacing.xxl)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .interactiveDismissal()
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
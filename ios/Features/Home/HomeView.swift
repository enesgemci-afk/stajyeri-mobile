//
//  HomeView.swift
//  Stajyeri
//
//  Ana Sayfa — YER SABİTLİĞİ SÖZLEŞMESİ §1, §3, §4, §5, §6.
//
//  GÖRSEL YAPI (App Store referanslarından süzülen kalıplar):
//    a) Üst alan: avatar + bildirim zili (üye) / marka + Giriş (misafir)
//    b) HERO — gradient vitrin kartı + tek birincil eylem + güven rozetleri
//    c) Arama — TEK alan; tıklayınca İlanlar sekmesine gider
//    d) İstatistik şeridi — renkli ikonlu kritik sayılar (sözleşme §5)
//    e) MESLEK ALANLARI karuseli — yatay sürüklenen görsel kartlar
//    f) Öne Çıkan İlanlar (üye: "Sana Özel") — JobRowView
//    g) NASIL ÇALIŞIR? — 4+1 görsel adım akışı
//    h) KARIYER ARAÇLARI — renkli ikonlu 2 sütunlu ızgara
//    i) MESEM rehberi — kademeli açılım (CollapsibleSection)
//
//  AKSIYON KURALI (§4): Ayrı eylem TÜRLERİ 4 tanedir —
//    1) Keşfet (hero + arama + karusel → İlanlar)
//    2) İlan aç (featured satır → detay)
//    3) Hızlı Başvur (satır içi buton)
//    4) Araç seç (kareler)
//  Karusel kartları "keşfet" eyleminin filtre varyantıdır — ayrı eylem sayılmaz.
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

    // MARK: - Meslek rehberi sheet'i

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
                    heroSection
                    searchButton
                    if isGuest {
                        statStripSection
                    } else {
                        cvPowerSection
                    }
                    professionCarouselSection
                    featuredSection
                    howItWorksSection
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
            .sheet(isPresented: $showProfessionGuide) {
                ProfessionGuideSheet(counts: fieldCounts)
                    .environmentObject(router)
            }
            .task {
                await viewModel.loadIfNeeded()
                await loadInsights()
            }
        }
    }

    // MARK: - a) Üst alan: üye → avatar + zil / misafir → marka + Giriş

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
                        .foregroundColor(AppColor.onBrand)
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
                                .foregroundColor(AppColor.onBrand)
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

    // MARK: - b) HERO — gradient vitrin kartı

    /// Misafir: büyük vitrin kartı. Üye: kişiselleştirilmiş karşılama kartı.
    private var heroSection: some View {
        Group {
            if isGuest {
                HomeHeroBanner(
                    eyebrow: AppConstants.tagline,
                    title: "Geleceğin mesleğini\nsahada öğren",
                    subtitle: "Onaylı işletmelerde staj yap, mesleğini öğren, ücretini al. 3308 sayılı Kanun güvencesiyle.",
                    primaryTitle: "İlanları Keşfet",
                    primarySymbol: "briefcase.fill",
                    onPrimary: { router.openJobs() },
                    highlights: ["41 meslek alanı", "Onaylı işletmeler", "Ücretsiz araçlar"]
                )
            } else {
                memberHero
            }
        }
    }

    /// Üye hero'su — karşılama + kişisel alan başlığı.
    /// (CV gücü kartı ayrı `cvPowerSection` olarak, hero'nun hemen altında gelir.)
    private var memberHero: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            Text(greeting.uppercased())
                .fontTag()
                .foregroundColor(AppColor.textSoft)
                .padding(.horizontal, AppSpacing.screen)

            Text(memberHeadline)
                .fontScreenTitle()
                .foregroundColor(AppColor.textStrong)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppSpacing.screen)

            Text(newJobsLine)
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .padding(.horizontal, AppSpacing.screen)
        }
    }

    /// Özgeçmiş gücü kartı (yalnızca üye görür — misafirde gizlidir).
    private var cvPowerSection: some View {
        Button {
            router.openProfile()
        } label: {
            HStack(spacing: AppSpacing.md) {
                ProgressRing(progress: cvProgress, size: 58, lineWidth: 7)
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
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                    .stroke(AppColor.border, lineWidth: 1)
            )
            .shadow(color: AppColor.primary.opacity(0.14), radius: 14, x: 0, y: 6)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, AppSpacing.screen)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Özgeçmişin yüzde \(Int(cvProgress * 100)) dolu. \(cvHint)")
        .accessibilityAddTraits(.isButton)
    }

    /// Site hero'su (misafir) veya kişisel karşılama (üye).
    private var greeting: String {
        if let name = session.profile?.fullName, !name.isEmpty {
            let firstName = name.split(separator: " ").first.map(String.init) ?? name
            return "Merhaba, \(firstName)"
        }
        return "Merhaba, Öğrenci"
    }

    /// Üye hero başlığı — kişisel alana göre.
    private var memberHeadline: String {
        if let field = session.studentProfile?.fieldName, !field.isEmpty {
            return "\(field)\nilanlarını keşfet"
        }
        return "Staj ilanlarını\nkeşfet"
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

    // MARK: - d) İstatistik şeridi (misafir)

    /// Kritik sayılar üstte (sözleşme §5) — renkli ikonlu kartlar.
    private var statStripSection: some View {
        HStack(spacing: AppSpacing.sm) {
            HomeStatCard(symbol: "square.grid.3x3.fill",
                         value: "41",
                         label: "Meslek\nalanı",
                         tint: 0x00A8B5)
            HomeStatCard(symbol: "banknote.fill",
                         value: "%30–50",
                         label: "Garantili\nöğrenci ücreti",
                         tint: 0x34C759)
            HomeStatCard(symbol: "calendar.badge.clock",
                         value: "4+1",
                         label: "İşletme +\nokul modeli",
                         tint: 0xFF6B00)
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - e) MESLEK ALANLARI karuseli

    /// Yatay sürüklenen meslek kartları — dokununca alan filtrelenir.
    private var professionCarouselSection: some View {
        ProfessionCarousel(
            title: "Meslek Alanları",
            subtitle: isGuest
                ? "İlgini çeken alana dokun, o alandaki ilanları gör"
                : "Senin alanın vurgulu — diğerlerini de keşfet",
            categories: ProfessionCategory.featured,
            counts: fieldCounts,
            selectedField: session.studentProfile?.fieldName,
            actionTitle: "Tümü",
            onShowAll: { showProfessionGuide = true },
            onSelect: { category in
                router.openJobs(search: category.query)
            }
        )
    }

    /// Alan adı → aktif ilan sayısı (istemci tarafında hesaplanır).
    private var fieldCounts: [String: Int] {
        guard case .loaded(let jobs) = viewModel.loadState else { return [:] }
        var result: [String: Int] = [:]
        for job in jobs {
            guard let field = job.fieldName, !field.isEmpty else { continue }
            result[field, default: 0] += 1
        }
        return result
    }

    // MARK: - f) Öne Çıkan İlanlar (üye: Sana Özel)

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text(isGuest ? "Öne Çıkan İlanlar" : "Sana Özel")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)

                Spacer()

                Button {
                    router.openJobs()
                } label: {
                    HStack(spacing: 3) {
                        Text("Tümü")
                            .fontMeta()
                            .foregroundColor(AppColor.primary)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(AppColor.primary)
                    }
                    .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Tüm ilanları gör")
            }
            .padding(.horizontal, AppSpacing.screen)

            switch viewModel.loadState {
            case .idle, .loading:
                VStack(spacing: AppSpacing.md) {
                    ForEach(0..<2, id: \.self) { _ in
                        SkeletonBlock(height: 96, cornerRadius: AppRadius.md)
                    }
                }
                .padding(.horizontal, AppSpacing.screen)

            case .failed(let message):
                ErrorStateView(title: "İlanlar yüklenemedi", message: message) {
                    Task { await viewModel.load() }
                }

            case .loaded(let jobs):
                if jobs.isEmpty {
                    // Pazaryeri tamamen boş — on-boarding boş durumu.
                    MarketplaceEmptyView()
                } else if personalJobs.isEmpty {
                    // Üyenin alanında henüz ilan yok — dürüst boş durum + çıkış yolu.
                    EmptyStateView(
                        icon: "magnifyingglass",
                        title: "\(studentField ?? "Senin alanında") ilanı yok",
                        message: "Şu an senin alanında açık staj ilanı bulunmuyor. Tüm ilanlara göz atabilirsin.",
                        buttonTitle: "Tüm İlanları Gör",
                        action: { router.openJobs() }
                    )
                } else {
                    VStack(spacing: AppSpacing.sm) {
                        ForEach(Array(personalJobs.prefix(3).enumerated()), id: \.element.id) { index, job in
                            FeaturedJobCard(job: job,
                                            socialProof: JobRowView.socialProof(at: index)) {
                                if isGuest {
                                    router.requireLogin()
                                } else {
                                    applyJob = job
                                }
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.screen)
                }
            }
        }
    }

    /// Öğrencinin kendi meslek alanı (yoksa nil).
    private var studentField: String? {
        guard let field = session.studentProfile?.fieldName, !field.isEmpty else { return nil }
        return field
    }

    /// "Sana Özel" listesi — üye ise yalnızca kendi alanının ilanları.
    /// Misafirde (veya alanı bilinmeyen üyede) tüm ilanlar döner.
    private var personalJobs: [JobPost] {
        guard case .loaded(let jobs) = viewModel.loadState else { return [] }
        guard !isGuest, let field = studentField else { return jobs }
        return jobs.filter { $0.fieldName == field }
    }

    // MARK: - g) NASIL ÇALIŞIR? (4+1 adım akışı)

    private var howItWorksSection: some View {
        HowItWorksCard()
    }

    // MARK: - h) Kariyer Araçları (site ile aynı: giriş gerektirmez)

    private var toolsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Kariyer Araçları")
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)
                    Text("Giriş yapmana gerek yok — hemen dene.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                }
                Spacer()
            }
            .padding(.horizontal, AppSpacing.screen)

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: AppSpacing.sm),
                GridItem(.flexible(), spacing: AppSpacing.sm)
            ], spacing: AppSpacing.sm) {
                // NOT: NavigationLink etiketi içinde ToolTileCard'a `action`
                // VERİLMEZ — iç içe Button dokunuşu yutar ve link ölü kalır.
                NavigationLink {
                    WageCalculatorView()
                } label: {
                    ToolTileCard(symbol: "banknote.fill",
                                 title: "Staj Ücretleri",
                                 subtitle: "3308 haklarını hesapla",
                                 tint: 0x34C759)
                }
                .buttonStyle(.plain)

                NavigationLink {
                    FieldTestView()
                } label: {
                    ToolTileCard(symbol: "list.clipboard.fill",
                                 title: "Alan Seçim Testi",
                                 subtitle: "6 soruda sana uygun alanı keşfet",
                                 tint: 0xAF52DE)
                }
                .buttonStyle(.plain)

                if isGuest {
                    // CV hesap gerektirir; misafir için giriş daveti.
                    ToolTileCard(symbol: "doc.badge.plus",
                                 title: "CV Oluştur",
                                 subtitle: "Dakikalar içinde stajyer CV'si",
                                 tint: 0x00A8B5,
                                 isLocked: true) {
                        router.requireLogin()
                    }
                } else {
                    NavigationLink {
                        CVView()
                    } label: {
                        ToolTileCard(symbol: "doc.badge.plus",
                                     title: "CV Oluştur",
                                     subtitle: "Dakikalar içinde stajyer CV'si",
                                     tint: 0x00A8B5)
                    }
                    .buttonStyle(.plain)
                }

                // Meslek rehberi sheet olarak açılır (NavigationLink + NavigationStack
                // iç içe geçmesini önler).
                ToolTileCard(symbol: "map.fill",
                             title: "Meslek Rehberi",
                             subtitle: "41 meslek alanını keşfet",
                             tint: 0xFF6B00) {
                    showProfessionGuide = true
                }

                // Mobil–web eşitliği: web'deki 4 yeni araç artık mobilde de.
                NavigationLink {
                    PatikaView()
                } label: {
                    ToolTileCard(symbol: "flag.checkered",
                                 title: "Staj Patikası",
                                 subtitle: "Çıraktan ustaya yol haritan",
                                 tint: 0x007AFF)
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ToolsHubView()
                } label: {
                    ToolTileCard(symbol: "square.grid.2x2",
                                 title: "Kariyer Araçları",
                                 subtitle: "Patika, mülakat, ön yazı, blog",
                                 tint: 0x5856D6)
                }
                .buttonStyle(.plain)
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

    // MARK: - i) MESEM rehberi (site içerik kartı)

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
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                    .stroke(AppColor.border, lineWidth: 1)
            )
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

// MARK: - Öne çıkan ilan kartı (zengin görünüm)

/// Ana sayfadaki öne çıkan ilan kartı — logo, başlık, meta, etiketler ve
/// hızlı başvuru butonu tek kartta birleşir.
private struct FeaturedJobCard: View {
    let job: JobPost
    let socialProof: String
    let onQuickApply: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            NavigationLink(value: job) {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    HStack(alignment: .top, spacing: AppSpacing.sm) {
                        CompanyLogoView(logoUrl: job.companyDetails?.logoUrl,
                                        name: job.companyName,
                                        size: 48,
                                        cornerRadius: 13)

                        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                            Text(job.title)
                                .fontCardTitle()
                                .foregroundColor(AppColor.textStrong)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)

                            Text("\(job.companyName ?? "İşletme") · \(job.locationText)")
                                .fontMeta()
                                .foregroundColor(AppColor.textSoft)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 0)
                    }

                    // Etiketler (kart başına en fazla 3)
                    HStack(spacing: AppSpacing.xs) {
                        if job.companyDetails?.hasMasterTrainer == true {
                            TrustBadge()
                        }
                        BadgeView(text: job.fieldDisplay, style: .primary)
                        if let amenity = amenityText {
                            BadgeView(text: amenity, style: .neutral)
                        }
                    }
                    .lineLimit(1)

                    // Sosyal kanıt + ücret
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(AppColor.textFaint)
                            .accessibilityHidden(true)
                        Text(socialProof)
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                            .lineLimit(1)

                        Spacer(minLength: AppSpacing.xs)

                        if let wage = job.wageInfo, !wage.isEmpty {
                            Text(wage)
                                .fontBadge()
                                .foregroundColor(AppColor.success)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AppColor.success.opacity(0.14))
                                .clipShape(Capsule())
                                .lineLimit(1)
                        }
                    }
                }
                .padding(AppSpacing.md)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Hızlı başvuru
            HStack(spacing: AppSpacing.sm) {
                QuickApplyButton(action: onQuickApply)

                Spacer(minLength: AppSpacing.xs)

                Text(job.createdText)
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
                    .lineLimit(1)
            }
        }
        .padding(AppSpacing.sm)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        .accessibilityElement(children: .contain)
    }

    private var amenityText: String? {
        switch (job.hasShuttle == true, job.hasLunch == true) {
        case (true, true): return "Servis + Yemek"
        case (true, false): return "Servis"
        case (false, true): return "Yemek"
        default: return nil
        }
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

// MARK: - Misafir istatistik kartı (site hero şeridi)

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
            .environmentObject(SessionManager.shared)
            .environmentObject(AppRouter())
    }
}

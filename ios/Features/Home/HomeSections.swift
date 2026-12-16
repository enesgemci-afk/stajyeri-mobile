//
//  HomeSections.swift
//  Stajyeri
//
//  Ana Sayfa'nın görsel bölümleri — YER SABİTLİĞİ SÖZLEŞMESİ §3, §5, §6.
//
//  TASARIM ARAŞTIRMASI (github + appstore referansları):
//    • Junaed29/SwiftUI-Professional-Network → token tabanlı tema, chip/carousel,
//      ThemedCard, gradient hero, type-safe routing
//    • Farial-mahmod/iOS-App-UI-Designs → popüler uygulama home ekranı klonları
//    • normansanchezn/NormanDSKit → Liquid Glass'a hazır token mimarisi
//    • ref.theseeker.io/r/5098 (Job Finder) → gradient header + beyaz kartlar +
//      yatay iş kartları seridi + aktif çip vurgusu
//
//  UYGULANAN PATERNLER:
//    1. Gradient hero + dekoratif geometri (App Store vitrini hissi)
//    2. Yatay kategori karuseli (carousel) — meslek alanları
//    3. Adımlı görsel akış (4+1 model) — nasıl çalışır
//    4. Renk kodlu ikon tile'ları — her meslek kendi renginde
//    5. Kritik sayılar üstte (sözleşme §5)
//
//  UYUM: iOS 16.0 · Swift 5.9 · tüm API'ler iOS 16 uyumlu.
//

import SwiftUI

// MARK: - Meslek kategorisi modeli

/// Ana sayfada gösterilen meslek alanı kategorisi.
/// `query` alanı `job_posts.field_name` ile eşleşir (API_CONTRACT.md §2).
struct ProfessionCategory: Identifiable, Hashable {
    let id: String
    /// Ekranda gösterilen kısa ad
    let displayName: String
    /// İlan filtrelemesinde kullanılacak tam alan adı
    let query: String
    /// SF Symbol
    let symbol: String
    /// İkon tile gradyanı (üst)
    let colorA: UInt32
    /// İkon tile gradyanı (alt)
    let colorB: UInt32
    /// Tek satırlık açıklama
    let tagline: String

    init(id: String,
         displayName: String,
         query: String,
         symbol: String,
         colorA: UInt32,
         colorB: UInt32,
         tagline: String) {
        self.id = id
        self.displayName = displayName
        self.query = query
        self.symbol = symbol
        self.colorA = colorA
        self.colorB = colorB
        self.tagline = tagline
    }
}

extension ProfessionCategory {

    /// Ana sayfada yatay karuselde gösterilen 10 öne çıkan alan.
    /// Sıralama: en çok ilan bulunan / en çok aranan alanlar önce.
    static let featured: [ProfessionCategory] = [
        ProfessionCategory(id: "bilisim",
                           displayName: "Bilişim",
                           query: "Bilişim Teknolojileri",
                           symbol: "network",
                           colorA: 0x00A8B5, colorB: 0x00566B,
                           tagline: "Yazılım · Sistem · Teknik"),
        ProfessionCategory(id: "elektrik",
                           displayName: "Elektrik",
                           query: "Elektrik-Elektronik Teknolojisi",
                           symbol: "bolt.fill",
                           colorA: 0xFF8F3F, colorB: 0xC2410C,
                           tagline: "Tesisat · Bakım · Enerji"),
        ProfessionCategory(id: "gida",
                           displayName: "Gıda",
                           query: "Gıda Teknolojisi",
                           symbol: "fork.knife",
                           colorA: 0x34C759, colorB: 0x166534,
                           tagline: "Üretim · Mutfak · Kalite"),
        ProfessionCategory(id: "saglik",
                           displayName: "Sağlık",
                           query: "Hasta ve Yaşlı Hizmetleri",
                           symbol: "cross.case.fill",
                           colorA: 0xFF5A7A, colorB: 0x9F1239,
                           tagline: "Bakım · Destek · Uzmanlık"),
        ProfessionCategory(id: "tasarim",
                           displayName: "Tasarım",
                           query: "Grafik ve Fotoğraf",
                           symbol: "paintpalette.fill",
                           colorA: 0xAF52DE, colorB: 0x6B21A8,
                           tagline: "Görsel · Yazı · Yaratıcılık"),
        ProfessionCategory(id: "makine",
                           displayName: "Makine",
                           query: "Makine ve Tasarım Teknolojisi",
                           symbol: "gearshape.2.fill",
                           colorA: 0x5E5CE6, colorB: 0x312E81,
                           tagline: "CAD · Üretim · CNC"),
        ProfessionCategory(id: "insaat",
                           displayName: "İnşaat",
                           query: "İnşaat Teknolojisi",
                           symbol: "hammer.fill",
                           colorA: 0xA2845E, colorB: 0x5C4326,
                           tagline: "Şantiye · Teknik · Proje"),
        ProfessionCategory(id: "moda",
                           displayName: "Moda",
                           query: "Moda Tasarım Teknolojileri",
                           symbol: "tshirt.fill",
                           colorA: 0xFF375F, colorB: 0x9E0B35,
                           tagline: "Dikim · Kalıp · Üretim"),
        ProfessionCategory(id: "turizm",
                           displayName: "Turizm",
                           query: "Konaklama ve Seyahat Hizmetleri",
                           symbol: "airplane.departure",
                           colorA: 0x0AA5C9, colorB: 0x075985,
                           tagline: "Resepsiyon · İkram · Hizmet"),
        ProfessionCategory(id: "muhasebe",
                           displayName: "Muhasebe",
                           query: "Muhasebe ve Finansman",
                           symbol: "chart.bar.fill",
                           colorA: 0x0A1931, colorB: 0x1E3A8A,
                           tagline: "Kayıt · Analiz · Rapor")
    ]
}

// MARK: - Hero banner (gradient + dekoratif geometri)

/// Ana sayfanın görsel vitrini. Gradient zemin + yumuşak dekoratif daireler
/// + marka kelime logosu + tek birincil eylem.
struct HomeHeroBanner: View {
    let eyebrow: String
    let title: String
    let subtitle: String
    let primaryTitle: String
    let primarySymbol: String
    let onPrimary: () -> Void
    /// Alt bilgi rozetleri (ör. "41 meslek alanı", "Onaylı işletme")
    var highlights: [String] = []
    /// Üstte marka kelime logosu gösterilsin mi?
    var showsBrand: Bool = true

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Dekoratif geometri
            GeometryReader { geo in
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 190)
                        .offset(x: 62, y: -74)

                    Circle()
                        .fill(Color.white.opacity(0.07))
                        .frame(width: 130)
                        .offset(x: 108, y: 92)

                    Circle()
                        .fill(AppColor.cyan.opacity(0.16))
                        .frame(width: 74)
                        .offset(x: -26, y: 168)
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topTrailing)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: AppSpacing.md) {
                if showsBrand {
                    BrandWordmark(height: 22, variant: .alwaysLight)
                        .opacity(0.96)
                        .padding(.bottom, AppSpacing.xxs)
                }

                Text(eyebrow.uppercased())
                    .fontTag()
                    .foregroundColor(.white.opacity(0.82))
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.18))
                    .clipShape(Capsule())

                Text(title)
                    .font(.system(size: 27, weight: .bold))
                    .foregroundColor(.white)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(subtitle)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.88))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                // Birincil eylem (tek teal/white buton)
                Button(action: onPrimary) {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: primarySymbol)
                            .font(.system(size: 13, weight: .bold))
                        Text(primaryTitle)
                            .font(.system(size: 15, weight: .bold))
                    }
                    .foregroundColor(Color(hex: 0x0A1931))
                    .padding(.horizontal, AppSpacing.lg)
                    .frame(height: 46)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 5)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(primaryTitle)

                if !highlights.isEmpty {
                    // Dar ekranlarda (iPhone SE) tek satıra sığmayan rozetler
                    // alt satıra düşsün — ViewThatFits iOS 16+'da mevcuttur.
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: AppSpacing.sm) {
                            ForEach(highlights, id: \.self) { item in
                                highlightChip(item)
                            }
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(highlights, id: \.self) { item in
                                highlightChip(item)
                            }
                        }
                    }
                    .padding(.top, AppSpacing.xxs)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(highlights.joined(separator: ", "))
                }
            }
            .padding(AppSpacing.lg)
            .padding(.top, AppSpacing.xs)
        }
        .background(
            // Sabit koyu lacivert — karanlık modda da koyu kalır
            // (AppColor.navy karanlık modda beyaza döner, hero bu yüzden
            //  sembolik değil sabit renk kullanır).
            LinearGradient(
                colors: [AppColor.primary, Color(hex: 0x075985), Color(hex: 0x0A1931)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
        .shadow(color: AppColor.primary.opacity(0.22), radius: 18, x: 0, y: 10)
        .padding(.horizontal, AppSpacing.screen)
        .accessibilityElement(children: .contain)
    }

    /// Alt bilgi rozeti (checkmark + metin).
    private func highlightChip(_ item: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.92))
            Text(item)
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.92))
                .lineLimit(1)
        }
        .fixedSize(horizontal: true, vertical: false)
    }
}

// MARK: - İstatistik şeridi

/// Tek bir istatistik kartı — renkli ikon + büyük değer + etiket.
struct HomeStatCard: View {
    let symbol: String
    let value: String
    let label: String
    let tint: UInt32

    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                    .fill(Color(hex: tint).opacity(0.16))
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(hex: tint))
            }
            .frame(width: 34, height: 34)
            .accessibilityHidden(true)

            Text(value)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(AppColor.textStrong)

            Text(label)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(value), \(label)")
    }
}

// MARK: - Meslek karuseli

/// Yatay kayan meslek kartı — dokununca alana göre ilanlar filtrelenir.
struct ProfessionCard: View {
    let category: ProfessionCategory
    /// İlan sayısı (veri geldiyse), yoksa nil
    var jobCount: Int? = nil
    /// Öğrencinin kendi alanı mı?
    var isSelected: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                // Renkli ikon tile
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: category.colorA), Color(hex: category.colorB)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: category.symbol)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 50, height: 50)
                .shadow(color: Color(hex: category.colorA).opacity(0.30), radius: 8, x: 0, y: 4)
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(category.displayName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColor.textStrong)
                        .lineLimit(1)

                    Text(category.tagline)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppColor.textSoft)
                        .lineLimit(1)
                }

                if let jobCount {
                    Text(jobCount == 0 ? "Yeni ilan yolda" : "\(jobCount) ilan")
                        .fontBadge()
                        .foregroundColor(jobCount == 0 ? AppColor.textSoft : AppColor.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(jobCount == 0
                                    ? AppColor.fill
                                    : AppColor.primarySoft)
                        .clipShape(Capsule())
                } else {
                    Text("İlanları gör")
                        .fontBadge()
                        .foregroundColor(AppColor.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppColor.primarySoft)
                        .clipShape(Capsule())
                }
            }
            .frame(width: 148, alignment: .leading)
            .padding(AppSpacing.sm)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                    .stroke(isSelected ? AppColor.primary : AppColor.border,
                            lineWidth: isSelected ? 2 : 1)
            )
            .shadow(color: Color.black.opacity(isSelected ? 0.10 : 0.05),
                    radius: isSelected ? 12 : 8, x: 0, y: 4)
        }
        .buttonStyle(PressableStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(category.displayName). \(category.tagline)")
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

/// Yatay meslek karuseli (bölüm başlığı + kartlar).
struct ProfessionCarousel: View {
    let title: String
    var subtitle: String? = nil
    let categories: [ProfessionCategory]
    var counts: [String: Int] = [:]
    var selectedField: String? = nil
    var actionTitle: String? = nil
    var onShowAll: (() -> Void)? = nil
    let onSelect: (ProfessionCategory) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)
                    if let subtitle {
                        Text(subtitle)
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                    }
                }

                Spacer()

                if let actionTitle, let onShowAll {
                    Button(action: onShowAll) {
                        HStack(spacing: 3) {
                            Text(actionTitle)
                                .fontMeta()
                                .foregroundColor(AppColor.primary)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(AppColor.primary)
                        }
                        .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(actionTitle)
                }
            }
            .padding(.horizontal, AppSpacing.screen)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.sm) {
                    ForEach(categories) { category in
                        ProfessionCard(
                            category: category,
                            jobCount: counts[category.query],
                            isSelected: selectedField == category.query
                        ) {
                            onSelect(category)
                        }
                    }
                }
                .padding(.horizontal, AppSpacing.screen)
                .padding(.vertical, AppSpacing.xxs)
            }
        }
    }
}

// MARK: - Nasıl çalışır (4+1 görsel akış)

/// MESEM'in 4+1 modelini görsel bir akış olarak anlatır.
struct HowItWorksCard: View {
    struct Step: Identifiable {
        let id = UUID()
        let symbol: String
        let title: String
        let detail: String
        let tint: UInt32
        let isHighlight: Bool
    }

    let steps: [Step]

    init() {
        self.steps = [
            Step(symbol: "magnifyingglass",
                 title: "İlanı seç",
                 detail: "Onaylı işletmelerden sana uygun stajı bul",
                 tint: 0x00A8B5,
                 isHighlight: false),
            Step(symbol: "paperplane.fill",
                 title: "Başvur",
                 detail: "Tek ekrandan hızlı başvuru, veli onayı dahil",
                 tint: 0x5E5CE6,
                 isHighlight: false),
            Step(symbol: "building.2.fill",
                 title: "4 gün işletme",
                 detail: "Haftada 4 gün sahada çalış, mesleğini öğren",
                 tint: 0xFF6B00,
                 isHighlight: true),
            Step(symbol: "book.fill",
                 title: "1 gün okul",
                 detail: "1 gün okulda ders, kalan 12 ay kesintisiz eğitim",
                 tint: 0x34C759,
                 isHighlight: false),
            Step(symbol: "rosette",
                 title: "Kalfalık",
                 detail: "Usta öğretici gözetiminde kalfalık belgesi",
                 tint: 0xAF52DE,
                 isHighlight: false)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text("NASIL ÇALIŞIR?")
                    .fontTag()
                    .foregroundColor(AppColor.textSoft)
                Text("4 gün işletme + 1 gün okul")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)
                Text("Stajyer olmanın adım adım yolu — hepsi uygulamada.")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
            }

            // Adım akışı
            VStack(spacing: 0) {
                ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                    HStack(alignment: .top, spacing: AppSpacing.md) {
                        // Sol kolon: numara + bağlantı çizgisi
                        VStack(spacing: 0) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: step.tint))
                                    .frame(width: 34, height: 34)
                                Image(systemName: step.symbol)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            .overlay(
                                Circle()
                                    .stroke(step.isHighlight
                                            ? Color(hex: step.tint).opacity(0.30)
                                            : Color.clear,
                                            lineWidth: 5)
                                    .frame(width: 44, height: 44)
                            )
                            .accessibilityHidden(true)

                            if index < steps.count - 1 {
                                Rectangle()
                                    .fill(AppColor.border)
                                    .frame(width: 2, height: 30)
                            }
                        }

                        // Sağ kolon: metin
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: AppSpacing.xs) {
                                Text(step.title)
                                    .fontCardTitle()
                                    .foregroundColor(AppColor.textStrong)
                                if step.isHighlight {
                                    BadgeView(text: "En çok kazandıran", style: .accent)
                                }
                            }
                            Text(step.detail)
                                .fontMeta()
                                .foregroundColor(AppColor.textSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, AppSpacing.xxs)

                        Spacer(minLength: 0)
                    }
                }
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

// MARK: - Araç kartı (renkli gradyan ikon)

/// Kariyer aracı kartı — her araç kendi renginde ikon tile ile.
///
/// NOT: `action` opsiyoneldir. `NavigationLink` etiketi içinde kullanıldığında
/// `action` verilmez; aksi halde iç içe `Button` dokunuşu yutar ve link
/// hiç tetiklenmez (ölü kart).
struct ToolTileCard: View {
    let symbol: String
    let title: String
    let subtitle: String
    let tint: UInt32
    /// Kilit mi (giriş gerektirir)?
    var isLocked: Bool = false
    /// Tıklanınca çalışacak eylem. `nil` ise kart yalnızca görseldir
    /// (NavigationLink etiketi olarak kullanılır).
    var action: (() -> Void)? = nil

    var body: some View {
        if let action {
            Button(action: action) {
                cardContent
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(accessibilityText)
            .accessibilityAddTraits(.isButton)
        } else {
            cardContent
                .accessibilityElement(children: .combine)
                .accessibilityLabel(accessibilityText)
        }
    }

    private var accessibilityText: String {
        "\(title). \(subtitle)\(isLocked ? ". Giriş gerekiyor" : "")"
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: tint), Color(hex: tint).opacity(0.72)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: symbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 42, height: 42)
                .shadow(color: Color(hex: tint).opacity(0.28), radius: 8, x: 0, y: 4)
                .accessibilityHidden(true)

                Spacer()

                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(AppColor.textFaint)
                        .accessibilityHidden(true)
                }
            }

            Text(title)
                .fontCardTitle()
                .foregroundColor(AppColor.textStrong)
                .lineLimit(1)

            Text(subtitle)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.md)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Meslek rehberi sheet (tam liste + arama)

/// Tüm meslek alanlarının listelendiği rehber ekranı.
/// Arama ile filtrelenir, dokununca ilanlar alana göre açılır.
struct ProfessionGuideSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var router: AppRouter

    /// Alan adı → aktif ilan sayısı
    var counts: [String: Int] = [:]

    @State private var query: String = ""
    @State private var selectedTab: AppConstants.FieldTab = AppConstants.fieldTabs[0]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Üst: başlık + arama
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("Meslek Seçimi Rehberi")
                        .fontScreenTitle()
                        .foregroundColor(AppColor.textStrong)

                    Text("Hangi alanda staj yapmak istiyorsun? Seç, o alandaki ilanları gösterelim.")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)

                    // Sekme: MESEM / Üniversite
                    HStack(spacing: AppSpacing.xs) {
                        ForEach(AppConstants.fieldTabs) { tab in
                            ChipView(title: tab.label,
                                     isSelected: selectedTab.key == tab.key) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedTab = tab
                                }
                            }
                        }
                        Spacer(minLength: 0)
                    }

                    // Arama
                    SearchField(placeholder: "Meslek ara...", text: $query)
                }
                .padding(.horizontal, AppSpacing.screen)
                .padding(.top, AppSpacing.md)
                .padding(.bottom, AppSpacing.sm)

                Divider().overlay(AppColor.border)

                // Liste
                ScrollView {
                    LazyVStack(spacing: AppSpacing.sm) {
                        ForEach(filteredFields, id: \.self) { field in
                            ProfessionFieldRow(
                                field: field,
                                symbol: symbol(for: field),
                                tint: tint(for: field),
                                count: counts[field]
                            ) {
                                // Önce sheet'i kapat, sonra sekmeyi değiştir
                                // (aksi halde geçiş animasyonu yarım kalır).
                                //
                                // NOT: EnvironmentObject'i closure'a doğrudan yakalamak
                                // yerine yerel bir sabite alıyoruz — Swift 5.9
                                // strict-concurrency uyarılarını önler.
                                let appRouter = router
                                dismiss()
                                Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 350_000_000)
                                    appRouter.openJobs(search: field)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, AppSpacing.screen)
                    .padding(.vertical, AppSpacing.md)
                }
            }
            .background(AppColor.bg.ignoresSafeArea())
            .toolbar {
                // NOT: iOS 16 hedefi olduğu için `.navigationBarTrailing` kullanılır.
                // `.topBarTrailing` yalnızca iOS 17+'da mevcuttur.
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") { dismiss() }
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                        .accessibilityLabel("Meslek rehberini kapat")
                }
            }
        }
    }

    // MARK: - Veri

    private var filteredFields: [String] {
        let base = selectedTab.fields
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return base }
        let needle = trimmed.foldedForSearch
        return base.filter { $0.foldedForSearch.contains(needle) }
    }

    // MARK: - Alan eşleştirme

    /// Alan adından SF Symbol üretir.
    private func symbol(for field: String) -> String {
        let f = field.foldedForSearch
        if f.contains("bilişim") || f.contains("yazılım") || f.contains("veri") { return "network" }
        if f.contains("elektrik") || f.contains("enerji") || f.contains("tesisat") { return "bolt.fill" }
        if f.contains("gıda") || f.contains("yiyecek") || f.contains("gastronomi") { return "fork.knife" }
        if f.contains("sağlık") || f.contains("hemşire") || f.contains("hasta") || f.contains("fizyoterapi") { return "cross.case.fill" }
        if f.contains("grafik") || f.contains("fotoğraf") || f.contains("tasarım") || f.contains("iç mimar") { return "paintpalette.fill" }
        if f.contains("makine") || f.contains("metal") || f.contains("plastik") || f.contains("seramik") { return "gearshape.2.fill" }
        if f.contains("inşaat") || f.contains("mimarlık") { return "hammer.fill" }
        if f.contains("moda") || f.contains("tekstil") || f.contains("hazır giyim") { return "tshirt.fill" }
        if f.contains("muhasebe") || f.contains("finans") || f.contains("banka") || f.contains("iktisat") { return "chart.bar.fill" }
        if f.contains("turizm") || f.contains("konaklama") || f.contains("seyahat") { return "airplane.departure" }
        if f.contains("çocuk") || f.contains("eğitim") || f.contains("psikoloji") || f.contains("sosyal") { return "book.fill" }
        if f.contains("hukuk") || f.contains("adalet") || f.contains("güvenlik") { return "building.columns.fill" }
        if f.contains("uçak") || f.contains("denizcilik") || f.contains("gemi") || f.contains("ulaştırma") { return "airplane" }
        if f.contains("tarım") || f.contains("hayvan") { return "leaf.fill" }
        if f.contains("güzellik") || f.contains("kuaför") { return "sparkles" }
        if f.contains("büro") || f.contains("yönetici") { return "person.text.rectangle.fill" }
        return "briefcase.fill"
    }

    private func tint(for field: String) -> UInt32 {
        let f = field.foldedForSearch
        if f.contains("bilişim") { return 0x00A8B5 }
        if f.contains("elektrik") { return 0xFF6B00 }
        if f.contains("gıda") || f.contains("yiyecek") { return 0x34C759 }
        if f.contains("sağlık") || f.contains("hemşire") { return 0xFF5A7A }
        if f.contains("grafik") || f.contains("tasarım") { return 0xAF52DE }
        if f.contains("makine") || f.contains("metal") { return 0x5E5CE6 }
        if f.contains("inşaat") || f.contains("mimarlık") { return 0xA2845E }
        if f.contains("moda") || f.contains("tekstil") { return 0xFF375F }
        if f.contains("muhasebe") || f.contains("finans") { return 0x0A1931 }
        if f.contains("turizm") || f.contains("konaklama") { return 0x0AA5C9 }
        if f.contains("eğitim") || f.contains("çocuk") { return 0x8B5CF6 }
        return 0x64748B
    }
}

// MARK: - Alan satırı (rehber listesi)

private struct ProfessionFieldRow: View {
    let field: String
    let symbol: String
    let tint: UInt32
    var count: Int? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: tint), Color(hex: tint).opacity(0.74)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: symbol)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 44, height: 44)
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(field)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColor.textStrong)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    if let count {
                        Text(count == 0 ? "Şu an ilan yok" : "\(count) aktif ilan")
                            .fontMeta()
                            .foregroundColor(count == 0 ? AppColor.textFaint : AppColor.primary)
                    }
                }

                Spacer(minLength: AppSpacing.xs)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppColor.textFaint)
                    .accessibilityHidden(true)
            }
            .padding(AppSpacing.sm)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .stroke(AppColor.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(count.map { "\(field), \($0) aktif ilan" } ?? field)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Preview

struct HomeSections_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                HomeHeroBanner(
                    eyebrow: "Stajyeri.net",
                    title: "Geleceğin mesleğini sahada öğren",
                    subtitle: "3308 sayılı Kanun güvencesiyle onaylı işletmelerde stajını bul.",
                    primaryTitle: "İlanları Keşfet",
                    primarySymbol: "briefcase.fill",
                    onPrimary: {},
                    highlights: ["41 meslek alanı", "Onaylı işletme"]
                )

                HStack(spacing: AppSpacing.sm) {
                    HomeStatCard(symbol: "square.grid.3x3.fill", value: "41",
                                 label: "Meslek alanı", tint: 0x00A8B5)
                    HomeStatCard(symbol: "banknote.fill", value: "%30–50",
                                 label: "Öğrenci ücreti", tint: 0x34C759)
                    HomeStatCard(symbol: "calendar.badge.clock", value: "4+1",
                                 label: "İşletme + okul", tint: 0xFF6B00)
                }
                .padding(.horizontal, AppSpacing.screen)

                ProfessionCarousel(
                    title: "Meslek Alanları",
                    subtitle: "İlgini çeken alana dokun, o alandaki ilanları gör",
                    categories: ProfessionCategory.featured,
                    onSelect: { _ in }
                )

                HowItWorksCard()
            }
            .padding(.vertical, AppSpacing.lg)
        }
        .background(AppColor.bg)
    }
}

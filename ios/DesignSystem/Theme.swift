//
//  Theme.swift
//  Stajyeri
//
//  Tasarım sistemi — tek doğruluk kaynağı.
//
//  İLKELER (bkz. kariyernet-arastirma.html):
//    1. Her ekranda en fazla 3-4 aksiyon. Fazlası kademeli açılımla gizlenir.
//    2. Yer sabitliği: aynı işlev daima aynı yerde.
//    3. Karanlık mod baştan desteklenir (sabit renk değil, sembolik renk).
//    4. 8pt boşluk ızgarası: 4/8/12/16/20/24/32/40.
//

import SwiftUI
import UIKit

// MARK: - Karanlık mod desteği

private extension UIColor {
    /// Hex'ten UIColor üretir (SwiftUI Color dönüşümü gerektirmez — iOS 16 uyumlu).
    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        self.init(
            red:   CGFloat((hex >> 16) & 0xFF) / 255.0,
            green: CGFloat((hex >> 8) & 0xFF) / 255.0,
            blue:  CGFloat(hex & 0xFF) / 255.0,
            alpha: alpha
        )
    }
}

extension Color {
    /// Açık/koyu görünüme göre değişen renk üretir.
    /// Kullanım: Color(light: UIColor(hex: 0xFFFFFF), dark: UIColor(hex: 0x1C1C1E))
    init(light: UIColor, dark: UIColor) {
        self.init(UIColor { trait in
            trait.userInterfaceStyle == .dark ? dark : light
        })
    }

    /// Hex + alpha'dan renk (açık görünüm değeri).
    init(hex: UInt32, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }

    /// Hex + alpha, açık ve koyu görünüm için ayrı ayrı.
    /// NOT: iOS 16 uyumluluğu için UIColor(Color) KULLANILMAZ.
    init(lightHex: UInt32, darkHex: UInt32, alpha: Double = 1.0) {
        let a = CGFloat(alpha)
        self.init(light: UIColor(hex: lightHex, alpha: a),
                  dark: UIColor(hex: darkHex, alpha: a))
    }
}

// MARK: - Renkler

enum AppColor {

    // MARK: Marka
    /// Ana eylem rengi (teal) — eylem, seçili durum
    static let primary = Color(lightHex: 0x00A8B5, darkHex: 0x2AC5D2)
    /// Basılmış/aktif durum
    static let primaryDark = Color(lightHex: 0x008F9A, darkHex: 0x00A8B5)
    /// Primary yumuşak zemin
    static let primarySoft = Color(lightHex: 0x00A8B5, darkHex: 0x2AC5D2, alpha: 0.14)
    /// Primary kenar/glow
    static let primarySoft20 = Color(lightHex: 0x00A8B5, darkHex: 0x2AC5D2, alpha: 0.24)

    /// Marka renkli (teal / turuncu) yüzeylerdeki metin ve ikon.
    /// Açık modda beyaz, koyu modda koyu lacivert — her iki modda okunaklı.
    /// (Android `OnBrand` ile birebir.)
    static let onBrand = Color(light: UIColor.white, dark: UIColor(hex: 0x0A1931))
    /// Koyu zeminlerdeki metin (hero, splash) — her iki modda beyaz.
    /// (Android `OnDark` ile birebir.)
    static let onDark = Color.white

    /// Vurgu (turuncu) — yalnızca dikkat gerektiren durum
    static let accent = Color(lightHex: 0xFF6B00, darkHex: 0xFF8F3F)
    static let accentSoft = Color(lightHex: 0xFF6B00, darkHex: 0xFF8F3F, alpha: 0.14)
    static let accentLight = Color(lightHex: 0xFF8F3F, darkHex: 0xFFA45C)

    /// Başlıklar ve koyu hero alanları için lacivert.
    /// Karanlık modda açık tona döner (metin rengi olarak kullanılır).
    static let navy = Color(light: UIColor(hex: 0x0A1931), dark: UIColor(hex: 0xF2F2F7))
    /// Kalıcı koyu lacivert — hero **zemi** ve marka gradyanı. Her iki modda aynı.
    /// (Android `NavyDeep` ile birebir.)
    static let navyDeep = Color(hex: 0x0A1931)

    // MARK: Zemin & yüzey
    /// Sayfa zemini (iOS grouped background)
    static let bg = Color(light: UIColor(hex: 0xF2F2F7), dark: UIColor(hex: 0x000000))
    /// Grup/panel zemini
    static let surface = Color(light: UIColor.white, dark: UIColor(hex: 0x1C1C1E))
    /// İkincil yüzey (kart içi dolgu)
    static let surfaceElevated = Color(light: UIColor.white, dark: UIColor(hex: 0x2C2C2E))
    /// Form alanı zemini
    static let fill = Color(lightHex: 0x787880, darkHex: 0x98989E, alpha: 0.14)
    /// Daha hafif dolgu
    static let fill2 = Color(lightHex: 0x787880, darkHex: 0x98989E, alpha: 0.08)

    // MARK: Metin
    /// Birincil metin (ana metin, başlıklar)
    static let textStrong = Color(light: UIColor(hex: 0x1C1C1E), dark: UIColor(hex: 0xF2F2F7))
    /// İkincil metin
    static let textMuted = Color(light: UIColor(hex: 0x3C3C43), dark: UIColor(hex: 0xEBEBF5))
    /// Üçüncül metin (meta, açıklama)
    static let textSoft = Color(light: UIColor(hex: 0x8A8A8E), dark: UIColor(hex: 0x8E8E93))
    /// En soluk metin (placeholder)
    static let textFaint = Color(light: UIColor(hex: 0xC7C7CC), dark: UIColor(hex: 0x6B6B70))

    // MARK: Ayraç
    static let border = Color(lightHex: 0x3C3C43, darkHex: 0x545458, alpha: 0.12)
    static let borderSoft = Color(lightHex: 0x3C3C43, darkHex: 0x545458, alpha: 0.20)

    // MARK: Durum
    /// Onay, olumlu sonuç
    static let success = Color(lightHex: 0x34C759, darkHex: 0x30D158)
    /// Beklemede, uyarı
    static let amber = Color(lightHex: 0xFF9500, darkHex: 0xFFB340)
    /// Hata, reddetme
    static let danger = Color(lightHex: 0xFF3B30, darkHex: 0xFF6961)
    /// Bilgi
    static let info = Color(lightHex: 0x007AFF, darkHex: 0x409CFF)
    /// Hero gradient metni
    static let cyan = Color(hex: 0x00E5FF)

    /// "#RRGGBB" veya "RRGGBB" biçimindeki logo rengini çözer.
    static func fromHex(_ hex: String?) -> Color {
        guard var raw = hex?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return primary
        }
        if raw.hasPrefix("#") { raw.removeFirst() }
        guard raw.count == 6, let value = UInt32(raw, radix: 16) else { return primary }
        return Color(hex: value)
    }
}

// MARK: - Tipografi

enum AppFont {
    /// Plus Jakarta Sans dosya adı (ağırlığına göre).
    private static func postScriptName(for weight: Font.Weight) -> String {
        switch weight {
        case .black: return "PlusJakartaSans-Black"
        case .heavy: return "PlusJakartaSans-ExtraBold"
        case .bold: return "PlusJakartaSans-Bold"
        case .semibold: return "PlusJakartaSans-SemiBold"
        case .medium: return "PlusJakartaSans-Medium"
        default: return "PlusJakartaSans-Regular"
        }
    }

    /// Yazı tipini çözer; font yoksa sistem fontuna düşer.
    static func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(postScriptName(for: weight), size: size)
    }
}

/// Plus Jakarta Sans (yoksa SF Pro) + Dynamic Type desteği.
private struct AppFontModifier: ViewModifier {
    let size: CGFloat
    let weight: Font.Weight
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1.0

    init(size: CGFloat, weight: Font.Weight, relativeTo style: Font.TextStyle = .body) {
        self.size = size
        self.weight = weight
        self._scale = ScaledMetric(wrappedValue: 1.0, relativeTo: style)
    }

    func body(content: Content) -> some View {
        content.font(AppFont.font(size: size * scale, weight: weight))
    }
}

extension View {
    /// Ekran başlığı (Large Title) — 30pt / bold
    func fontScreenTitle() -> some View {
        modifier(AppFontModifier(size: 30, weight: .bold, relativeTo: .largeTitle))
    }
    /// Bölüm başlığı — 19pt / semibold
    func fontSectionTitle() -> some View {
        modifier(AppFontModifier(size: 19, weight: .semibold, relativeTo: .title3))
    }
    /// Kart başlığı — 16pt / semibold
    func fontCardTitle() -> some View {
        modifier(AppFontModifier(size: 16, weight: .semibold, relativeTo: .headline))
    }
    /// Gövde metni — 15pt / regular
    func fontBody() -> some View {
        modifier(AppFontModifier(size: 15, weight: .regular, relativeTo: .body))
    }
    /// Meta / yardımcı metin — 12.5pt / medium
    func fontMeta() -> some View {
        modifier(AppFontModifier(size: 12.5, weight: .medium, relativeTo: .footnote))
    }
    /// Rozet / etiket — 11pt / bold
    func fontTag() -> some View {
        modifier(AppFontModifier(size: 11, weight: .bold, relativeTo: .caption2))
    }
    /// Buton yazısı — 16pt / semibold
    func fontAppButton() -> some View {
        modifier(AppFontModifier(size: 16, weight: .semibold, relativeTo: .headline))
    }
    /// Hero metni — 40pt / black (karşılama ekranları, büyük vurgu)
    func fontHero() -> some View {
        modifier(AppFontModifier(size: 40, weight: .black, relativeTo: .largeTitle))
    }
    /// Rozet içi minik metin — 10pt / black (uppercase etiketler)
    func fontBadge() -> some View {
        modifier(AppFontModifier(size: 10, weight: .black, relativeTo: .caption2))
    }

    /// Genel amaçlı tipografi (eski API — geriye uyumluluk için korunuyor).
    /// Örn: appFont(size: 14, weight: .bold, relativeTo: .headline)
    func appFont(size: CGFloat,
                 weight: Font.Weight = .regular,
                 relativeTo style: Font.TextStyle = .body) -> some View {
        modifier(AppFontModifier(size: size, weight: weight, relativeTo: style))
    }
}

// MARK: - Boşluk (8pt ızgara)

enum AppSpacing {
    /// 4 — sıkı iç boşluk (rozet, ikon etiketi)
    static let xxs: CGFloat = 4
    /// 8 — öğe arası
    static let xs: CGFloat = 8
    /// 12 — satır içi boşluk
    static let sm: CGFloat = 12
    /// 16 — kart iç boşluk, ekran kenar payı
    static let md: CGFloat = 16
    /// 20 — bölüm arası
    static let lg: CGFloat = 20
    /// 24 — büyük bölüm arası
    static let xl: CGFloat = 24
    /// 32 — ekran blokları arası
    static let xxl: CGFloat = 32
    /// 40 — hero / nefes alanı
    static let xxxl: CGFloat = 40
    /// Ekran yatay kenar payı
    static let screen: CGFloat = 16
    /// Alt sabit eylem çubuğu yüksekliği + güvenli alan
    static let bottomBar: CGFloat = 78
}

// MARK: - Radius

/// Köşe yarıçapı ölçeği — Android `Dimens` ile **birebir** aynı.
/// 8 · 12 · 16 · 24 · tam
enum AppRadius {
    /// 8 — küçük rozet, ikon kutusu
    static let sm: CGFloat = 8
    /// 12 — buton, input
    static let md: CGFloat = 12
    /// 16 — kart köşesi (Android `radiusLg`)
    static let lg: CGFloat = 16
    /// 24 — hero kart, modal, büyük panel (Android `radiusXl`)
    static let xl: CGFloat = 24
    /// 999 — tam yuvarlak (rozet, avatar, hap buton)
    static let full: CGFloat = 999
}

// MARK: - Hareket (motion)

/// Süre ölçeği — Android `Dimens` animasyon süreleriyle eşleşir.
/// Hızlı geri bildirim (basma) · normal (geçiş) · yumuşak (giriş).
enum AppMotion {
    /// 0.18 sn — basma/roket geri bildirimi
    static let fast: Double = 0.18
    /// 0.28 sn — kart/rozet geçişi
    static let normal: Double = 0.28
    /// 0.9 sn — skeleton shimmer döngüsü
    static let shimmer: Double = 0.9
}

// MARK: - Gölge

extension View {
    /// Kart gölgesi — açık görünümde yumuşak, koyu görünümde görünmez.
    func cardShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
    }
    /// Yükseltilmiş yüzey gölgesi — ikincil kartlar, açılır menüler.
    func raisedShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.10), radius: 16, x: 0, y: 8)
    }
    /// Aksiyon butonu gölgesi (marka rengiyle uyumlu).
    func actionShadow(_ color: Color = AppColor.primary) -> some View {
        self.shadow(color: color.opacity(0.30), radius: 12, x: 0, y: 6)
    }
    /// Accent (turuncu) buton gölgesi — eski API, geriye uyumluluk.
    func accentShadow() -> some View {
        self.shadow(color: AppColor.accent.opacity(0.30), radius: 12, x: 0, y: 6)
    }
    /// Hero alan gölgesi — büyük karşılama kartları için.
    func heroShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.10), radius: 20, x: 0, y: 10)
    }
}

// MARK: - Marka logosu

/// Uygulamanın gerçek kelime markası (stajyeri.net logosu).
/// Açık/koyu görünüm için ideal varyantı asset kataloğu seçer.
struct BrandWordmark: View {

    /// Logo varyantı.
    enum Variant {
        /// Görünüm moduna göre değişir (açık → renkli, koyu → beyaz)
        case adaptive
        /// Her zaman beyaz (koyu gradient zemin üzerinde — hero alanı)
        case alwaysLight
    }

    var height: CGFloat = 28
    var variant: Variant = .adaptive
    var showsAccessibilityLabel: Bool = true

    var body: some View {
        Image(variant == .alwaysLight ? "BrandLogoDark" : "BrandLogo")
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .accessibilityLabel(showsAccessibilityLabel ? AppConstants.brandName : "")
            .accessibilityHidden(!showsAccessibilityLabel)
    }
}

/// Yalnızca amblem (kepler + konum) — dar alanlarda (giriş ekranı, splash).
struct BrandMark: View {
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AppColor.primary, AppColor.navyDeep],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Image(systemName: "graduationcap.fill")
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundColor(.white)
                .accessibilityHidden(true)
        }
        .frame(width: size, height: size)
        .accessibilityLabel(AppConstants.brandName)
    }
}

// MARK: - Şirket logosu

struct CompanyLogoView: View {
    let logoUrl: String?
    let name: String?
    var size: CGFloat = 42
    var cornerRadius: CGFloat = 11

    /// Yeni imza: `CompanyLogoView(logoUrl:name:size:cornerRadius:)`
    init(logoUrl: String?, name: String?, size: CGFloat = 42, cornerRadius: CGFloat = 11) {
        self.logoUrl = logoUrl
        self.name = name
        self.size = size
        self.cornerRadius = cornerRadius
    }

    /// Eski imza (geriye uyumluluk):
    /// `CompanyLogoView(logoUrl:logoColor:initial:size:)`
    /// Not: `logoColor` bilinçli olarak yok sayılır — CompanyLogoView,
    /// adına göre tutarlı bir renk üretir. Böylece koyu/açık modda
    /// okunabilirlik korunur.
    init(logoUrl: String?, logoColor: String?, initial: String?, size: CGFloat = 42) {
        self.init(logoUrl: logoUrl,
                  name: initial,
                  size: size,
                  cornerRadius: max(8, size * 0.26))
    }

    var body: some View {
        let initials = Self.initials(from: name)
        let bg = Self.background(for: name)

        Group {
            if let urlString = logoUrl, let url = URL(string: urlString), !urlString.isEmpty {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        placeholder(initials: initials, bg: bg)
                    }
                }
            } else {
                placeholder(initials: initials, bg: bg)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }

    private func placeholder(initials: String, bg: Color) -> some View {
        ZStack {
            bg
            Text(initials)
                .font(AppFont.font(size: size * 0.38, weight: .bold))
                .foregroundColor(.white)
        }
    }

    static func initials(from name: String?) -> String {
        guard let name = name?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else {
            return "?"
        }
        let parts = name.split(separator: " ").prefix(2)
        return parts.compactMap { $0.first.map(String.init) }.joined().uppercased()
    }

    static func background(for name: String?) -> Color {
        let palette: [UInt32] = [0x00A8B5, 0xFF6B00, 0x0A1931, 0x34C759, 0xAF52DE, 0x007AFF, 0xFF9500]
        guard let name = name, !name.isEmpty else {
            return Color(hex: 0x00A8B5)
        }
        let sum = name.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return Color(hex: palette[sum % palette.count])
    }
}
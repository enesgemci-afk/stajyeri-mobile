//
//  Theme.swift
//  Stajyeri
//
//  DESIGN_TOKENS.md — renk, tipografi, radius, boşluk ve gölge token'ları.
//  Bu dosya tasarım sisteminin tek Swift karşılığıdır.
//

import SwiftUI
import UIKit

// MARK: - Renkler

enum AppColor {
    /// Ana marka rengi (teal)
    static let primary = Color(hex: 0x00A8B5)
    /// Primary hover/pressed
    static let primaryDark = Color(hex: 0x008F9A)
    /// Primary arka plan, rozet, seçili chip — rgba(0,168,181,0.10)
    static let primarySoft = Color(hex: 0x00A8B5, alpha: 0.10)
    /// Border/glow — rgba(0,168,181,0.20)
    static let primarySoft20 = Color(hex: 0x00A8B5, alpha: 0.20)
    /// Başlıklar, koyu hero alanı
    static let navy = Color(hex: 0x0A1931)
    /// Turuncu vurgu (CTA, bildirim rozeti)
    static let accent = Color(hex: 0xFF6B00)
    /// Accent arka plan — rgba(255,107,0,0.15)
    static let accentSoft = Color(hex: 0xFF6B00, alpha: 0.15)
    /// Accent gradient bitişi
    static let accentLight = Color(hex: 0xFF8F3F)
    /// Sayfa zemini
    static let bg = Color(hex: 0xF8FAFC)
    /// Kart yüzeyi
    static let surface = Color.white
    /// Gövde metni
    static let textStrong = Color(hex: 0x1E293B)
    /// İkincil metin
    static let textMuted = Color(hex: 0x475569)
    /// Üçüncül metin
    static let textSoft = Color(hex: 0x64748B)
    /// Placeholder, meta
    static let textFaint = Color(hex: 0x94A3B8)
    /// Varsayılan border
    static let border = Color(hex: 0xE2E8F0)
    /// Daha belirgin border
    static let borderSoft = Color(hex: 0xCBD5E1)
    /// Onay, olumlu bildirim
    static let success = Color(hex: 0x059669)
    /// Uyarı / beklemede (amber)
    static let amber = Color(hex: 0xF59E0B)
    /// Hata, reddetme
    static let danger = Color(hex: 0xEF4444)
    /// Bilgi
    static let info = Color(hex: 0x0EA5E9)
    /// Hero gradient metni
    static let cyan = Color(hex: 0x00E5FF)

    /// "#RRGGBB" veya "RRGGBB" biçimindeki logo rengini çözer.
    static func fromHex(_ hex: String?) -> Color {
        guard var raw = hex?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return AppColor.primary
        }
        if raw.hasPrefix("#") {
            raw.removeFirst()
        }
        guard raw.count == 6, let value = UInt32(raw, radix: 16) else {
            return AppColor.primary
        }
        return Color(hex: value)
    }
}

extension Color {
    /// 0xRRGGBB → Color
    init(hex: UInt32, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

// MARK: - Tipografi

/// Plus Jakarta Sans (yoksa SF Pro) + Dynamic Type desteği.
private struct AppFontModifier: ViewModifier {
    let size: CGFloat
    let weight: Font.Weight
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1.0

    init(size: CGFloat, weight: Font.Weight, relativeTo style: Font.TextStyle) {
        self.size = size
        self.weight = weight
        self._scale = ScaledMetric(wrappedValue: 1.0, relativeTo: style)
    }

    func body(content: Content) -> some View {
        content.font(AppFont.font(size: size * scale, weight: weight))
    }
}

enum AppFont {
    /// Plus Jakarta Sans dosya adı (ağırlığa göre).
    private static func postScriptName(for weight: Font.Weight) -> String {
        switch weight {
        case .black: return "PlusJakartaSans-Black"
        case .heavy: return "PlusJakartaSans-ExtraBold"
        case .bold: return "PlusJakartaSans-Bold"
        case .semibold: return "PlusJakartaSans-SemiBold"
        case .medium: return "PlusJakartaSans-Medium"
        case .regular: return "PlusJakartaSans-Regular"
        case .light, .thin, .ultraLight: return "PlusJakartaSans-Light"
        default: return "PlusJakartaSans-Medium"
        }
    }

    /// Font üretir; yazı tipi yüklü değilse SF Pro'ya düşer.
    static func font(size: CGFloat, weight: Font.Weight) -> Font {
        let name = postScriptName(for: weight)
        if let uiFont = UIFont(name: name, size: size) {
            return Font(uiFont)
        }
        return .system(size: size, weight: weight)
    }
}

extension View {
    /// Tasarım token'larına göre font + Dynamic Type ölçekleme.
    func appFont(size: CGFloat,
                 weight: Font.Weight = .medium,
                 relativeTo style: Font.TextStyle = .body) -> some View {
        modifier(AppFontModifier(size: size, weight: weight, relativeTo: style))
    }

    /// Hero başlık — 34pt, 800
    func fontHero() -> some View {
        appFont(size: 34, weight: .heavy, relativeTo: .largeTitle)
    }

    /// Ekran başlığı — 22pt, 800
    func fontScreenTitle() -> some View {
        appFont(size: 22, weight: .heavy, relativeTo: .title2)
    }

    /// Bölüm başlığı — 17pt, 800
    func fontSectionTitle() -> some View {
        appFont(size: 17, weight: .heavy, relativeTo: .headline)
    }

    /// Kart başlığı — 14pt, 700
    func fontCardTitle() -> some View {
        appFont(size: 14, weight: .bold, relativeTo: .subheadline)
    }

    /// Gövde — 13pt, 500
    func fontBody() -> some View {
        appFont(size: 13, weight: .medium, relativeTo: .body)
    }

    /// Meta / yardımcı — 11pt, 600
    func fontMeta() -> some View {
        appFont(size: 11, weight: .semibold, relativeTo: .footnote)
    }

    /// Etiket / rozet — 9pt, 900, uppercase
    func fontBadge() -> some View {
        appFont(size: 9, weight: .black, relativeTo: .caption2)
            .textCase(.uppercase)
            .kerning(0.6)
    }
}

// MARK: - Radius & Boşluk

enum AppRadius {
    /// 8 — buton/chip küçük
    static let sm: CGFloat = 8
    /// 12 — input, buton
    static let md: CGFloat = 12
    /// 16 — kart
    static let lg: CGFloat = 16
    /// 24 — hero kart, modal
    static let xl: CGFloat = 24
    /// 999 — rozet, avatar
    static let full: CGFloat = 999
}

enum AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
    /// Ekran yatay padding
    static let screen: CGFloat = 16
}

// MARK: - Gölge

extension View {
    /// Kart gölgesi — 0 4px 20px rgba(10,25,49,0.06)
    func cardShadow() -> some View {
        shadow(color: AppColor.navy.opacity(0.06), radius: 10, x: 0, y: 4)
    }

    /// Hero/CTA gölgesi — 0 10px 40px rgba(10,25,49,0.10)
    func heroShadow() -> some View {
        shadow(color: AppColor.navy.opacity(0.10), radius: 20, x: 0, y: 10)
    }

    /// Accent buton gölgesi — 0 8px 24px rgba(255,107,0,0.25)
    func accentShadow() -> some View {
        shadow(color: AppColor.accent.opacity(0.25), radius: 12, x: 0, y: 8)
    }
}

// MARK: - Ortak görünümler

/// MARKA logosu: logo URL'i yoksa renkli daire üzerinde baş harf.
struct CompanyLogoView: View {
    let logoUrl: String?
    let logoColor: String?
    let initial: String
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let logoUrl, let url = URL(string: logoUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
    }

    private var placeholder: some View {
        ZStack {
            AppColor.fromHex(logoColor).opacity(0.18)
            Text(initial)
                .font(AppFont.font(size: size * 0.4, weight: .heavy))
                .foregroundColor(AppColor.fromHex(logoColor))
        }
    }
}
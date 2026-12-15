//
//  QualityComponents.swift
//  Stajyeri
//
//  Staj Kalite Puanı (trainer_ratings) ortak görsel bileşenleri.
//  Android `QualityComponents.kt` ile birebir aynı sözleşmeyi paylaşır.
//
//  Renk rolleri (DESIGN_TOKENS.md): turuncu = dikkat/premium, mavi = bilgi,
//  gri = pasif. Rozetler her zaman etiketle birlikte gösterilir — renk tek
//  başına anlam taşımaz.
//

import SwiftUI
import Foundation

// MARK: - Rozet rengi rolleri

/// Rozet seviyesinin renk ve zemin rolleri.
enum TrustPalette {

    /// Altın = turuncu (vurgu/premium).
    static let gold = AppColor.accent
    /// Gümüş = mavi (bilgi).
    static let silver = AppColor.info
    /// Bronz = açık turuncu.
    static let bronze = AppColor.accentLight
    /// Rozet yok = gri (pasif).
    static let none = AppColor.textSoft

    static func accentColor(for level: TrustBadgeLevel) -> Color {
        switch level {
        case .gold: return gold
        case .silver: return silver
        case .bronze: return bronze
        case .none: return none
        }
    }

    static func containerColor(for level: TrustBadgeLevel) -> Color {
        switch level {
        case .gold: return AppColor.accentSoft
        case .silver: return AppColor.info.opacity(0.14)
        case .bronze: return AppColor.accentSoft
        case .none: return AppColor.bg
        }
    }
}

// MARK: - Rozet

/// Rozet seviyesi etiketi — "Altın İşletme", "Gümüş İşletme", ...
struct TrustBadgeChip: View {

    let level: TrustBadgeLevel
    var isCompact: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: level.systemImage)
                .font(.system(size: isCompact ? 12 : 13, weight: .semibold))
                .foregroundColor(TrustPalette.accentColor(for: level))

            Text(level.label)
                .font(.system(size: isCompact ? 11 : 12, weight: .bold))
                .foregroundColor(TrustPalette.accentColor(for: level))
        }
        .padding(.horizontal, isCompact ? 8 : 10)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.full, style: .continuous)
                .fill(TrustPalette.containerColor(for: level))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.full, style: .continuous)
                .stroke(TrustPalette.accentColor(for: level).opacity(0.45), lineWidth: 1)
        )
        .accessibilityLabel("Rozet: \(level.label)")
    }
}

// MARK: - Puan başlığı

/// Büyük puan + "/ 5" + rozet + değerlendirme sayısı.
struct TrustScoreHeader: View {

    let score: Double?
    let ratingCount: Int
    let level: TrustBadgeLevel

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            HStack(spacing: AppSpacing.xs) {
                Text(scoreText)
                    .font(AppFont.font(size: 32, weight: .bold))
                    .foregroundColor(AppColor.textStrong)

                Text("/ 5")
                    .font(AppFont.font(size: 15, weight: .semibold))
                    .foregroundColor(AppColor.textSoft)

                Spacer(minLength: AppSpacing.xs)

                TrustBadgeChip(level: level, isCompact: true)
            }

            Text(ratingCount > 0
                 ? "\(ratingCount) öğrenci bu işletmeyi değerlendirdi"
                 : "Henüz öğrenci değerlendirmesi yok — ilk puanı sen ver")
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(scoreText + " / 5, " + level.label)
    }

    private var scoreText: String {
        guard let score else { return "—" }
        return String(format: "%.1f", score)
    }
}

// MARK: - Boyut dökümü

/// Tek kalite boyutu: ikon + etiket + ortalama + çubuk.
struct QualityDimensionRow: View {

    let icon: String
    let label: String
    let value: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                    .frame(width: 18)

                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppColor.textStrong)

                Spacer(minLength: AppSpacing.xs)

                Text(valueText)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppColor.textStrong)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppColor.border)
                        .frame(height: 6)

                    Capsule()
                        .fill(AppColor.primary)
                        .frame(width: max(6, geometry.size.width * progress), height: 6)
                }
            }
            .frame(height: 6)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(valueText) / 5")
    }

    private var valueText: String {
        guard let value else { return "—" }
        return String(format: "%.1f", value)
    }

    private var progress: Double {
        min(max((value ?? 0) / 5.0, 0), 1)
    }
}

/// Dört boyutun dökümü + tavsiye oranı.
///
/// Gizlilik: yorum, öğrenci adı ve usta adı bilinçli olarak yoktur
/// (bkz. API_CONTRACT.md §8).
struct QualityBreakdownBlock: View {

    let breakdown: QualityBreakdown

    var body: some View {
        if breakdown.hasData {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                QualityDimensionRow(icon: "checkmark.shield.fill",
                                     label: "Güvenlik",
                                     value: breakdown.safety)

                QualityDimensionRow(icon: "graduationcap.fill",
                                     label: "Eğitim kalitesi",
                                     value: breakdown.educationQuality)

                QualityDimensionRow(icon: "person.2.fill",
                                     label: "Saygı",
                                     value: breakdown.respect)

                QualityDimensionRow(icon: "wallet.pass.fill",
                                     label: "Ücret düzeni",
                                     value: breakdown.wageOrder)

                if let ratio = breakdown.recommendRatio {
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(TrustPalette.gold)

                        Text("%\(Int(ratio * 100)) öğrenci bu işletmeyi tavsiye ediyor")
                            .font(.system(size: 13))
                            .foregroundColor(AppColor.textMuted)
                    }
                }
            }
        }
    }
}

//
//  JobPostCardView.swift
//  Stajyeri
//
//  İlan kartı v2 — öğrenci çekiciliği için yeniden kurgulandı.
//  Android `ui/components/JobCard.kt` ile **birebir** aynı anatomide.
//
//  NOT: `JobCardView` (İlan Detayı'ndaki yatay "benzer ilanlar" kartı) ayrı
//  bir bileşendir; liste/ana sayfa kartı ile karıştırılmamalıdır.
//

import SwiftUI

/// İlan kartı v2.
///
/// Anatomisi (Android `JobCard` ile birebir):
///  1. logo 48 · başlık (2 satır) · "şirket · şehir/ilçe"  → sağda ücret/kontenjan pill'i
///  2. etiketler (en fazla 3): Onaylı işletme · alan · servis/yemek
///  3. **gerçek** başvuru sayısı  +  "Yeni · 2 saat önce" tazelik satırı
///  4. tek teal eylem: "Hızlı Başvur"
///
/// Sosyal kanıt **gerçek** veridir: `applications` sayımı (API_CONTRACT §4.1.1).
/// Sabit metin havuzu ("Son 2 saatte 8 başvuru") kullanılmaz.
struct JobPostCardView: View {

    let job: JobPost
    /// Gerçek başvuru sayısı. 0 / nil ise sayı satırı **gösterilmez**.
    var applicantCount: Int? = nil
    /// Tek teal eylem — "Hızlı Başvur".
    let onQuickApply: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            NavigationLink(value: job) {
                header
            }
            .buttonStyle(.plain)

            badgeRow

            socialProofRow

            QuickApplyButton(action: onQuickApply)
        }
        .padding(AppSpacing.md)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .cardShadow()
        .accessibilityElement(children: .contain)
    }

    // MARK: - 1) Logo · başlık · meta · pill

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                CompanyLogoView(logoUrl: job.companyDetails?.logoUrl,
                                name: job.companyName,
                                size: 48,
                                cornerRadius: 13)

                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text(job.title.isEmpty ? "İlan" : job.title)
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

                if let pill = wageOrQuotaPill {
                    pill
                }
            }
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(.isButton)
    }

    /// Ücret rozeti (yeşil = kazanç). Ücret yoksa **kontenjan** gösterilir
    /// (turuncu = dikkat): "3 kişi" — öğrenci için "kaç kişi alınacak" bilgisidir.
    private var wageOrQuotaPill: JobMetaPill? {
        if let wage = job.wageInfo?.trimmingCharacters(in: .whitespacesAndNewlines),
           !wage.isEmpty {
            return JobMetaPill(systemName: "wallet.fill",
                               text: wage,
                               tint: AppColor.success,
                               background: AppColor.success.opacity(0.14),
                               border: AppColor.success.opacity(0.28))
        }
        if let quota = job.quota, quota > 0 {
            return JobMetaPill(systemName: "person.2.fill",
                               text: "\(formatTrInt(quota)) kişi",
                               tint: AppColor.accent,
                               background: AppColor.accentSoft,
                               border: AppColor.accentSoft)
        }
        return nil
    }

    // MARK: - 2) Etiketler (kart başına en fazla 3)

    private var badgeRow: some View {
        HStack(spacing: AppSpacing.xs) {
            if job.companyDetails?.hasMasterTrainer == true {
                TrustBadge()
            }

            BadgeView(text: job.fieldDisplay, style: .primary)

            if let amenityText {
                BadgeView(text: amenityText, style: .neutral)
            }
        }
        .lineLimit(1)
    }

    /// Servis / yemek bilgisi tek etikette toplanır (en fazla 3 etiket kuralı).
    private var amenityText: String? {
        switch (job.hasShuttle == true, job.hasLunch == true) {
        case (true, true): return "Servis + Yemek"
        case (true, false): return "Servis"
        case (false, true): return "Yemek"
        default: return nil
        }
    }

    // MARK: - 3) Gerçek başvuru sayısı + tazelik

    private var socialProofRow: some View {
        HStack(spacing: AppSpacing.xs) {
            if let count = applicantCount, count > 0 {
                HStack(spacing: 4) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                        .accessibilityHidden(true)
                    Text("\(formatTrInt(count)) kişi başvurdu")
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(formatTrInt(count)) kişi başvurdu")
            }

            Spacer(minLength: AppSpacing.xs)

            freshnessLabel
        }
    }

    /// "Yeni · 2 saat önce" — 48 saatten yeni ilanlarda turuncu "Yeni" işareti.
    private var freshnessLabel: some View {
        HStack(spacing: 5) {
            if job.isFresh {
                Circle()
                    .fill(AppColor.accent)
                    .frame(width: 6, height: 6)
                    .accessibilityHidden(true)
                Text("Yeni")
                    .fontMeta()
                    .foregroundColor(AppColor.accent)
            }
            Text(job.createdShortText)
                .fontMeta()
                .foregroundColor(AppColor.textFaint)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(job.isFresh
                            ? "Yeni ilan, \(job.createdShortText)"
                            : job.createdShortText)
    }

    // MARK: - Erişilebilirlik

    private var accessibilityText: String {
        var parts = [job.title, job.companyName ?? "İşletme", job.locationText]
        if job.companyDetails?.hasMasterTrainer == true {
            parts.append("Onaylı işletme, usta öğretici mevcut")
        }
        if let count = applicantCount, count > 0 {
            parts.append("\(formatTrInt(count)) kişi başvurdu")
        }
        return parts.joined(separator: ", ")
    }
}

// MARK: - Küçük ikon + metin rozeti (ücret / kontenjan)

/// Küçük ikon + metin rozeti — Android `Pill` ile birebir.
struct JobMetaPill: View {
    let systemName: String
    let text: String
    let tint: Color
    let background: Color
    let border: Color

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: systemName)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(tint)
                .accessibilityHidden(true)
            Text(text)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(tint)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(background))
        .overlay(
            Capsule().stroke(border, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(text)
    }
}

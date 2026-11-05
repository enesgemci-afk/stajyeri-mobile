//
//  JobRowView.swift
//  Stajyeri
//
//  Zengin ilan satırı — Ana Sayfa "Sana Özel" ve İlanlar listesinde AYNI
//  yapı kullanılır (yer sabitliği sözleşmesi §6: ListGroup + satır).
//
//  Satır düzeni: logo · başlık · "{işletme} · {şehir}/{ilçe}"
//                etiketler (TrustBadge · alan · servis/yemek)
//                Hızlı Başvur + sosyal kanıt meta satırı
//

import SwiftUI

struct JobRowView: View {

    let job: JobPost
    /// Sosyal kanıt metni — sabit metinlerden seçilir (gerçek veri gerekmez).
    var socialProof: String = "Son 2 saatte 8 başvuru"
    let onQuickApply: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            NavigationLink(value: job) {
                details
            }
            .buttonStyle(.plain)

            HStack(spacing: AppSpacing.sm) {
                QuickApplyButton(action: onQuickApply)
                Spacer(minLength: AppSpacing.xs)
                Text(socialProof)
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .lineLimit(1)
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.bottom, AppSpacing.sm)
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Satır içeriği (dokunulabilir kısım)

    private var details: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                CompanyLogoView(logoUrl: job.companyDetails?.logoUrl,
                                name: job.companyName,
                                size: 44)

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

            badgeRow
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.md)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Etiketler (kart başına en fazla 3)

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

    /// Servis / yemek bilgisi tek pill'de toplanır (en fazla 3 etiket kuralı).
    private var amenityText: String? {
        switch (job.hasShuttle == true, job.hasLunch == true) {
        case (true, true): return "Servis + Yemek"
        case (true, false): return "Servis"
        case (false, true): return "Yemek"
        default: return nil
        }
    }

    private var accessibilityText: String {
        var parts = [job.title, job.companyName ?? "İşletme", job.locationText]
        if job.companyDetails?.hasMasterTrainer == true {
            parts.append("Onaylı işletme, usta öğretici mevcut")
        }
        return parts.joined(separator: ", ")
    }

    // MARK: - Sosyal kanıt metinleri (sabit)

    static let socialProofPool: [String] = [
        "Son 2 saatte 8 başvuru",
        "Son 5 saatte 12 başvuru",
        "Bugün 6 başvuru",
        "Son 24 saatte 15 başvuru"
    ]

    /// Satır sırasına göre sabit metin seçer (rastgele değil, deterministik).
    static func socialProof(at index: Int) -> String {
        socialProofPool[abs(index) % socialProofPool.count]
    }
}
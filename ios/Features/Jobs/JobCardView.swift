//
//  JobCardView.swift
//  Stajyeri
//
//  İlan kartı — Ana Sayfa, İlanlar ve Favoriler'de ortak kullanılır.
//

import SwiftUI

struct JobCardView: View {

    let job: JobPost
    /// Favori butonu gösterilsin mi?
    var showsFavorite: Bool = false
    var isFavorite: Bool = false
    var onFavoriteToggle: (() -> Void)? = nil

    var body: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                header
                badges
                footer
            }
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Üst satır

    private var header: some View {
        HStack(alignment: .top, spacing: AppSpacing.md) {
            CompanyLogoView(logoUrl: job.companyDetails?.logoUrl,
                            logoColor: job.companyDetails?.logoColor,
                            initial: job.companyDetails?.initial ?? "S",
                            size: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text(job.title)
                    .fontCardTitle()
                    .foregroundColor(AppColor.navy)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(job.companyName ?? "İşletme")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            if showsFavorite {
                Button {
                    onFavoriteToggle?()
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(isFavorite ? AppColor.accent : AppColor.textFaint)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")
            }
        }
    }

    // MARK: - Rozetler

    private var badges: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.sm) {
                BadgeView(text: job.fieldDisplay, style: .primary, systemImage: "graduationcap")
                if job.companyDetails?.hasMasterTrainer == true {
                    BadgeView(text: "Usta Öğretici", style: .success, systemImage: "checkmark.seal")
                }
            }

            HStack(spacing: AppSpacing.sm) {
                IconLabel(systemName: "mappin.and.ellipse", text: job.locationText)
                IconLabel(systemName: "clock", text: job.programShortLabel)
            }
        }
    }

    // MARK: - Alt satır

    private var footer: some View {
        HStack(alignment: .center) {
            if job.hasShuttle == true {
                IconLabel(systemName: "bus", text: "Servis", tint: AppColor.primary)
            }
            if job.hasLunch == true {
                IconLabel(systemName: "fork.knife", text: "Yemek", tint: AppColor.primary)
            }
            Spacer(minLength: 0)
            Text(job.wageInfo?.isEmpty == false ? job.wageText : job.quotaText)
                .fontMeta()
                .foregroundColor(AppColor.textMuted)
                .lineLimit(1)
        }
    }
}

struct JobCardView_Previews: PreviewProvider {
    static var previews: some View {
        JobCardView(job: JobPost(id: "1",
                                title: "Bilişim Teknolojileri Stajyeri",
                                fieldName: "Bilişim Teknolojileri",
                                city: "İstanbul",
                                district: "Kadıköy",
                                hasShuttle: true,
                                hasLunch: true))
            .padding()
            .background(AppColor.bg)
    }
}
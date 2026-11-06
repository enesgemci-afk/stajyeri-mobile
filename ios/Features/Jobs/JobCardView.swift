//
//  JobCardView.swift
//  Stajyeri
//
//  Yatay kaydırmalı "benzer ilanlar" kartı (İlan Detayı ekranı).
//  Tasarım dili: kartsız, boşlukla ayrım; teal = eylem, yeşil = güven.
//

import SwiftUI

struct JobCardView: View {

    let job: JobPost

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            // Üst: logo + başlık + işletme
            HStack(spacing: AppSpacing.sm) {
                CompanyLogoView(
                    logoUrl: job.companyDetails?.logoUrl,
                    name: job.companyName,
                    size: 40,
                    cornerRadius: 11
                )

                VStack(alignment: .leading, spacing: 2) {
                    Text(job.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppColor.textStrong)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Text(job.companyName ?? "Onaylı işletme")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(AppColor.textSoft)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }

            // Meta: konum + program
            HStack(spacing: 5) {
                if let city = job.city, !city.isEmpty {
                    HStack(spacing: 3) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 10, weight: .semibold))
                        Text(city)
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(AppColor.textSoft)
                }

                if let program = job.programType, !program.isEmpty {
                    Text(job.programShortLabel)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppColor.textSoft)
                        .lineLimit(1)
                }
            }

            // Etiketler: en fazla 2 (sözleşme kuralı)
            HStack(spacing: 5) {
                if job.companyDetails?.hasMasterTrainer == true {
                    TrustBadge(text: "Onaylı")
                }

                if let field = job.fieldName, !field.isEmpty {
                    Text(field)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(AppColor.primaryDark)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(AppColor.primarySoft))
                        .lineLimit(1)
                }
            }
        }
        .padding(AppSpacing.md)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .stroke(AppColor.border, lineWidth: 0.5)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(job.title), \(job.companyName ?? "")")
    }
}

// MARK: - Önizleme

struct JobCardView_Previews: PreviewProvider {
    static var previews: some View {
        JobCardView(job: JobPost(id: "1",
                                 title: "MESEM Çırak Stajyeri",
                                 fieldName: "Motorlu Araçlar Teknolojisi",
                                 programType: "MESEM_4_1",
                                 city: "İstanbul",
                                 district: "Kartal"))
            .frame(width: 300)
            .padding()
            .background(AppColor.bg)
    }
}
//
//  WageCalculatorView.swift
//  Stajyeri
//
//  Staj Ücretleri Hesaplayıcı — 3308 sayılı Kanun:
//  çırak/aday çırak net asgari ücretin en az %30'u,
//  kalfalık yeterliliği kazanmış öğrenci en az %50'si.
//  Girdi: eğitim seviyesi + il. Değerler yaklaşıktır.
//

import SwiftUI

struct WageCalculatorView: View {

    @State private var educationLevel = ""
    @State private var city = ""

    /// Oran (0.30 / 0.50)
    private var rate: Double {
        guard !educationLevel.isEmpty else { return 0 }
        return AppConstants.wageRate(forEducationLevel: educationLevel)
    }

    private var monthlyWage: Double {
        AppConstants.netMinimumWageMonthly * rate
    }

    private var dailyWage: Double {
        monthlyWage / 30
    }

    private var ratePercentText: String {
        "\(Int(rate * 100))%"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                introCard
                formCard
                if !educationLevel.isEmpty {
                    resultCard
                }
                legalNote
            }
            .padding(AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Staj Ücretleri")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Giriş

    private var introCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "wallet.pass")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColor.accent)
                    Text("Ne kadar ücret alırım?")
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)
                }

                Text("3308 sayılı Mesleki Eğitim Kanunu'na göre çırak ve öğrencilere ödenecek ücret, net asgari ücret üzerinden hesaplanır. Aşağıdan eğitim seviyeni ve ilini seçerek yaklaşık tutarı görebilirsin.")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Form

    private var formCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                AppPickerField(label: "Eğitim Seviyesi",
                               options: AppConstants.educationLevels,
                               selection: $educationLevel,
                               placeholder: "Seviyenizi seçin")

                AppPickerField(label: "İl",
                               options: AppConstants.turkeyCities,
                               selection: $city,
                               placeholder: "İlinizi seçin")

                if educationLevel.isEmpty {
                    Text("Hesaplama için eğitim seviyesi seçmelisiniz.")
                        .fontMeta()
                        .foregroundColor(AppColor.textFaint)
                }
            }
        }
    }

    // MARK: - Sonuç

    private var resultCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                HStack {
                    Text("Yaklaşık Aylık Ücret (net)")
                        .fontCardTitle()
                        .foregroundColor(AppColor.navy)
                    Spacer()
                    BadgeView(text: ratePercentText, style: .accent, systemImage: "percent")
                }

                Text(currency(monthlyWage))
                    .fontHero()
                    .foregroundColor(AppColor.primary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)

                Divider()

                VStack(spacing: AppSpacing.sm) {
                    InfoRow(label: "Günlük (yaklaşık)",
                            value: currency(dailyWage),
                            icon: "calendar")
                    InfoRow(label: "Yasal oran",
                            value: rateDescription,
                            icon: "doc.text")
                    InfoRow(label: "Asgari ücret (net)",
                            value: currency(AppConstants.netMinimumWageMonthly),
                            icon: "banknote")
                    if !city.isEmpty {
                        InfoRow(label: "İl",
                                value: city,
                                icon: "mappin.and.ellipse")
                    }
                }

                NoticeBanner(
                    text: "Bu değerler 2026 net asgari ücretine göre yaklaşıktır. Kesintiler, damga vergisi ve işveren uygulamaları nedeniyle fiili tutar farklılık gösterebilir.",
                    style: .primary,
                    icon: "info.circle"
                )
            }
        }
    }

    private var rateDescription: String {
        if educationLevel.contains("Kalfa") {
            return "Kalfa — %50 (3308 s. Kanun)"
        }
        if educationLevel.contains("Üniversite") {
            return "Stajyer — %30 (yaklaşık referans)"
        }
        return "Çırak / Stajyer — %30 (3308 s. Kanun)"
    }

    // MARK: - Yasal not

    private var legalNote: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("Bilgi")
                .fontMeta()
                .foregroundColor(AppColor.textMuted)
            Text("4904 sayılı Kanun gereği öğrencilerden iş bulma karşılığı ücret alınamaz. Stajyeri.net, staj arama sürecinde senden hiçbir ücret talep etmez.")
                .fontMeta()
                .foregroundColor(AppColor.textFaint)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Para biçimi

    private func currency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "TRY"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f TL", value)
    }
}

struct WageCalculatorView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            WageCalculatorView()
        }
    }
}
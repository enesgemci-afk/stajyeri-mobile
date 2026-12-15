//
//  WageCalculatorView.swift
//  Stajyeri
//
//  Staj Ücreti Hesapla — 3308 sayılı Kanun:
//  çırak/aday çırak net asgari ücretin en az %30'u,
//  kalfalık yeterliliği kazanmış öğrenci en az %50'si.
//  Girdi: eğitim seviyesi + il. Değerler yaklaşıktır.
//
//  Tasarım sözleşmesi:
//    • Teal = eylem/vurgu, turuncu = oran/dikkat.
//    • Kutu/çizgi yerine ListGroup + boşluk.
//    • Hesap detayı CollapsibleSection ile gizlenir (3-4 aksiyon kuralı).
//

import SwiftUI

struct WageCalculatorView: View {

    @State private var educationLevel = ""
    @State private var city = ""

    /// Oran (0.30 / 0.50). Üniversite stajı için 0 (kanuni taban yok).
    private var rate: Double {
        guard !educationLevel.isEmpty else { return 0 }
        return AppConstants.wageRate(forEducationLevel: educationLevel)
    }

    /// 3308 kapsamı dışı mı? (Üniversite MYO / Lisans stajı)
    private var isUniversityInternship: Bool {
        AppConstants.isUniversityInternship(educationLevel)
    }

    private var monthlyWage: Double {
        AppConstants.netMinimumWageMonthly * rate
    }

    private var dailyWage: Double {
        monthlyWage / 30
    }

    private var yearlyWage: Double {
        monthlyWage * 12
    }

    private var ratePercentText: String {
        if isUniversityInternship { return "Serbest" }
        return "\(Int(rate * 100))%"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                introSection
                inputsSection
                if !educationLevel.isEmpty {
                    resultCard
                }
                howSection
                legalNote
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Staj Ücreti Hesapla")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Kısa açıklama

    private var introSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("3308 sayılı Kanun'a göre ne kadar alacağını gör.")
                .fontBody()
                .foregroundColor(AppColor.textMuted)
                .fixedSize(horizontal: false, vertical: true)

            Text("Çırak %30 · Kalfa %50 — net asgari ücret üzerinden.")
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
        }
        .padding(.horizontal, AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Girdiler

    private var inputsSection: some View {
        ListGroup(header: "Girdiler",
                  footer: "Çırak ve aday çıraklara net asgari ücretin en az %30'u; kalfalık yeterliliği kazanmış öğrencilere en az %50'si ödenir.") {
            AppPickerField(label: "Eğitim Seviyesi",
                           options: AppConstants.educationLevels,
                           selection: $educationLevel,
                           placeholder: "Seviyenizi seçin")
                .padding(AppSpacing.md)

            ListDivider()

            AppPickerField(label: "İl",
                           options: AppConstants.turkeyCities,
                           selection: $city,
                           placeholder: "İlinizi seçin")
                .padding(AppSpacing.md)
        }
    }

    // MARK: - Sonuç kartı

    private var resultCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                HStack {
                    Text(isUniversityInternship ? "Ücret Durumu" : "Yaklaşık Aylık Ücret (net)")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                    Spacer()
                    BadgeView(text: ratePercentText,
                             style: .accent,
                             systemImage: isUniversityInternship ? "hand.raised" : "percent")
                }

                if isUniversityInternship {
                    // 3308 kapsamı dışı — kanuni taban yok, tutar gösterilmez.
                    Text("Serbest pazarlık")
                        .fontHero()
                        .foregroundColor(AppColor.accent)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .accessibilityLabel("Ücret kanunen zorunlu değil, işletmeyle serbestçe belirlenir")

                    VStack(spacing: AppSpacing.sm) {
                        InfoRow(label: "Ücret",
                                value: "Serbest pazarlık",
                                icon: "banknote")
                        InfoRow(label: "Yasal taban",
                                value: "3308 kapsamı dışı — zorunlu değil",
                                icon: "doc.text")
                        InfoRow(label: "SGK primi",
                                value: "Genç İstihdam Paketi — Hazine karşılar",
                                icon: "checkmark.seal.fill")
                        if !city.isEmpty {
                            InfoRow(label: "İl",
                                    value: city,
                                    icon: "mappin.and.ellipse")
                        }
                    }

                    NoticeBanner(
                        text: "Üniversite (MYO / Lisans) stajında ücret kanunen zorunlu değildir ve işletmeyle serbestçe belirlenir. SGK primi ise Genç İstihdam Paketi kapsamında Hazine tarafından karşılanır. CV'nde \"ücretli staj\" tercihi güçlü bir sinyaldir.",
                        style: .primary,
                        icon: "info.circle"
                    )
                } else {
                    Text(currency(monthlyWage))
                        .fontHero()
                        .foregroundColor(AppColor.primary)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .accessibilityLabel("Yaklaşık aylık net ücret: \(currency(monthlyWage))")

                    VStack(spacing: AppSpacing.sm) {
                        InfoRow(label: "Aylık (yaklaşık)",
                                value: currency(monthlyWage),
                                icon: "banknote")
                        InfoRow(label: "Yıllık (yaklaşık)",
                                value: currency(yearlyWage),
                                icon: "calendar")
                        InfoRow(label: "Günlük (yaklaşık)",
                                value: currency(dailyWage),
                                icon: "sun.min")
                        InfoRow(label: "Yasal oran",
                                value: rateDescription,
                                icon: "doc.text")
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
        .padding(.horizontal, AppSpacing.md)
    }

    private var rateDescription: String {
        if educationLevel.contains("Kalfa") {
            return "Kalfa — %50 (3308 s. Kanun)"
        }
        return "Çırak / Stajyer — %30 (3308 s. Kanun)"
    }

    // MARK: - Nasıl hesaplandı?

    private var howSection: some View {
        CollapsibleSection(title: "Nasıl hesaplandı?",
                           systemImage: "function") {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Text("3308 sayılı Mesleki Eğitim Kanunu'na göre stajyerlere ödenecek ücret, net asgari ücret üzerinden hesaplanır:")
                    .fontBody()
                    .foregroundColor(AppColor.textStrong)
                    .fixedSize(horizontal: false, vertical: true)

                InfoRow(label: "Çırak / aday çırak",
                        value: "Net asgari ücretin en az %30'u",
                        icon: "person")
                InfoRow(label: "Kalfa",
                        value: "Net asgari ücretin en az %50'si",
                        icon: "checkmark.seal.fill")

                Text("Hesaplama, 2026 net asgari ücreti (\(currency(AppConstants.netMinimumWageMonthly))) baz alınarak yapılmıştır. İl seçimi bilgilendirme amaçlıdır; asgari ücret Türkiye genelinde aynıdır.")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, AppSpacing.xxs)
        }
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
        .padding(.horizontal, AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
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
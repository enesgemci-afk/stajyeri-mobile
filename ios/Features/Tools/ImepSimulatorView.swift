//
//  ImepSimulatorView.swift
//  Stajyeri
//
//  Akıllı Stajyer Teşvik ve Maliyet Simülatörü (3308 / İMEP).
//
//  Web'deki `/tesvik-simulasyon` sayfasının mobil karşılığıdır — metinler,
//  sabitler ve hesaplama **birebir** aynıdır (web paritesi kuralı).
//
//  Rol notu: Bu ekran **işveren aracıdır**; öğrenci tarafında da hakları
//  görmek için açılabilir. Danışmanlık talebi `simulator_leads` tablosuna
//  yazılır; RLS yetkisi vermiyorsa ekran web'deki talep formuna yönlendirir.
//

import SwiftUI

struct ImepSimulatorView: View {

    @Environment(\.openURL) private var openURL
    @StateObject private var viewModel = ImepSimulatorViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                headerSection
                inputsSection
                resultCard
                statsSection
                notesSection
                ctaSection
                leadFormSection
                legalNote
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Teşvik Simülatörü")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Başlık

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("İŞVEREN ARACI — 3308 / İMEP")
                .fontBadge()
                .foregroundColor(AppColor.accent)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, 5)
                .background(AppColor.accentSoft)
                .clipShape(Capsule())

            Text("Akıllı Stajyer Teşvik ve Maliyet Simülatörü")
                .fontScreenTitle()
                .minimumScaleFactor(0.7)
                .foregroundColor(AppColor.navy)
                .fixedSize(horizontal: false, vertical: true)

            Text("Stajyer alırsanız devletten ne kadar İMEP desteği alacağınızı ve size ne kadara mal olacağını saniyeler içinde görün. \(imepWageYear) brüt asgari ücret (\(imepFormatInt(imepGrossMinWage)) TL) baz alınmıştır.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Girdiler

    private var inputsSection: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                Text("1. Stajyer türünüzü seçin")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)

                VStack(spacing: AppSpacing.xs) {
                    ForEach(ImepInternType.allCases) { type in
                        internTypeRow(type)
                    }
                }

                Divider().overlay(AppColor.border)

                Text("2. Toplam çalışan sayınız")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)

                HStack {
                    TextField("10", text: $viewModel.employeeCountText)
                        .fontBody()
                        .keyboardType(.numberPad)
                        .foregroundColor(AppColor.textStrong)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 48)
                        .background(AppColor.bg)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                .stroke(AppColor.border, lineWidth: 1)
                        )
                        .cornerRadius(AppRadius.md)
                    Spacer()
                }

                Text("Mevzuat gereği çalışan sayınızın %5–%10’u kadar MESEM öğrencisi alabilirsiniz.")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)

                Divider().overlay(AppColor.border)

                Text("3. İşletmeniz OSB içinde mi?")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)

                HStack(spacing: AppSpacing.xs) {
                    osbChoice(title: "OSB içindeyim", isSelected: viewModel.inOsb) {
                        viewModel.inOsb = true
                    }
                    osbChoice(title: "Değilim", isSelected: !viewModel.inOsb) {
                        viewModel.inOsb = false
                    }
                }

                if viewModel.internType == .mtal || viewModel.internType == .summer {
                    Divider().overlay(AppColor.border)

                    Text("4. Ödemek istediğiniz ücret (opsiyonel)")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)

                    Text("Asgari ücretin %\(viewModel.extraWagePct)’i — \(imepFormatInt(Int(round(Double(imepGrossMinWage * viewModel.extraWagePct) / 100.0)))) TL/ay")
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Slider(value: Binding(
                        get: { Double(viewModel.extraWagePct) },
                        set: { viewModel.extraWagePct = Int($0.rounded()) }
                    ), in: 0...100, step: 5)
                    .tint(AppColor.primary)

                    Text("Bu staj türlerinde ücret zorunlu değildir; 0’da bırakırsanız hiç ücret ödemezsiniz.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private func internTypeRow(_ type: ImepInternType) -> some View {
        let selected = viewModel.internType == type
        return Button {
            viewModel.internType = type
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(type.label)
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(selected ? AppColor.primary : AppColor.textStrong)
                    .fixedSize(horizontal: false, vertical: true)
                Text(type.detail)
                    .font(.system(size: 11))
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.sm)
            .background(selected ? AppColor.primarySoft : Color.clear)
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .stroke(selected ? AppColor.primary : AppColor.border, lineWidth: 1)
            )
            .cornerRadius(AppRadius.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(type.label)
        .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
    }

    private func osbChoice(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Text(title)
                .fontMeta()
                .foregroundColor(isSelected ? AppColor.primary : AppColor.textSoft)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .background(isSelected ? AppColor.primarySoft : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(isSelected ? AppColor.primary : AppColor.border, lineWidth: 1)
                )
                .cornerRadius(AppRadius.md)
        }
        .buttonStyle(PressableStyle())
    }

    // MARK: - Sonuç kartı

    private var resultCard: some View {
        let result = viewModel.result
        return VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Öğrenci başına aylık net maliyetiniz")
                .fontBadge()
                .foregroundColor(AppColor.textSoft)

            HStack(alignment: .lastTextBaseline, spacing: AppSpacing.sm) {
                Text("\(imepFormatInt(result.employerCost)) TL")
                    .fontHero()
                    .foregroundColor(AppColor.cyan)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                if result.wagePerIntern > 0 {
                    Text("ücretin %\(result.employerCostPct)’i")
                        .fontMeta()
                        .foregroundColor(AppColor.onDark.opacity(0.8))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.12))
                        .clipShape(Capsule())
                }
            }

            if result.wagePerIntern == 0 {
                resultHint(text: "Bu staj türünde ücret zorunlu değil — hiç ücret ödemeden de stajyer alabilirsiniz.",
                           color: AppColor.success,
                           icon: "checkmark.circle.fill")
            } else if result.employerCost == 0 {
                resultHint(text: "SIFIR MALİYET — öğrenci ücretini İMEP desteği tamamen karşılıyor.",
                           color: AppColor.success,
                           icon: "checkmark.circle.fill")
            } else {
                resultHint(text: "İMEP desteği, maliyetinizi ücretin yalnızca %\(result.employerCostPct)’ine indiriyor.",
                           color: AppColor.accent,
                           icon: "lightbulb.fill")
            }

            HStack(spacing: AppSpacing.lg) {
                Text("Öğrenciye ödenecek brüt ücret: \(imepFormatInt(result.wagePerIntern)) TL")
                    .fontMeta()
                    .foregroundColor(AppColor.onDark)
                Text("İMEP’ten karşılanan: \(imepFormatInt(result.imepSupport)) TL")
                    .fontMeta()
                    .foregroundColor(AppColor.cyan)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.navyDeep)
        .cornerRadius(AppRadius.xl)
        .padding(.horizontal, AppSpacing.md)
    }

    private func resultHint(text: String, color: Color, icon: String) -> some View {
        HStack(spacing: AppSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
                .accessibilityHidden(true)
            Text(text)
                .font(.system(size: 12, weight: .black))
                .foregroundColor(color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - İstatistikler

    private var statsSection: some View {
        let result = viewModel.result
        return VStack(spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.sm) {
                statTile(icon: "person.3.fill",
                         label: "Kontenjanınız",
                         value: "\(result.quotaMin)–\(result.quotaMax)",
                         hint: "öğrenci alabilirsiniz",
                         valueColor: AppColor.textStrong)
                statTile(icon: "checkmark.shield.fill",
                         label: "SGK Priminiz",
                         value: result.sgkCovered ? "0 TL" : "—",
                         hint: "devletçe karşılanıyor",
                         valueColor: AppColor.success)
            }
            HStack(spacing: AppSpacing.sm) {
                statTile(icon: "sparkles",
                         label: "Aylık toplam destek",
                         value: "\(imepFormatInt(result.monthlySupportMax)) TL",
                         hint: "tüm kontenjan dolarsa",
                         valueColor: AppColor.primary)
                statTile(icon: "calendar",
                         label: "Yıllık toplam",
                         value: "\(imepFormatInt(result.yearlySupportMax)) TL",
                         hint: "12 ay × maks. kontenjan",
                         valueColor: AppColor.textStrong)
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private func statTile(icon: String,
                          label: String,
                          value: String,
                          hint: String,
                          valueColor: Color) -> some View {
        CardView(padding: AppSpacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(AppColor.primary)
                        .accessibilityHidden(true)
                    Text(label)
                        .fontBadge()
                        .foregroundColor(AppColor.textSoft)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                Text(value)
                    .font(.system(size: 18, weight: .black))
                    .foregroundColor(valueColor)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text(hint)
                    .font(.system(size: 11))
                    .foregroundColor(AppColor.textSoft)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
    }

    // MARK: - Ayrıntı notları

    private var notesSection: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Text("Hesaplamanın ayrıntıları")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)

                ForEach(viewModel.result.notes, id: \.self) { note in
                    HStack(alignment: .top, spacing: AppSpacing.xs) {
                        Image(systemName: "lightbulb.fill")
                            .font(.system(size: 12))
                            .foregroundColor(AppColor.accent)
                            .accessibilityHidden(true)
                        Text(note)
                            .fontMeta()
                            .foregroundColor(AppColor.textMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - CTA bandı

    private var ctaSection: some View {
        let result = viewModel.result
        return VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Stajyeriniz size \(result.employerCost == 0 ? "SIFIR" : "%\(result.employerCostPct)") maliyetle geliyor.")
                .font(.system(size: 18, weight: .black))
                .foregroundColor(AppColor.onDark)
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .top, spacing: AppSpacing.xs) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(AppColor.onDark.opacity(0.75))
                    .accessibilityHidden(true)
                Text("İMEP kontenjanları dönem başlarında hızla dolar — ilanınızı bugün yayınlayın, öğrenciler bu hafta başvursun.")
                    .fontMeta()
                    .foregroundColor(AppColor.onDark.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }

            AccentButton(title: "Ücretsiz İlan Ver") {
                if let url = AppConstants.publicURL(path: "/ilan-ver") {
                    openURL(url)
                }
            }
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [AppColor.navyDeep, AppColor.primary],
                           startPoint: .leading,
                           endPoint: .trailing)
        )
        .cornerRadius(AppRadius.xl)
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Danışmanlık formu

    private var leadFormSection: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                        .accessibilityHidden(true)
                    Text("Ücretsiz İMEP danışmanlığı isteyin")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                }

                Text("Hesabınızı uzmanımız teyit etsin; 1 iş günü içinde sizi arayalım. Ücretsizdir, taahhüt yoktur.")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)

                if viewModel.leadSent {
                    HStack(alignment: .top, spacing: AppSpacing.xs) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(AppColor.success)
                            .accessibilityHidden(true)
                        Text(ErrorTexts.imepLeadSent)
                            .fontMeta()
                            .foregroundColor(AppColor.success)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(AppSpacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppColor.success.opacity(0.12))
                    .cornerRadius(AppRadius.md)
                } else {
                    AppTextField(label: "İşletme adı (opsiyonel)",
                                 placeholder: "Örn: Eren Otomotiv Ltd. Şti.",
                                 text: $viewModel.leadCompanyName)

                    AppTextField(label: "Ad Soyad *",
                                 placeholder: "Örn: Ahmet Yılmaz",
                                 text: $viewModel.leadContactName)

                    AppTextField(label: "Telefon *",
                                 placeholder: "05XX XXX XX XX",
                                 text: $viewModel.leadPhone,
                                 keyboardType: .phonePad)

                    if let error = viewModel.leadError {
                        NoticeBanner(text: error, style: .danger, icon: "exclamationmark.triangle.fill")
                    }

                    PrimaryButton(title: viewModel.leadSending ? "Gönderiliyor…" : "Beni Arayın — Ücretsiz",
                                 isLoading: viewModel.leadSending) {
                        viewModel.submitLead()
                    }

                    if viewModel.leadError != nil {
                        SecondaryButton(title: "Web'den talep oluştur") {
                            if let url = AppConstants.publicURL(path: "/tesvik-simulasyon") {
                                openURL(url)
                            }
                        }
                    }

                    Text("Bilgileriniz yalnızca danışmanlık talebiniz için kullanılır, KVKK kapsamında korunur.")
                        .font(.system(size: 11))
                        .foregroundColor(AppColor.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Yasal not

    private var legalNote: some View {
        Text("Bu hesaplama \(imepWageYear) yılı brüt asgari ücreti (\(imepFormatInt(imepGrossMinWage)) TL) baz alarak bilgilendirme amaçlı yapılmıştır; kesin tutarlar için MEB mesleki eğitim biriminizden ve SGK’dan teyit alınız.")
            .fontMeta()
            .foregroundColor(AppColor.textSoft)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, AppSpacing.lg)
            .frame(maxWidth: .infinity)
    }
}

struct ImepSimulatorView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ImepSimulatorView()
        }
    }
}

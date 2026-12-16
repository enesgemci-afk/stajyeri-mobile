//
//  OnYaziView.swift
//  Stajyeri
//
//  Staj Başvurusunda Ön Yazı Nasıl Yazılır? — 5 kural ve 4 hazır şablon.
//  Web kaynağı: app/rehber/onyazi/page.tsx.
//

import SwiftUI

struct OnYaziView: View {

    @StateObject private var viewModel = OnYaziViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                introductionSection
                tipsSection
                templatesSection
                crossLinksSection
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Ön Yazı Örnekleri")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Başlık

    private var introductionSection: some View {
        VStack(spacing: AppSpacing.sm) {
            HStack(spacing: 5) {
                Image(systemName: "sparkles")
                    .font(.system(size: 11, weight: .bold))
                Text("REHBER")
                    .fontTag()
            }
            .foregroundColor(AppColor.primary)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(AppColor.primarySoft)
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.full, style: .continuous)
                    .stroke(AppColor.primary.opacity(0.20), lineWidth: 1)
            )
            .clipShape(Capsule())

            Text("Staj Başvurusunda Ön Yazı Nasıl Yazılır?")
                .fontScreenTitle()
                .foregroundColor(AppColor.navy)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text("Ön yazı, başvuru formundaki \"kendini tanıt\" kutusuna yazacağın kısa mesajdır. Aşağıdaki hazır şablonlardan birini kopyala, köşeli parantezli yerleri kendine göre doldur ve başvurunu gönder.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - 5 altın kural

    private var tipsSection: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(AppColor.accent)
                    Text("5 Altın Kural")
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)
                }

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    ForEach(viewModel.tips, id: \.self) { tip in
                        HStack(alignment: .top, spacing: AppSpacing.xs) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(AppColor.primary)
                                .frame(width: 18, height: 20)
                                .accessibilityHidden(true)
                            Text(tip)
                                .fontBody()
                                .foregroundColor(AppColor.textMuted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Şablonlar

    private var templatesSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(AppColor.primary)
                Text("Hazır Şablonlar")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)
            }
            .padding(.horizontal, AppSpacing.md)

            VStack(spacing: AppSpacing.md) {
                ForEach(viewModel.examples) { example in
                    OnYaziTemplateCard(
                        example: example,
                        isCopied: viewModel.copiedExampleID == example.id,
                        copyAction: { viewModel.copy(example) }
                    )
                }
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }

    // MARK: - Çapraz bağlantılar

    private var crossLinksSection: some View {
        VStack(spacing: AppSpacing.sm) {
            NavigationLink {
                CVView()
            } label: {
                OnYaziCrossLinkCard(title: "CV'ni de hazırla",
                                   description: "Ücretsiz CV oluşturucuyla ön yazını güçlendir.",
                                   icon: "wrench.and.screwdriver.fill")
            }
            .buttonStyle(.plain)

            NavigationLink {
                JobSearchResultView()
            } label: {
                OnYaziCrossLinkCard(title: "Aktif ilanları gör",
                                   description: "Hazırsan onaylı işletmelerin ilanlarına başvur.",
                                   icon: "chevron.right")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, AppSpacing.md)
    }
}

// MARK: - Şablon kartı

private struct OnYaziTemplateCard: View {
    let example: OnYaziExampleItem
    let isCopied: Bool
    let copyAction: () -> Void

    var body: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(example.title)
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(example.when)
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: AppSpacing.xs)

                    Button {
                        copyAction()
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
                                .font(.system(size: 11, weight: .bold))
                            Text(isCopied ? "Kopyalandı" : "Şablonu Kopyala")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundColor(AppColor.onBrand)
                        .padding(.horizontal, AppSpacing.sm)
                        .frame(minHeight: 44)
                        .background(AppColor.primary)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isCopied ? "Şablon kopyalandı" : "Şablonu kopyala")
                }

                Text(example.body)
                    .fontBody()
                    .foregroundColor(AppColor.textMuted)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(AppSpacing.md)
                    .background(AppColor.bg)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(AppColor.border, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
            }
        }
    }
}

// MARK: - Çapraz bağlantı kartı

private struct OnYaziCrossLinkCard: View {
    let title: String
    let description: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                Text(title)
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(description)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .cardShadow()
    }
}

struct OnYaziView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            OnYaziView()
        }
    }
}

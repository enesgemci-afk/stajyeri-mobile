//
//  InterviewQuestionsView.swift
//  Stajyeri
//
//  Staj Mülakatında Sorulan Sorular — 8 genel soru ve alana özel sorular.
//  Web kaynağı: app/rehber/mulakat-sorulari/page.tsx.
//

import SwiftUI

struct InterviewQuestionsView: View {

    @StateObject private var viewModel = InterviewQuestionsViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                introductionSection
                practiceCard
                generalQuestionsSection
                fieldQuestionsSection
                crossLinksSection
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Mülakat Soruları")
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

            Text("Staj Mülakatında Sorulan Sorular")
                .fontScreenTitle()
                .foregroundColor(AppColor.navy)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text("İşletmeler stajyer ararken genelde aynı soruları sorar. Aşağıdaki soruları önceden yanıtlayıp provasını yaparsan mülakatta çok daha rahat olursun.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Prova CTA

    private var practiceCard: some View {
        Link(destination: URL(string: "https://www.stajyeri.net/rehber/mulakat-provasi")!) {
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                        .fill(AppColor.primarySoft)
                        .frame(width: 46, height: 46)
                    Image(systemName: "sparkles")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Kronometreli Mülakat Provası yap")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                    Text("6 soru, soru başına 2 dakika; cevaplarını yaz, kendini puanla, hazır olup olmadığını gör.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(AppColor.primary)
                    .accessibilityHidden(true)
            }
            .padding(AppSpacing.lg)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                    .stroke(AppColor.border, lineWidth: 1)
            )
            .cardShadow()
        }
        .buttonStyle(.plain)
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Genel sorular

    private var generalQuestionsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "questionmark.bubble.fill")
                    .foregroundColor(AppColor.primary)
                Text("Her Mülakatta Sorulan 8 Soru")
                    .fontSectionTitle()
                    .foregroundColor(AppColor.navy)
            }
            .padding(.horizontal, AppSpacing.md)

            VStack(spacing: AppSpacing.sm) {
                ForEach(Array(viewModel.generalQuestions.enumerated()), id: \.element.id) { index, item in
                    InterviewGeneralQuestionCard(number: index + 1, item: item)
                }
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }

    // MARK: - Alan bazlı sorular

    private var fieldQuestionsSection: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .foregroundColor(AppColor.primary)
                    Text("Alanına Özel Sorular")
                        .fontSectionTitle()
                        .foregroundColor(AppColor.navy)
                }

                Text("Meslek alanını seç; o alanda iş verenlerin merak ettiği soruları ve ipuçlarını gör.")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)

                AppPickerField(label: "Meslek alanı",
                               options: AppConstants.mesemFields,
                               selection: $viewModel.selectedField,
                               placeholder: "Meslek alanı seç...")

                if viewModel.fieldQuestions.isEmpty {
                    Text("Yukarıdan alan seçtiğinde burada sorular listelenecek.")
                        .fontMeta()
                        .foregroundColor(AppColor.textFaint)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppSpacing.md)
                } else {
                    VStack(spacing: AppSpacing.sm) {
                        ForEach(viewModel.fieldQuestions) { item in
                            InterviewFieldQuestionCard(item: item)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Çapraz bağlantılar

    private var crossLinksSection: some View {
        VStack(spacing: AppSpacing.sm) {
            NavigationLink {
                FieldTestView()
            } label: {
                CrossLinkCard(title: "Alanını seçemiyor musun?",
                              description: "6 soruluk testle sana uygun meslek alanlarını keşfet.",
                              icon: "sparkles")
            }
            .buttonStyle(.plain)

            NavigationLink {
                JobSearchResultView()
            } label: {
                CrossLinkCard(title: "Aktif ilanları gör",
                              description: "Hazırsan onaylı işletmelerin ilanlarına başvur.",
                              icon: "chevron.right")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, AppSpacing.md)
    }
}

// MARK: - Genel soru kartı

private struct InterviewGeneralQuestionCard: View {
    let number: Int
    let item: InterviewQuestionItem

    var body: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack(alignment: .top, spacing: AppSpacing.xs) {
                    Text("\(number)")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(AppColor.primary)
                        .frame(width: 22, height: 22)
                        .background(AppColor.primarySoft)
                        .clipShape(Circle())
                        .accessibilityHidden(true)

                    Text(item.question)
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(alignment: .top, spacing: AppSpacing.xs) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppColor.accent)
                        .frame(width: 16, height: 18)
                        .accessibilityHidden(true)
                    Text(item.tip)
                        .fontMeta()
                        .foregroundColor(AppColor.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.leading, 28)
            }
        }
    }
}

// MARK: - Alan sorusu kartı

private struct InterviewFieldQuestionCard: View {
    let item: InterviewQuestionItem

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: AppSpacing.xs) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                    .frame(width: 18, height: 20)
                    .accessibilityHidden(true)
                Text(item.question)
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text("💡 \(item.tip)")
                .fontMeta()
                .foregroundColor(AppColor.textMuted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 22)
        }
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.bg)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
    }
}

// MARK: - Çapraz bağlantı kartı

private struct CrossLinkCard: View {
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

struct InterviewQuestionsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            InterviewQuestionsView()
        }
    }
}

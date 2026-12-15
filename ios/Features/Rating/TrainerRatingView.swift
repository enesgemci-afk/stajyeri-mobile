//
//  TrainerRatingView.swift
//  Stajyeri
//
//  Staj Kalite Puanı ekranı — API_CONTRACT.md §4.10.
//
//  Akış: Başvurular → onaylı staj → "Stajı Değerlendir" → 4 boyut + yorum.
//  Kaydedilen puan işletmenin herkese açık güven rozetini besler.
//
//  Tasarım sözleşmesi:
//    • Teal = eylem, turuncu = dikkat/premium, gri = pasif.
//    • Kutu yerine ListGroup + boşluk; 8pt ızgara.
//    • Dokunma hedefi en az 44pt.
//

import SwiftUI

struct TrainerRatingView: View {

    let application: Application
    let companyId: String

    @StateObject private var viewModel: TrainerRatingViewModel
    @Environment(\.dismiss) private var dismiss

    init(application: Application, companyId: String) {
        self.application = application
        self.companyId = companyId
        _viewModel = StateObject(wrappedValue: TrainerRatingViewModel(application: application,
                                                                      companyId: companyId))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                heroSection

                if viewModel.hasExisting {
                    existingSection
                } else {
                    introSection
                    dimensionsSection
                    trainerSection
                    commentSection
                    recommendSection
                    submitSection
                }
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.bottomBar)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Stajı Değerlendir")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadIfNeeded()
        }
        .alert("Bilgi", isPresented: Binding(
            get: { viewModel.message != nil },
            set: { if !$0 { viewModel.message = nil } }
        )) {
            Button("Tamam", role: .cancel) { viewModel.message = nil }
        } message: {
            Text(viewModel.message ?? "")
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(spacing: 6) {
                Image(systemName: "star.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(AppColor.accent)
                Text("STAJ KALİTE PUANI")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.2)
                    .foregroundColor(Color(hex: 0xB9C8DC))
            }

            Text(viewModel.companyName)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(viewModel.jobTitle)
                .font(.system(size: 13))
                .foregroundColor(Color(hex: 0xB9C8DC))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.lg)
        .background(
            LinearGradient(colors: [Color(hex: 0x0A1931), Color(hex: 0x143258)],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
        )
        .cornerRadius(AppRadius.lg)
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - Açıklama

    private var introSection: some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("Puanın diğer öğrencilere yardımcı olur")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)

                Text("Stajini bitirdin; şimdi bir sonraki öğrenci için bu işletmenin nasıl " +
                     "olduğunu anlat. Puanların işletmenin güven rozetini oluşturur ve " +
                     "iyi işletmelerin öğrenci bulmasını sağlar.")
                    .font(.system(size: 13))
                    .foregroundColor(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - Dört boyut

    private var dimensionsSection: some View {
        ListGroup(header: "Kalite boyutları") {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("Her başlık 1 (çok kötü) ile 5 (çok iyi) arasında.")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .padding(AppSpacing.md)
            }

            ListDivider()

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                StarRatingPicker(icon: "checkmark.shield.fill",
                                 title: "Güvenlik",
                                 helper: "Çalışma ortamının güvenliği ve koruyucu ekipman.",
                                 value: $viewModel.safety)
            }
            .padding(AppSpacing.md)

            ListDivider()

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                StarRatingPicker(icon: "graduationcap.fill",
                                 title: "Eğitim kalitesi",
                                 helper: "Usta öğretici ve işletmenin öğretim desteği.",
                                 value: $viewModel.educationQuality)
            }
            .padding(AppSpacing.md)

            ListDivider()

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                StarRatingPicker(icon: "person.2.fill",
                                 title: "Saygı",
                                 helper: "Öğrenciye yaklaşım ve iletişim.",
                                 value: $viewModel.respect)
            }
            .padding(AppSpacing.md)

            ListDivider()

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                StarRatingPicker(icon: "wallet.pass.fill",
                                 title: "Ücret düzeni",
                                 helper: "3308 kapsamındaki ücretin zamanında ve eksiksiz ödenmesi.",
                                 value: $viewModel.wageOrder)
            }
            .padding(AppSpacing.md)
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - Usta öğretici

    private var trainerSection: some View {
        ListGroup(header: "Usta öğretici") {
            AppTextField(label: "Ad soyad",
                         placeholder: "Örn. Mehmet Yılmaz",
                         text: $viewModel.trainerName,
                         autocapitalization: .words)
                .padding(AppSpacing.md)
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - Yorum

    private var commentSection: some View {
        ListGroup(header: "Deneyimin") {
            VStack(alignment: .leading, spacing: 6) {
                Text("Kısa yorumun (isteğe bağlı)")
                    .fontMeta()
                    .foregroundColor(AppColor.textMuted)

                TextEditor(text: $viewModel.comment)
                    .fontBody()
                    .foregroundColor(AppColor.textStrong)
                    .frame(minHeight: 120)
                    .padding(AppSpacing.xs)
                    .background(AppColor.bg)
                    .cornerRadius(AppRadius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(AppColor.border, lineWidth: 1)
                    )
                    .accessibilityLabel("Deneyim yorumu")
            }
            .padding(AppSpacing.md)
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - Tavsiye

    private var recommendSection: some View {
        CardView(padding: AppSpacing.md) {
            HStack(spacing: AppSpacing.md) {
                Image(systemName: "star.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColor.accent)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Tavsiye ederim")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                    Text("Bu staj yerini başka öğrencilere önerirsin.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                }

                Spacer(minLength: 0)

                Toggle("", isOn: $viewModel.wouldRecommend)
                    .labelsHidden()
                    .tint(AppColor.primary)
                    .accessibilityLabel("Tavsiye ederim")
            }
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - Gönder

    private var submitSection: some View {
        PrimaryButton(title: "Değerlendirmeyi Gönder",
                      isLoading: viewModel.isSubmitting) {
            Task { await viewModel.submit() }
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - Zaten değerlendirildi

    private var existingSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            CardView(padding: AppSpacing.lg) {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(AppColor.primary)
                        Text("Değerlendirmen kaydedildi")
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)
                    }

                    Text("Bu staj için tek değerlendirme yapılabilir.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)

                    ListDivider()

                    ForEach(viewModel.existingRows, id: \.label) { row in
                        HStack {
                            Text(row.label)
                                .font(.system(size: 13))
                                .foregroundColor(AppColor.textMuted)
                            Spacer(minLength: AppSpacing.sm)
                            HStack(spacing: 2) {
                                ForEach(1...5, id: \.self) { index in
                                    Image(systemName: index <= (row.value ?? 0) ? "star.fill" : "star")
                                        .font(.system(size: 12))
                                        .foregroundColor(index <= (row.value ?? 0)
                                                         ? AppColor.accent
                                                         : AppColor.borderSoft)
                                }
                            }
                            Text(row.value.map { "\($0)" } ?? "—")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(AppColor.textStrong)
                                .frame(width: 22, alignment: .trailing)
                        }
                    }

                    if let name = viewModel.existing?.trainerName, !name.isEmpty {
                        ListDivider()
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Usta öğretici")
                                .fontMeta()
                                .foregroundColor(AppColor.textSoft)
                            Text(name)
                                .font(.system(size: 13))
                                .foregroundColor(AppColor.textStrong)
                        }
                    }

                    if let comment = viewModel.existing?.comment, !comment.isEmpty {
                        ListDivider()
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Yorumun")
                                .fontMeta()
                                .foregroundColor(AppColor.textSoft)
                            Text(comment)
                                .font(.system(size: 13))
                                .foregroundColor(AppColor.textStrong)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

            SecondaryButton(title: "Kapat") {
                dismiss()
            }
        }
        .padding(.horizontal, AppSpacing.screen)
    }
}

// MARK: - Yıldız puanlama

/// 1-5 yıldızla puanlama girişi (dokunma hedefi 44pt).
private struct StarRatingPicker: View {

    let icon: String
    let title: String
    let helper: String?
    @Binding var value: Int

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                    .frame(width: 22)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                    if let helper {
                        Text(helper)
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer(minLength: 0)

                Text(value > 0 ? "\(value) / 5" : "—")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(value > 0 ? AppColor.accent : AppColor.textFaint)
            }

            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { index in
                    Button {
                        value = index
                    } label: {
                        Image(systemName: index <= value ? "star.fill" : "star")
                            .font(.system(size: 22))
                            .foregroundColor(index <= value ? AppColor.accent : AppColor.textFaint)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(title) \(index) puan")
                }
            }
        }
    }
}

// MARK: - Yardımcı

private extension TrainerRatingViewModel {

    /// Zaten değerlendirildiyse gösterilecek boyut satırları.
    var existingRows: [(label: String, value: Int?)] {
        guard let rating = existing else { return [] }
        return [
            ("Güvenlik", rating.safety),
            ("Eğitim kalitesi", rating.educationQuality),
            ("Saygı", rating.respect),
            ("Ücret düzeni", rating.wageOrder)
        ]
    }
}

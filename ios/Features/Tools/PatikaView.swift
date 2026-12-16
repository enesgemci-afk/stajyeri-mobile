//
//  PatikaView.swift
//  Stajyeri
//
//  Staj Patikası — 3 adımlı akış: durum, hedef ve kişisel yol haritası.
//  Web kaynağı: app/patika/PatikaClient.tsx.
//

import SwiftUI

struct PatikaView: View {

    @StateObject private var viewModel = PatikaViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                switch viewModel.step {
                case .introduction:
                    introductionView
                case .status:
                    statusView
                case .goal:
                    goalView
                case .result:
                    resultView
                }
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Staj Patikası")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 0. Tanıtım

    private var introductionView: some View {
        VStack(spacing: AppSpacing.xl) {
            VStack(spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "flag.fill")
                        .font(.system(size: 12, weight: .bold))
                    Text("Çıraktan Ustaya Yol Haritası")
                        .fontTag()
                }
                .foregroundColor(AppColor.cyan)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.xs)
                .background(AppColor.primary.opacity(0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.full, style: .continuous)
                        .stroke(AppColor.primary.opacity(0.30), lineWidth: 1)
                )
                .clipShape(Capsule())

                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text("Staj ")
                        .foregroundColor(.white)
                    Text("Patikanı")
                        .foregroundColor(AppColor.primary)
                    Text(" Oluştur")
                        .foregroundColor(.white)
                }
                .fontScreenTitle()
                .multilineTextAlignment(.center)

                Text("Nerede olduğunu ve nereye gitmek istediğini söyle; çıraklıktan ustalığa, üniversiteye veya kendi işyerine uzanan yol haritanı aşama aşama çıkaralım. Ücret hakların ve gereken belgeler dahil — ücretsiz.")
                    .fontBody()
                    .foregroundColor(.white.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: AppSpacing.sm) {
                    introductionStep(number: 1,
                                     title: "Durumunu seç",
                                     description: "8. sınıf mı, çırak mı, kalfa mı, mezun mu?")
                    introductionStep(number: 2,
                                     title: "Hedefini gir",
                                     description: "Usta belgesi, işyeri, üniversite veya maaşlı iş.")
                    introductionStep(number: 3,
                                     title: "Patikan hazır",
                                     description: "Aşamalar, belgeler ve ücret hakların listeli.")
                }

                PrimaryButton(title: "Patikamı Oluştur") {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        viewModel.step = .status
                    }
                }

                HStack(spacing: 2) {
                    Text("Alanını henüz seçmediysen önce ")
                    NavigationLink {
                        FieldTestView()
                    } label: {
                        Text("Alan Seçim Testini")
                            .foregroundColor(AppColor.cyan)
                    }
                    .buttonStyle(.plain)
                    Text(" çözebilirsin.")
                }
                .fontMeta()
                .foregroundColor(.white.opacity(0.58))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [Color(hex: 0x0A1931), Color(hex: 0x10294D)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
            .heroShadow()
            .padding(.horizontal, AppSpacing.md)
        }
    }

    private func introductionStep(number: Int, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            Text("\(number)")
                .font(.system(size: 11, weight: .black))
                .foregroundColor(Color(hex: 0x0A1931))
                .frame(width: 26, height: 26)
                .background(AppColor.primary)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                Text(description)
                    .fontMeta()
                    .foregroundColor(.white.opacity(0.56))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(AppSpacing.md)
        .background(.white.opacity(0.05))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
    }

    // MARK: - 1. Durum seçimi

    private var statusView: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xl) {
            PatikaStepHeader(current: 1,
                              title: "Şu an neredesin?",
                              description: "Durumunu seç — patikan tam buradan başlayacak, gerisi gelmeyecek.")

            VStack(spacing: AppSpacing.sm) {
                ForEach(PatikaContent.statuses) { status in
                    Button {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            viewModel.chooseStatus(status.id)
                        }
                    } label: {
                        HStack(spacing: AppSpacing.md) {
                            Text(status.emoji)
                                .font(.system(size: 24))
                                .frame(width: 38, height: 38)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(status.label)
                                    .font(.system(size: 15.5, weight: .semibold))
                                    .foregroundColor(AppColor.textStrong)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(status.description)
                                    .fontMeta()
                                    .foregroundColor(AppColor.textSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            Spacer(minLength: AppSpacing.xs)

                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(AppColor.textFaint)
                        }
                        .padding(AppSpacing.md)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                                .stroke(AppColor.border, lineWidth: 1)
                        )
                        .cardShadow()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(status.label)
                    .accessibilityHint(status.description)
                }
            }

            SecondaryButton(title: "Geri") {
                withAnimation(.easeInOut(duration: 0.22)) {
                    viewModel.goBack()
                }
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }

    // MARK: - 2. Hedef seçimi

    private var goalView: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xl) {
            PatikaStepHeader(current: 2,
                              title: "Hedefin ne?",
                              description: "Bir hedef seç; alan bilgisi opsiyonel ama seçersen patikan alanına özel çıkar.")

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: AppSpacing.sm)],
                      spacing: AppSpacing.sm) {
                ForEach(PatikaContent.goals) { goal in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.chooseGoal(goal.id)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            HStack(spacing: AppSpacing.xs) {
                                Text(goal.emoji)
                                    .font(.system(size: 20))
                                Text(goal.label)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(AppColor.textStrong)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                                if viewModel.selectedGoal == goal.id {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(AppColor.primary)
                                }
                            }
                            Text(goal.description)
                                .fontMeta()
                                .foregroundColor(AppColor.textSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(AppSpacing.md)
                        .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
                        .background(viewModel.selectedGoal == goal.id ? AppColor.primarySoft : AppColor.surface)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                                .stroke(viewModel.selectedGoal == goal.id ? AppColor.primary : AppColor.border,
                                        lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(goal.label)
                    .accessibilityHint(goal.description)
                    .accessibilityAddTraits(viewModel.selectedGoal == goal.id ? [.isSelected, .isButton] : .isButton)
                }
            }
            .padding(.horizontal, AppSpacing.md)

            CardView(padding: AppSpacing.md) {
                AppPickerField(label: "Meslek Alanın (opsiyonel)",
                               options: AppConstants.mesemFields,
                               selection: $viewModel.selectedField,
                               placeholder: "Şimdilik belirsiz — genel patika çıkarılsın")
            }
            .padding(.horizontal, AppSpacing.md)

            VStack(spacing: AppSpacing.sm) {
                PrimaryButton(title: "Patikamı Göster",
                              isEnabled: viewModel.selectedGoal != nil) {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        viewModel.showResult()
                    }
                }

                SecondaryButton(title: "Geri") {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        viewModel.goBack()
                    }
                }
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }

    // MARK: - 3. Sonuç

    @ViewBuilder
    private var resultView: some View {
        if let result = viewModel.result {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                resultHero(result)

                VStack(spacing: AppSpacing.lg) {
                    ForEach(Array(result.stages.enumerated()), id: \.element.id) { index, stage in
                        stageView(stage, displayIndex: index + 1)
                    }
                }

                wageMilestonesView(result)

                NoticeBanner(text: result.supportNote,
                             style: .info,
                             icon: "info.circle")

                // "İMEP nedir?" — web'deki /imep rehberini açar.
                Link(destination: URL(string: "https://www.stajyeri.net/imep")!) {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 13, weight: .semibold))
                        Text("İMEP nedir? →")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(AppColor.primary)
                    .padding(.horizontal, AppSpacing.xs)
                    .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, AppSpacing.md)

                if !viewModel.selectedField.isEmpty {
                    selectedFieldView
                }

                resultCTA

                resultActions

                Text("Bu patika 3308 sayılı Meslekî Eğitim Kanunu ve MEB uygulamalarına göre bilgi amaçlı hazırlanmıştır; nihai kararlarda okulunun müdürlüğü ve MEB mesleki eğitim biriminden teyit al.")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, AppSpacing.md)
            }
        } else {
            EmptyStateView(icon: "map",
                           title: "Patika hazır değil",
                           message: "Durumunu ve hedefini seçerek yeniden başla.")
        }
    }

    private func resultHero(_ result: PatikaResult) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.xs) {
                    Text("\(result.status.emoji) \(result.status.label)")
                        .fontTag()
                        .foregroundColor(.white.opacity(0.82))
                        .padding(.horizontal, AppSpacing.sm)
                        .padding(.vertical, AppSpacing.xs)
                        .background(.white.opacity(0.10))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.full, style: .continuous)
                                .stroke(.white.opacity(0.15), lineWidth: 1)
                        )
                        .clipShape(Capsule())

                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(AppColor.primary)

                    Text("Hedef: \(result.goal.emoji) \(result.goal.label)")
                        .fontTag()
                        .foregroundColor(AppColor.cyan)
                        .padding(.horizontal, AppSpacing.sm)
                        .padding(.vertical, AppSpacing.xs)
                        .background(AppColor.primary.opacity(0.20))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.full, style: .continuous)
                                .stroke(AppColor.primary.opacity(0.30), lineWidth: 1)
                        )
                        .clipShape(Capsule())
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text("Senin Staj Patikan ")
                    .foregroundColor(.white)
                Text("hazır")
                    .foregroundColor(AppColor.primary)
            }
            .fontScreenTitle()

            Text("\(trackDescription(result.track)) · \(result.stages.count) aşama")
                .fontMeta()
                .foregroundColor(.white.opacity(0.58))
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color(hex: 0x0A1931), Color(hex: 0x10294D)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
        .padding(.horizontal, AppSpacing.md)
    }

    private func trackDescription(_ track: PatikaTrack) -> String {
        switch track {
        case .mtal:
            return "Meslek lisesi (3+2) rotası — 3308 kapsamında"
        case .mesem:
            return "MESEM çıraklık rotası — 3308 kapsamında"
        }
    }

    private func stageView(_ stage: PatikaStage, displayIndex: Int) -> some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            Text(stage.emoji)
                .font(.system(size: 20))
                .frame(width: 42, height: 42)
                .background(AppColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(AppColor.border, lineWidth: 1)
                )
                .cardShadow()
                .accessibilityHidden(true)

            CardView(padding: AppSpacing.md) {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    HStack(alignment: .top, spacing: AppSpacing.xs) {
                        Text("\(displayIndex). \(stage.title)")
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }

                    HStack(spacing: AppSpacing.xs) {
                        Text(stage.period)
                            .fontTag()
                            .foregroundColor(AppColor.textMuted)
                            .padding(.horizontal, AppSpacing.xs)
                            .padding(.vertical, AppSpacing.xxs)
                            .background(AppColor.fill2)
                            .clipShape(Capsule())

                        if let wage = stage.wage {
                            Text("💰 \(wage)")
                                .fontTag()
                                .foregroundColor(AppColor.accent)
                                .padding(.horizontal, AppSpacing.xs)
                                .padding(.vertical, AppSpacing.xxs)
                                .background(AppColor.accentSoft)
                                .clipShape(Capsule())
                        }
                    }

                    Text(stage.description)
                        .fontBody()
                        .foregroundColor(AppColor.textMuted)
                        .fixedSize(horizontal: false, vertical: true)

                    if !stage.documents.isEmpty {
                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            ForEach(stage.documents, id: \.self) { document in
                                HStack(alignment: .top, spacing: AppSpacing.xs) {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(AppColor.primary)
                                        .frame(width: 16, height: 18)
                                        .accessibilityHidden(true)
                                    Text(document)
                                        .fontMeta()
                                        .foregroundColor(AppColor.textMuted)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }

                    if !stage.hints.isEmpty {
                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            Text("İpuçları")
                                .fontTag()
                                .foregroundColor(AppColor.textSoft)

                            ForEach(stage.hints, id: \.self) { hint in
                                HStack(alignment: .top, spacing: AppSpacing.xs) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(AppColor.accent)
                                        .frame(width: 16, height: 18)
                                        .accessibilityHidden(true)
                                    Text(hint)
                                        .fontMeta()
                                        .foregroundColor(AppColor.textMuted)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .padding(AppSpacing.sm)
                        .background(AppColor.bg)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
                    }

                    stageLink(stage)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    @ViewBuilder
    private func stageLink(_ stage: PatikaStage) -> some View {
        if let link = stage.link {
            switch link.path {
            case "/alan-secim":
                NavigationLink {
                    FieldTestView()
                } label: {
                    stageLinkLabel(link.label)
                }
                .buttonStyle(.plain)

            case "/cv-olustur":
                NavigationLink {
                    CVView()
                } label: {
                    stageLinkLabel(link.label)
                }
                .buttonStyle(.plain)

            case "/staj-ucretleri":
                NavigationLink {
                    WageCalculatorView()
                } label: {
                    stageLinkLabel(link.label)
                }
                .buttonStyle(.plain)

            case "/ilanlar":
                NavigationLink {
                    JobSearchResultView(initialQuery: viewModel.selectedField)
                } label: {
                    stageLinkLabel(link.label)
                }
                .buttonStyle(.plain)

            default:
                if let url = URL(string: "https://www.stajyeri.net" + link.path) {
                    Link(destination: url) {
                        stageLinkLabel(link.label)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func stageLinkLabel(_ title: String) -> some View {
        HStack(spacing: 5) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppColor.primary)
            Image(systemName: "arrow.right")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(AppColor.primary)
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }

    private func wageMilestonesView(_ result: PatikaResult) -> some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "wallet.pass.fill")
                        .foregroundColor(AppColor.accent)
                    Text("Yol boyunca ücret hakların")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: AppSpacing.sm)],
                          spacing: AppSpacing.sm) {
                    ForEach(result.wageMilestones) { milestone in
                        VStack(spacing: AppSpacing.xxs) {
                            Text(milestone.label)
                                .fontMeta()
                                .foregroundColor(AppColor.textSoft)
                                .multilineTextAlignment(.center)
                            Text(milestone.badge)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(AppColor.accent)
                                .multilineTextAlignment(.center)
                        }
                        .padding(AppSpacing.sm)
                        .frame(maxWidth: .infinity)
                        .background(AppColor.bg)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private var selectedFieldView: some View {
        CardView(padding: AppSpacing.lg) {
            HStack(spacing: AppSpacing.sm) {
                Image(systemName: "compass.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                    .accessibilityHidden(true)
                Text(viewModel.selectedField)
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private var resultCTA: some View {
        VStack(spacing: AppSpacing.md) {
            Text("Patikan ilk aşamasına hazır mısın?")
                .fontCardTitle()
                .foregroundColor(.white)

            Text(viewModel.selectedField.isEmpty
                 ? "Aktif staj ve çıraklık ilanlarını incele, ilk adımı at."
                 : "\(viewModel.selectedField) alanındaki aktif staj ve çıraklık ilanlarını incele.")
                .fontMeta()
                .foregroundColor(.white.opacity(0.58))
                .multilineTextAlignment(.center)

            NavigationLink {
                JobSearchResultView(initialQuery: viewModel.selectedField)
            } label: {
                HStack(spacing: AppSpacing.xs) {
                    Text("İlanları Gör")
                        .fontAppButton()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(AppColor.onBrand)
                .padding(.horizontal, AppSpacing.xl)
                .frame(minHeight: 48)
                .background(AppColor.primary)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color(hex: 0x0A1931), Color(hex: 0x10294D)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
        .padding(.horizontal, AppSpacing.md)
    }

    private var resultActions: some View {
        VStack(spacing: AppSpacing.sm) {
            if let whatsappURL = viewModel.whatsappURL {
                Link(destination: whatsappURL) {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "message.fill")
                        Text("Patikamı Paylaş")
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColor.onBrand)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(AppColor.primary)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            Button {
                viewModel.copySummary()
            } label: {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: viewModel.copiedSummary ? "checkmark" : "square.and.arrow.up")
                    Text(viewModel.copiedSummary ? "Kopyalandı" : "Patikayı Kopyala")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(viewModel.copiedSummary ? AppColor.success : AppColor.textMuted)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .background(viewModel.copiedSummary ? AppColor.success.opacity(0.12) : AppColor.fill2)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(viewModel.copiedSummary ? "Patika kopyalandı" : "Patikayı kopyala")

            Button {
                withAnimation(.easeInOut(duration: 0.22)) {
                    viewModel.restart()
                }
            } label: {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Patikayı Yeniden Kur")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(AppColor.textMuted)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .background(AppColor.surface)
                .overlay(
                    Capsule().stroke(AppColor.border, lineWidth: 1)
                )
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, AppSpacing.md)
    }
}

// MARK: - Adım başlığı

private struct PatikaStepHeader: View {
    let current: Int
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.xs) {
                ForEach(1...3, id: \.self) { index in
                    Circle()
                        .fill(index <= current ? AppColor.primary : AppColor.fill)
                        .frame(width: 8, height: 8)
                }
            }
            .accessibilityLabel("Adım \(current) / 3")

            Text(title)
                .fontSectionTitle()
                .foregroundColor(AppColor.navy)
                .multilineTextAlignment(.center)

            Text(description)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppSpacing.md)
    }
}

struct PatikaView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            PatikaView()
        }
    }
}

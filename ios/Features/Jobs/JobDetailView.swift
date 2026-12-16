//
//  JobDetailView.swift
//  Stajyeri
//
//  İlan detayı — ortalanmış hero, KPI satırı, kısa açıklama,
//  kademeli açılım (uzun açıklama), işletme bilgileri ve
//  alt sabit eylem çubuğu: Paylaş · Kaydet · Başvur.
//
//  Yer sabitliği sözleşmesi (bkz. kariyernet-arastirma.html):
//    • Ana eylem daima ekranın altında (başparmak mesafesinde).
//    • Teal = eylem, turuncu = dikkat, gri = pasif.
//    • Uzun metin CollapsibleSection ile gizlenir (3-4 aksiyon kuralı).
//

import SwiftUI
import UIKit

struct JobDetailView: View {

    private let initialJob: JobPost
    @StateObject private var viewModel: JobDetailViewModel

    @EnvironmentObject private var session: SessionManager
    @EnvironmentObject private var router: AppRouter

    @State private var showShareSheet = false
    @State private var showLoginPrompt = false

    /// Misafir modu: hesap yok (yalnızca geziyor).
    private var isGuest: Bool {
        session.userId == nil
    }

    init(job: JobPost) {
        self.initialJob = job
        _viewModel = StateObject(wrappedValue: JobDetailViewModel(job: job))
    }

    /// Görüntülenen ilan (tam detay yüklendikçe güncellenir).
    private var job: JobPost { viewModel.detail }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                heroSection
                kpiRow
                shortDescriptionSection
                cultureSection
                companySection
                trustScoreSection
                similarSection
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.bottomBar)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                favoriteButton
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .sheet(isPresented: $viewModel.showApply) {
            ApplyView(job: job)
        }
        .sheet(isPresented: $showShareSheet) {
            ActivityView(activityItems: [shareText])
        }
        .task {
            await viewModel.load()
        }
        // Misafir modu: başvuru/favori hesap gerektirir.
        .alert("Giriş Gerekli", isPresented: $showLoginPrompt) {
            Button("Giriş Yap") {
                router.requireLogin()
            }
            Button("Vazgeç", role: .cancel) {}
        } message: {
            Text("Başvurunu iletebilmek için ücretsiz hesabınla giriş yapmalısın.")
        }
        .alert("Bilgi", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("Tamam", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Favori butonu (toolbar)

    private var favoriteButton: some View {
        Button {
            if isGuest {
                showLoginPrompt = true
            } else {
                // Dokunsal geri bildirim — favoriye eklendi/çıkarıldı (Android ile aynı)
                Haptics.light()
                Task { await viewModel.toggleFavorite() }
            }
        } label: {
            ZStack {
                if viewModel.isFavoriteLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                } else {
                    Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(viewModel.isFavorite ? AppColor.accent : AppColor.textMuted)
                }
            }
            .frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel(viewModel.isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")
    }

    // MARK: - Hero (ortalanmış)

    private var heroSection: some View {
        VStack(spacing: AppSpacing.md) {
            CompanyLogoView(logoUrl: job.companyDetails?.logoUrl,
                            name: job.companyName,
                            size: 72,
                            cornerRadius: 18)
                .accessibilityHidden(true)

            Text(job.title)
                .font(AppFont.font(size: 23, weight: .bold))
                .foregroundColor(AppColor.textStrong)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text("\(job.companyName ?? "İşletme") · \(cityText)")
                .fontBody()
                .foregroundColor(AppColor.textMuted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            if job.companyDetails?.hasMasterTrainer == true {
                TrustBadge(text: "Onaylı işletme · Usta öğretici mevcut")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppSpacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(job.title), \(job.companyName ?? "İşletme"), \(cityText)")
    }

    private var cityText: String {
        job.city ?? job.locationText
    }

    // MARK: - KPI satırı (3 değer)

    private var kpiRow: some View {
        HStack(spacing: AppSpacing.xs) {
            kpiBox(value: programTypeLabel(), label: "İşletme / Okul")
            kpiBox(value: quotaValue, label: "Kontenjan")
            kpiBox(value: wageValue, label: "Ücret hakkı")
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private func kpiBox(value: String, label: String) -> some View {
        VStack(spacing: AppSpacing.xxs) {
            Text(value)
                .font(AppFont.font(size: 17, weight: .semibold))
                .foregroundColor(AppColor.textStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColor.fill2)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    /// program_type kısaltması — örn. "4+1".
    private func programTypeLabel() -> String {
        switch job.programType {
        case "MESEM_4_1": return "4+1"
        case "MTAL_3_DAYS": return "3+2"
        case "SUMMER_INTERN": return "Yaz"
        case "UNIV_MANDATORY": return "Zorunlu"
        case "UNIV_VOLUNTARY": return "Gönüllü"
        default: return "Staj"
        }
    }

    private var quotaValue: String {
        guard let quota = job.quota else { return "—" }
        return "\(quota)"
    }

    /// Ücret hakkı — wage_info varsa o, yoksa MESEM çırak payı (%30).
    private var wageValue: String {
        if let wageInfo = job.wageInfo?.trimmingCharacters(in: .whitespacesAndNewlines),
           !wageInfo.isEmpty {
            return wageInfo
        }
        return "%30"
    }

    // MARK: - Kısa açıklama (ilk 2-3 cümle)

    private var shortDescriptionSection: some View {
        Text(shortDescription)
            .fontBody()
            .foregroundColor(AppColor.textMuted)
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, AppSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(shortDescription)
    }

    private var shortDescription: String {
        guard let text = job.description?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else {
            return "Bu ilan için açıklama girilmemiş."
        }
        return Self.firstSentences(of: text, count: 3)
    }

    private var fullDescription: String {
        let text = job.description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return text.isEmpty ? "Bu ilan için açıklama girilmemiş." : text
    }

    /// Metnin ilk `count` cümlesi (uzun açıklama kademeli açılımda gizlenir).
    private static func firstSentences(of text: String, count: Int) -> String {
        var result = ""
        var sentenceCount = 0
        for character in text {
            result.append(character)
            if character == "." || character == "!" || character == "?" {
                sentenceCount += 1
                if sentenceCount >= count { break }
            }
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Kademeli açılım (uzun açıklama)

    private var cultureSection: some View {
        CollapsibleSection(title: "İşletme kültürü, izin ve çalışma saatleri",
                           systemImage: "text.alignleft") {
            Text(fullDescription)
                .fontBody()
                .foregroundColor(AppColor.textStrong)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppSpacing.xxs)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - İşletme / Usta öğretici

    private struct CompanyInfoItem: Identifiable {
        let id = UUID()
        let icon: String
        let iconColor: Color
        let iconBackground: Color
        let title: String
        let value: String
    }

    private var companyInfoItems: [CompanyInfoItem] {
        var items: [CompanyInfoItem] = []

        if job.companyDetails?.hasMasterTrainer == true {
            items.append(CompanyInfoItem(icon: "checkmark.seal.fill",
                                         iconColor: AppColor.success,
                                         iconBackground: AppColor.success.opacity(0.14),
                                         title: "Usta öğretici",
                                         value: "Mevcut"))
        }
        if job.hasShuttle == true {
            items.append(CompanyInfoItem(icon: "bus.fill",
                                         iconColor: AppColor.primary,
                                         iconBackground: AppColor.primarySoft,
                                         title: "Servis imkânı",
                                         value: "Var"))
        }
        if job.hasLunch == true {
            items.append(CompanyInfoItem(icon: "fork.knife",
                                         iconColor: AppColor.primary,
                                         iconBackground: AppColor.primarySoft,
                                         title: "Yemek",
                                         value: "Var"))
        }
        if let responseTimeValue = responseTimeValue {
            items.append(CompanyInfoItem(icon: "clock",
                                         iconColor: AppColor.accent,
                                         iconBackground: AppColor.accentSoft,
                                         title: "Yanıt süresi",
                                         value: responseTimeValue))
        }
        return items
    }

    /// rpc/get_company_response_time → "Ortalama X saat".
    private var responseTimeValue: String? {
        guard let avgHours = viewModel.responseTime.first?.avgHours else { return nil }
        if avgHours < 24 {
            return "Ortalama \(Int(avgHours.rounded())) saat"
        }
        return "Ortalama \(Int((avgHours / 24).rounded())) gün"
    }

    private var companySection: some View {
        Group {
            if !companyInfoItems.isEmpty {
                ListGroup(header: "İşletme / Usta öğretici") {
                    ForEach(companyInfoItems) { item in
                        ListRow(icon: item.icon,
                                iconColor: item.iconColor,
                                iconBackground: item.iconBackground,
                                title: item.title,
                                value: item.value,
                                showsChevron: false)
                        if item.id != companyInfoItems.last?.id {
                            ListDivider()
                        }
                    }
                }
            }
        }
    }

    // MARK: - İşletme Güven Skoru (Staj Kalite Puanı)

    /// Öğrenci puanlarından doğan güven skoru ve rozet.
    ///
    /// RLS: `trainer_ratings` satırları anon'a kapalıdır. Misafir yalnızca
    /// RPC toplamını (skor + rozet) görür; boyut dökümü üyelere açıktır.
    private var trustScoreSection: some View {
        let score = viewModel.trustScores.first

        return VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader(title: "İşletme Güven Skoru")

            CardView(padding: AppSpacing.lg) {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    if let score {
                        TrustScoreHeader(score: score.trustScore,
                                         ratingCount: score.ratingCount ?? 0,
                                         level: score.badgeLevel)

                        if let percent = score.scorePercent, score.ratingCount ?? 0 > 0 {
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(AppColor.primarySoft)
                                        .frame(height: 8)

                                    Capsule()
                                        .fill(AppColor.primary)
                                        .frame(width: max(6, geometry.size.width * (Double(percent) / 100.0)),
                                               height: 8)
                                }
                            }
                            .frame(height: 8)
                            .padding(.top, AppSpacing.xxs)
                        }
                    } else {
                        Text("Bu işletme henüz öğrenci tarafından değerlendirilmedi. " +
                             "Stajını tamamlayan öğrenciler puanlarıyla buradaki rozeti oluşturur.")
                            .font(.system(size: 13))
                            .foregroundColor(AppColor.textSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // Boyut dökümü — yalnızca üye erişimine açık (RLS).
                    if let breakdown = viewModel.qualityBreakdown, breakdown.hasData {
                        ListDivider()

                        VStack(alignment: .leading, spacing: AppSpacing.sm) {
                            Text("Öğrencilerin puanları")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(AppColor.textStrong)

                            QualityBreakdownBlock(breakdown: breakdown)
                        }
                    } else if isGuest {
                        HStack(spacing: 6) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(AppColor.textSoft)

                            Text("Giriş yapınca dört kalite boyutunun dökümünü görürsün.")
                                .font(.system(size: 12.5))
                                .foregroundColor(AppColor.textSoft)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, AppSpacing.screen)
    }

    // MARK: - Benzer ilanlar (§4.2)

    private var similarSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader(title: "Benzer İlanlar")

            if viewModel.similarJobs.isEmpty {
                Text("Benzer ilan bulunamadı.")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.md) {
                        ForEach(viewModel.similarJobs) { similar in
                            NavigationLink(value: similar) {
                                JobCardView(job: similar)
                                    .frame(width: 300)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, AppSpacing.xs)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Alt sabit eylem çubuğu: Paylaş · Kaydet · Başvur

    private var bottomBar: some View {
        BottomActionBar {
            BarIconButton(icon: "square.and.arrow.up") {
                showShareSheet = true
            }
            .accessibilityLabel("Paylaş")

            BarIconButton(icon: viewModel.isFavorite ? "heart.fill" : "heart",
                          isActive: viewModel.isFavorite) {
                if isGuest {
                    showLoginPrompt = true
                } else {
                    // Dokunsal geri bildirim (Android ile aynı)
                    Haptics.light()
                    Task { await viewModel.toggleFavorite() }
                }
            }
            .accessibilityLabel(viewModel.isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")

            BarPrimaryButton(title: "Başvur") {
                if isGuest {
                    showLoginPrompt = true
                } else {
                    viewModel.showApply = true
                }
            }
        }
    }

    private var shareText: String {
        "\(job.title) — \(job.companyName ?? AppConstants.brandName)\n\(AppConstants.webBase)/ilan/\(job.id)"
    }
}

// MARK: - Paylaşım sheet'i

/// iOS aktivite denetleyicisi (Paylaş ikonu → paylaşım sheet'i).
private struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct JobDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            JobDetailView(job: JobPost(id: "1", title: "Örnek İlan"))
        }
        .environmentObject(SessionManager.shared)
    }
}
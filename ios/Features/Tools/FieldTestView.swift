//
//  FieldTestView.swift
//  Stajyeri
//
//  Alan Seçim Testi — 6 soruluk skorlama → meslek alanları (MESEM) ve
//  üniversite programları için öneri. Alan listeleri constants.json'daki
//  mesemFields / universityFields ile birebir uyumludur.
//
//  Tasarım sözleşmesi:
//    • Seçenekler ListGroup içinde; seçili satır teal dolgu + check.
//    • Sonuç: önerilen alanlar ListGroup satırları + teal eylem butonu.
//    • Teal = seçili/eylem, yeşil = öneri/onay, gri = pasif.
//

import SwiftUI

// MARK: - Test modeli

private struct TestQuestion: Identifiable {
    let id: Int
    let text: String
    let options: [TestOption]
}

private struct TestOption: Identifiable {
    let id: String
    let text: String
    /// Öncelikli grup indeksi (puan +2)
    let primary: Int
    /// İkincil grup indeksi (puan +1)
    let secondary: Int?
}

private struct FieldGroup {
    let name: String
    let icon: String
    let mesem: [String]
    let univ: [String]
}

// MARK: - Gruplar

private let fieldGroups: [FieldGroup] = [
    FieldGroup(name: "Bilişim ve Teknoloji",
               icon: "laptopcomputer",
               mesem: ["Bilişim Teknolojileri",
                       "Endüstriyel Otomasyon Teknolojileri",
                       "Biyomedikal Cihaz Teknolojileri",
                       "Yenilenebilir Enerji Teknolojileri",
                       "Uçak Bakım"],
               univ: ["Bilgisayar Mühendisliği",
                      "Yazılım Mühendisliği",
                      "Veri Bilimi",
                      "Elektrik-Elektronik Mühendisliği"]),
    FieldGroup(name: "Sağlık ve Hizmet",
               icon: "heart.text.square",
               mesem: ["Hasta ve Yaşlı Hizmetleri",
                       "Güzellik Hizmetleri",
                       "Çocuk Gelişimi ve Eğitimi",
                       "Konaklama ve Seyahat Hizmetleri",
                       "Yiyecek İçecek Hizmetleri"],
               univ: ["Hemşirelik",
                      "Fizyoterapi ve Rehabilitasyon",
                      "Turizm İşletmeciliği",
                      "Gastronomi ve Mutfak Sanatları",
                      "Psikoloji",
                      "Sosyal Hizmet"]),
    FieldGroup(name: "Üretim ve Teknik",
               icon: "wrench.and.screwdriver",
               mesem: ["Makine ve Tasarım Teknolojisi",
                       "Metal Teknolojisi",
                       "Elektrik-Elektronik Teknolojisi",
                       "Tesisat Teknolojisi ve İklimlendirme",
                       "Plastik Teknolojisi",
                       "Gemi Yapımı",
                       "Motorlu Araçlar Teknolojisi"],
               univ: ["Makine Mühendisliği",
                      "Endüstri Mühendisliği",
                      "İnşaat Mühendisliği"]),
    FieldGroup(name: "Tasarım ve Sanat",
               icon: "paintpalette",
               mesem: ["Grafik ve Fotoğraf",
                       "Moda Tasarım Teknolojileri",
                       "El Sanatları Teknolojisi",
                       "Mobilya ve İç Mekan Tasarımı",
                       "Seramik ve Cam Teknolojisi",
                       "Matbaa Teknolojisi",
                       "Kuyumculuk Teknolojisi",
                       "Müzik Aletleri Yapımı",
                       "Tekstil Teknolojisi",
                       "Ayakkabı ve Saraciye Teknolojisi"],
               univ: ["Grafik Tasarım",
                      "Mimarlık",
                      "İç Mimarlık"]),
    FieldGroup(name: "Ticaret ve İdari",
               icon: "briefcase",
               mesem: ["Büro Yönetimi ve Yönetici Asistanlığı",
                       "Muhasebe ve Finansman",
                       "Halkla İlişkiler",
                       "Adalet",
                       "Harita-Tapu-Kadastro",
                       "Ulaştırma Hizmetleri",
                       "Denizcilik"],
               univ: ["İşletme",
                      "İktisat",
                      "Pazarlama",
                      "İnsan Kaynakları Yönetimi",
                      "Uluslararası Ticaret ve Lojistik",
                      "Bankacılık ve Finans",
                      "İletişim ve Medya",
                      "Dijital Pazarlama"])
]

// MARK: - Sorular

private let testQuestions: [TestQuestion] = [
    TestQuestion(id: 1,
                 text: "Bir projede en çok ne yapmak seni mutlu eder?",
                 options: [
                    TestOption(id: "1a", text: "Bilgisayar başında kod veya uygulama yazmak", primary: 0, secondary: nil),
                    TestOption(id: "1b", text: "El aletleriyle bir şey onarmak, üretmek", primary: 2, secondary: 3),
                    TestOption(id: "1c", text: "İnsanlarla ilgilenmek, onlara yardım etmek", primary: 1, secondary: 4),
                    TestOption(id: "1d", text: "Bir şey tasarlamak, görsel olarak hazırlamak", primary: 3, secondary: 0)
                 ]),
    TestQuestion(id: 2,
                 text: "Okulda en çok hangi ders türünden keyif alırsın?",
                 options: [
                    TestOption(id: "2a", text: "Matematik, fizik, teknoloji", primary: 0, secondary: 2),
                    TestOption(id: "2b", text: "Atölye, el becerisi, resim", primary: 3, secondary: 2),
                    TestOption(id: "2c", text: "Biyoloji, sağlık, çocuk gelişimi", primary: 1, secondary: nil),
                    TestOption(id: "2d", text: "Ekonomi, girişimcilik, sosyal bilimler", primary: 4, secondary: 1)
                 ]),
    TestQuestion(id: 3,
                 text: "Boş bir gününde ne yapmayı tercih edersin?",
                 options: [
                    TestOption(id: "3a", text: "Yeni bir yazılım veya uygulama fikri denemek", primary: 0, secondary: 4),
                    TestOption(id: "3b", text: "Bisiklet/motosiklet tamir etmek, makine kurcalamak", primary: 2, secondary: 0),
                    TestOption(id: "3c", text: "Gönüllü çalışmak, birine ders çalıştırmak", primary: 1, secondary: 4),
                    TestOption(id: "3d", text: "Poster, video veya fotoğraf tasarlamak", primary: 3, secondary: 4)
                 ]),
    TestQuestion(id: 4,
                 text: "Bir işletmede staj yaparken hangi ortam sana daha uygun?",
                 options: [
                    TestOption(id: "4a", text: "Teknoloji ofisi, yazılım ekibi", primary: 0, secondary: nil),
                    TestOption(id: "4b", text: "Atölye, üretim hattı, saha", primary: 2, secondary: nil),
                    TestOption(id: "4c", text: "Hastane, klinik, kreş, bakım merkezi", primary: 1, secondary: nil),
                    TestOption(id: "4d", text: "Ofis, mağaza, banka, lojistik", primary: 4, secondary: nil)
                 ]),
    TestQuestion(id: 5,
                 text: "Hangi konuda daha çok övülürsün?",
                 options: [
                    TestOption(id: "5a", text: "Hızlı öğrenme, problem çözme, analitik düşünme", primary: 0, secondary: 2),
                    TestOption(id: "5b", text: "El becerisi ve detaylara dikkat", primary: 2, secondary: 3),
                    TestOption(id: "5c", text: "Empati, sabır, iletişim", primary: 1, secondary: 4),
                    TestOption(id: "5d", text: "Düzen, sorumluluk, planlama", primary: 4, secondary: 3)
                 ]),
    TestQuestion(id: 6,
                 text: "Gelecekte kendini nerede görüyorsun?",
                 options: [
                    TestOption(id: "6a", text: "Teknoloji şirketi veya kendi girişimim", primary: 0, secondary: 4),
                    TestOption(id: "6b", text: "Üretim tesisi, teknik ekip, mühendislik", primary: 2, secondary: 0),
                    TestOption(id: "6c", text: "Sağlık veya eğitim kurumu", primary: 1, secondary: nil),
                    TestOption(id: "6d", text: "Reklam, medya, ticaret, finans", primary: 4, secondary: 3)
                 ])
]

// MARK: - Ekran

struct FieldTestView: View {

    @State private var currentIndex = 0
    @State private var scores: [Int] = Array(repeating: 0, count: fieldGroups.count)
    @State private var selectedOptions: [Int: String] = [:]
    @State private var isFinished = false

    @State private var showJobResults = false
    @State private var resultsQuery = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                if isFinished {
                    resultView
                } else {
                    questionView
                }
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Alan Seçim Testi")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showJobResults) {
            JobSearchResultView(initialQuery: resultsQuery)
        }
    }

    // MARK: - Soru görünümü

    private var questionView: some View {
        let question = testQuestions[currentIndex]

        return VStack(alignment: .leading, spacing: AppSpacing.xl) {
            // İlerleme
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack {
                    Text("Soru \(currentIndex + 1) / \(testQuestions.count)")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                    Spacer()
                    Text("Alan Seçim Testi")
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                }

                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(AppColor.fill)
                            .frame(height: 8)
                        Capsule()
                            .fill(AppColor.primary)
                            .frame(width: proxy.size.width * progress, height: 8)
                            .animation(.easeInOut(duration: 0.25), value: progress)
                    }
                }
                .frame(height: 8)
                .accessibilityLabel("İlerleme: \(currentIndex + 1) / \(testQuestions.count)")
            }
            .padding(.horizontal, AppSpacing.md)

            // Soru
            Text(question.text)
                .fontScreenTitle()
                .foregroundColor(AppColor.navy)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, AppSpacing.md)

            // Seçenekler
            ListGroup(header: "Seçenekler") {
                ForEach(question.options) { option in
                    OptionRow(text: option.text,
                              isSelected: selectedOptions[question.id] == option.id) {
                        select(option, for: question.id)
                    }
                    if option.id != question.options.last?.id {
                        ListDivider()
                    }
                }
            }

            if currentIndex > 0 {
                SecondaryButton(title: "Önceki Soru") {
                    withAnimation {
                        currentIndex -= 1
                    }
                }
                .padding(.horizontal, AppSpacing.md)
            }
        }
    }

    private var progress: Double {
        Double(currentIndex) / Double(testQuestions.count)
    }

    private func select(_ option: TestOption, for questionId: Int) {
        selectedOptions[questionId] = option.id

        scores[option.primary] += 2
        if let secondary = option.secondary {
            scores[secondary] += 1
        }

        withAnimation {
            if currentIndex + 1 < testQuestions.count {
                currentIndex += 1
            } else {
                isFinished = true
            }
        }
    }

    // MARK: - Sonuç

    private var rankedGroups: [(group: FieldGroup, score: Int)] {
        fieldGroups.enumerated()
            .map { (group: $0.element, score: scores[$0.offset]) }
            .sorted { $0.score > $1.score }
    }

    private var firstGroup: FieldGroup {
        rankedGroups[0].group
    }

    private var secondGroup: FieldGroup? {
        rankedGroups.count > 1 ? rankedGroups[1].group : nil
    }

    private var recommendedMesem: [String] {
        Array(firstGroup.mesem.prefix(3))
    }

    private var recommendedUniv: [String] {
        Array(firstGroup.univ.prefix(2))
    }

    private var resultView: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxl) {
            // Hero
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(AppColor.primarySoft)
                        .frame(width: 84, height: 84)
                    Image(systemName: firstGroup.icon)
                        .font(.system(size: 32, weight: .regular))
                        .foregroundColor(AppColor.primary)
                }
                .accessibilityHidden(true)

                Text("Sana en uygun alan:")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)

                Text(firstGroup.name)
                    .fontScreenTitle()
                    .foregroundColor(AppColor.navy)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Cevaplarına göre bu alana en yakınsın. Aşağıdaki meslek alanlarına ve üniversite programlarına göz atabilirsin.")
                    .fontBody()
                    .foregroundColor(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, AppSpacing.md)

            // Önerilen MESEM alanları
            ListGroup(header: "Önerilen meslek alanları (MESEM)") {
                ForEach(recommendedMesem, id: \.self) { field in
                    ListRow(icon: "checkmark.circle.fill",
                            iconColor: AppColor.success,
                            iconBackground: AppColor.success.opacity(0.12),
                            title: field,
                            showsChevron: false)
                    if field != recommendedMesem.last {
                        ListDivider()
                    }
                }
            }

            // Önerilen üniversite programları
            if !recommendedUniv.isEmpty {
                ListGroup(header: "Önerilen üniversite programları") {
                    ForEach(recommendedUniv, id: \.self) { field in
                        ListRow(icon: "checkmark.circle.fill",
                                iconColor: AppColor.success,
                                iconBackground: AppColor.success.opacity(0.12),
                                title: field,
                                showsChevron: false)
                        if field != recommendedUniv.last {
                            ListDivider()
                        }
                    }
                }
            }

            // İkinci grup
            if let second = secondGroup {
                ListGroup(header: "Diğer alternatif") {
                    ListRow(icon: second.icon,
                            iconColor: AppColor.accent,
                            iconBackground: AppColor.accentSoft,
                            title: second.name,
                            subtitle: "Bir diğer alternatifin",
                            showsChevron: false)
                }
            }

            // Aksiyonlar
            VStack(spacing: AppSpacing.md) {
                BarPrimaryButton(title: "Bu alandaki ilanları gör") {
                    resultsQuery = recommendedMesem.first ?? ""
                    showJobResults = true
                }
                .padding(.horizontal, AppSpacing.md)
                .accessibilityLabel("Bu alandaki ilanları gör")

                SecondaryButton(title: "Testi Tekrarla") {
                    withAnimation {
                        currentIndex = 0
                        scores = Array(repeating: 0, count: fieldGroups.count)
                        selectedOptions = [:]
                        isFinished = false
                    }
                }
                .padding(.horizontal, AppSpacing.md)
            }
        }
    }
}

// MARK: - Seçenek satırı

private struct OptionRow: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(isSelected ? AppColor.primary : AppColor.textFaint)
                    .accessibilityHidden(true)

                Text(text)
                    .font(.system(size: 15.5, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? AppColor.primary : AppColor.textStrong)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: AppSpacing.xs)
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: 50)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(isSelected ? AppColor.primarySoft : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

struct FieldTestView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            FieldTestView()
        }
    }
}
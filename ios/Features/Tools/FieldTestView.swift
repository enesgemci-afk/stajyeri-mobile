//
//  FieldTestView.swift
//  Stajyeri
//
//  Alan Seçim Testi — 6 soruluk skorlama → meslek alanları (MESEM) ve
//  üniversite programları için öneri. Alan listeleri constants.json'daki
//  mesemFields / universityFields ile birebir uyumludur.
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
    @State private var isFinished = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                if isFinished {
                    resultView
                } else {
                    questionView
                }
            }
            .padding(AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Alan Seçim Testi")
        .navigationBarTitleDisplayMode(.inline)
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
                            .fill(AppColor.border)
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

            // Soru
            Text(question.text)
                .fontScreenTitle()
                .foregroundColor(AppColor.navy)
                .fixedSize(horizontal: false, vertical: true)

            // Seçenekler
            VStack(spacing: AppSpacing.md) {
                ForEach(question.options) { option in
                    Button {
                        select(option)
                    } label: {
                        HStack(spacing: AppSpacing.md) {
                            Image(systemName: "circle")
                                .font(.system(size: 18, weight: .regular))
                                .foregroundColor(AppColor.textFaint)
                            Text(option.text)
                                .fontBody()
                                .foregroundColor(AppColor.textStrong)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .padding(AppSpacing.lg)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColor.surface)
                        .cornerRadius(AppRadius.lg)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                                .stroke(AppColor.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(option.text)
                }
            }

            if currentIndex > 0 {
                SecondaryButton(title: "Önceki Soru") {
                    withAnimation {
                        currentIndex -= 1
                    }
                }
            }
        }
    }

    private var progress: Double {
        Double(currentIndex) / Double(testQuestions.count)
    }

    private func select(_ option: TestOption) {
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

    private var resultView: some View {
        let top = rankedGroups
        let first = top[0].group
        let second = top.count > 1 ? top[1].group : nil
        let recommendedMesem = Array(first.mesem.prefix(3))
        let recommendedUniv = Array(first.univ.prefix(2))

        return VStack(alignment: .leading, spacing: AppSpacing.xxl) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(AppColor.primarySoft)
                        .frame(width: 84, height: 84)
                    Image(systemName: first.icon)
                        .font(.system(size: 32, weight: .regular))
                        .foregroundColor(AppColor.primary)
                }

                Text("Sana en uygun alan:")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)

                Text(first.name)
                    .fontScreenTitle()
                    .foregroundColor(AppColor.navy)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Cevaplarına göre bu alana en yakınsın. Aşağıdaki meslek alanlarına ve üniversite programlarına göz atabilirsin.")
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Önerilen MESEM alanları
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                SectionHeader(title: "Önerilen Meslek Alanları (MESEM)")
                FlowFieldChips(fields: recommendedMesem)
            }

            // Önerilen üniversite alanları
            if !recommendedUniv.isEmpty {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    SectionHeader(title: "Önerilen Üniversite Programları")
                    FlowFieldChips(fields: recommendedUniv)
                }
            }

            // İkinci grup
            if let second {
                CardView(padding: AppSpacing.lg) {
                    HStack(spacing: AppSpacing.md) {
                        Image(systemName: second.icon)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(AppColor.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Bir diğer alternatifin:")
                                .fontMeta()
                                .foregroundColor(AppColor.textSoft)
                            Text(second.name)
                                .fontCardTitle()
                                .foregroundColor(AppColor.navy)
                        }
                        Spacer(minLength: 0)
                    }
                }
            }

            // Aksiyonlar
            VStack(spacing: AppSpacing.md) {
                NavigationLink {
                    JobSearchResultView(initialQuery: recommendedMesem.first ?? "")
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "briefcase")
                        Text("Bu Alandaki İlanları Gör")
                    }
                    .fontCardTitle()
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(AppColor.accent)
                    .foregroundColor(.white)
                    .cornerRadius(AppRadius.md)
                }
                .buttonStyle(.plain)
                .accentShadow()
                .accessibilityLabel("Bu alandaki ilanları gör")

                SecondaryButton(title: "Testi Tekrarla") {
                    withAnimation {
                        currentIndex = 0
                        scores = Array(repeating: 0, count: fieldGroups.count)
                        isFinished = false
                    }
                }
            }
        }
    }
}

// MARK: - Alan chip'leri

private struct FlowFieldChips: View {
    let fields: [String]

    private let columns = [
        GridItem(.adaptive(minimum: 140), spacing: AppSpacing.sm, alignment: .leading)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: AppSpacing.sm) {
            ForEach(fields, id: \.self) { field in
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(AppColor.primary)
                    Text(field)
                        .fontMeta()
                        .foregroundColor(AppColor.textStrong)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 12)
                .frame(minHeight: 44, alignment: .leading)
                .background(AppColor.primarySoft)
                .cornerRadius(AppRadius.md)
            }
        }
    }
}

struct FieldTestView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            FieldTestView()
        }
    }
}
//
//  FieldTestView.swift
//  Stajyeri
//
//  Alan Seçim Asistanı (6 soruluk test) — içerik web'deki `/alan-secim`
//  sayfasının motoruyla BİREBİR aynıdır.
//
//  Kaynak: web/lib/fieldQuiz.ts (FIELD_GROUPS + QUIZ_QUESTIONS)
//  Parite kuralı: soru metinleri, seçenek metinleri, grup adları, grup
//  açıklamaları (blurb), alan listeleri ve hayat cümleleri (lifeLines)
//  web'deki gibi aynen aktarılmıştır; yazım/ifade değişikliği yoktur.
//
//  Motor: 6 soru × 6 seçenek. Her seçenek birincil gruba +2, ikincil gruba
//  +1 puan verir. Cevaplardan grup puanları hesaplanır, en yüksek 3 grup
//  önerilir (web'deki `recommendFields` ile aynı).
//
//  Tasarım sözleşmesi:
//    • Seçenekler ListGroup içinde; seçili satır teal dolgu + check.
//    • Sonuç: önerilen gruplar + MESEM alanları + teal eylem butonu.
//    • Teal = seçili/eylem, turuncu = dikkat, gri = pasif.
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
    let emoji: String
    let text: String
    /// Grup id → puan (+2 birincil, +1 ikincil).
    let weights: [String: Int]
}

private struct FieldGroup: Identifiable {
    let id: String
    let name: String
    let blurb: String
    let fields: [String]
    let lifeLines: [String]
}

/// Puanlanmış grup — sonuç listesinde gösterilir.
private struct GroupScore: Identifiable {
    let group: FieldGroup
    let score: Int
    var id: String { group.id }
}

// MARK: - Gruplar

private let fieldGroups: [FieldGroup] = [
    FieldGroup(
        id: "teknik",
        name: "Teknik ve Tamir",
        blurb: "Ellerini kullanarak, makinelere yakın çalışarak öğrenmeyi seviyorsun.",
        fields: ["Elektrik-Elektronik Teknolojisi",
                 "Makine ve Tasarım Teknolojisi",
                 "Motorlu Araçlar Teknolojisi",
                 "Metal Teknolojisi",
                 "Endüstriyel Otomasyon Teknolojileri",
                 "Uçak Bakım",
                 "Tesisat Teknolojisi ve İklimlendirme",
                 "Yenilenebilir Enerji Teknolojileri"],
        lifeLines: ["Sabah işe ilk ben varım; makinelerin sesi beni uyandırıyor.",
                    "Bir arızayı el yordamıyla bulup dakikalar içinde çözerim.",
                    "Yaptığım işte \"sağlam\" kelimesinin arkasında dururum."]
    ),
    FieldGroup(
        id: "dijital",
        name: "Bilişim ve Tasarım",
        blurb: "Ekranda tasarım, kod ve görsel üretim seni heyecanlandırıyor.",
        fields: ["Bilişim Teknolojileri",
                 "Grafik ve Fotoğraf",
                 "Mobilya ve İç Mekan Tasarımı",
                 "Moda Tasarım Teknolojileri",
                 "Matbaa Teknolojisi",
                 "Kuyumculuk Teknolojisi",
                 "El Sanatları Teknolojisi"],
        lifeLines: ["Gün boyu ekranda yeni bir tasarım ya da kod üstünde çalışırım.",
                    "Yaptığım işi sosyal medyada sergilerim.",
                    "Yeni bir programı saatler içinde öğrenirim."]
    ),
    FieldGroup(
        id: "ofis",
        name: "Ofis ve İdari İşler",
        blurb: "Düzen, planlama, evrak takibi ve iletişim senin gücün.",
        fields: ["Adalet",
                 "Muhasebe ve Finansman",
                 "Büro Yönetimi ve Yönetici Asistanlığı",
                 "Halkla İlişkiler",
                 "Aile ve Tüketici Hizmetleri"],
        lifeLines: ["Günüm takvim ve dosyalarla planlı ilerler.",
                    "Kimse evrak kaybetmez, çünkü ben kontrol ederim.",
                    "Telefonu kaldırır, doğru kişiye en kısa yoldan ulaştırırım."]
    ),
    FieldGroup(
        id: "saglik",
        name: "Sağlık, Bakım ve Eğitim",
        blurb: "İnsanlara — özellikle çocuklara — yardım etmek seni mutlu ediyor.",
        fields: ["Çocuk Gelişimi ve Eğitimi",
                 "Hasta ve Yaşlı Hizmetleri",
                 "Güzellik Hizmetleri",
                 "Aile ve Tüketici Hizmetleri"],
        lifeLines: ["Günüm insanların yüzündeki tebessümle biter.",
                    "Zor bir günün ardından \"iyi ki varsın\" duyarım.",
                    "Kiminle konuşsa rahatlar; herkes bana anlatır."]
    ),
    FieldGroup(
        id: "uretim",
        name: "Üretim, Gıda ve Tarım",
        blurb: "Somut bir şeyler üretmek — yemek, ürün, deney — sana göre.",
        fields: ["Gıda Teknolojisi",
                 "Yiyecek İçecek Hizmetleri",
                 "Tarım",
                 "Hayvan Yetiştiriciliği ve Sağlığı",
                 "Kimya Teknolojisi",
                 "Laboratuvar Hizmetleri",
                 "Plastik Teknolojisi",
                 "Tekstil Teknolojisi",
                 "Seramik ve Cam Teknolojisi",
                 "Ayakkabı ve Saraciye Teknolojisi",
                 "Müzik Aletleri Yapımı"],
        lifeLines: ["Günün sonunda elimde somut bir ürün olur.",
                    "Mutfakta ya da atölyede kokular ve sesler beni çalıştırır.",
                    "Ürettiğim şeyin satıldığını görmek en büyük gururum."]
    ),
    FieldGroup(
        id: "dismekan",
        name: "Açık Alan ve Ulaştırma",
        blurb: "Ofise değil; sahaya, denize, şantiyeye ve açık alana uygunsun.",
        fields: ["Denizcilik",
                 "Gemi Yapımı",
                 "Ulaştırma Hizmetleri",
                 "Harita-Tapu-Kadastro",
                 "İnşaat Teknolojisi"],
        lifeLines: ["Ofis koltuğunda değil; sahada ve açık havada çalışırım.",
                    "Harita, rota ve mesafe benim günlük işimdir.",
                    "Hava soğuk ya da sıcak olsun, işim açık havada."]
    ),
]

// MARK: - Sorular

private let testQuestions: [TestQuestion] = [
    TestQuestion(id: 1,
                 text: "Boş bir cumartesi gününde seni en çok mutlu eden şey hangisi?",
                 options: [
                    TestOption(id: "1a", emoji: "🔧", text: "Bozuk bir şeyi söküp tamir etmek", weights: ["teknik": 2, "uretim": 1]),
                    TestOption(id: "1b", emoji: "💻", text: "Bilgisayarda bir şeyler tasarlamak ya da denemek", weights: ["dijital": 2, "teknik": 1]),
                    TestOption(id: "1c", emoji: "🍳", text: "Yemek yapmak ya da ellerimle bir şey üretmek", weights: ["uretim": 2, "dijital": 1]),
                    TestOption(id: "1d", emoji: "🧮", text: "Eşyaları düzenlemek, liste ve plan yapmak", weights: ["ofis": 2, "saglik": 1]),
                    TestOption(id: "1e", emoji: "🌳", text: "Dışarı çıkmak, sahada bir işe yardım etmek", weights: ["dismekan": 2, "teknik": 1]),
                    TestOption(id: "1f", emoji: "🤝", text: "Aileme ya da küçük kardeşime yardım etmek", weights: ["saglik": 2, "ofis": 1])
                 ]),
    TestQuestion(id: 2,
                 text: "Bir iş/proje aldığında nasıl ilerlersin?",
                 options: [
                    TestOption(id: "2a", emoji: "🛠️", text: "Hemen elle işe koyulur, deneye deneye çözerim", weights: ["teknik": 2, "uretim": 1]),
                    TestOption(id: "2b", emoji: "🔍", text: "İnternetten araştırır, ekranda örnekler bulurum", weights: ["dijital": 2, "ofis": 1]),
                    TestOption(id: "2c", emoji: "📋", text: "Önce plan yapar, adım adım not alırım", weights: ["ofis": 2, "dijital": 1]),
                    TestOption(id: "2d", emoji: "👥", text: "Kimseyi yalnız bırakmam, ekiple paylaşırım", weights: ["saglik": 2, "ofis": 1]),
                    TestOption(id: "2e", emoji: "🧪", text: "Malzemeyi hazırlar, pratik yaparak geliştiririm", weights: ["uretim": 2, "saglik": 1]),
                    TestOption(id: "2f", emoji: "🗺️", text: "Yerini görür, dışarıda yerinde incelerim", weights: ["dismekan": 2, "teknik": 1])
                 ]),
    TestQuestion(id: 3,
                 text: "Hangi çalışma ortamı sana daha çok uygun?",
                 options: [
                    TestOption(id: "3a", emoji: "🏭", text: "Atölye / servis — makine ve aletlerin olduğu yer", weights: ["teknik": 2, "dismekan": 1]),
                    TestOption(id: "3b", emoji: "🖥️", text: "Ekran başı — bilgisayar ve tasarım programları", weights: ["dijital": 2, "ofis": 1]),
                    TestOption(id: "3c", emoji: "🏢", text: "Ofis — sessiz, düzenli, evraklı bir masa", weights: ["ofis": 2, "saglik": 1]),
                    TestOption(id: "3d", emoji: "🧒", text: "İnsanların olduğu yer — çocuklar, misafirler, hastalar", weights: ["saglik": 2, "uretim": 1]),
                    TestOption(id: "3e", emoji: "👨‍🍳", text: "Mutfak / üretim hattı — gürültülü ama verimli", weights: ["uretim": 2, "teknik": 1]),
                    TestOption(id: "3f", emoji: "🏗️", text: "Açık hava — şantiye, deniz, tarla, saha", weights: ["dismekan": 2, "uretim": 1])
                 ]),
    TestQuestion(id: 4,
                 text: "Öğretmenin seni bir görevle görevlendirse hangisini seçerdin?",
                 options: [
                    TestOption(id: "4a", emoji: "⚡", text: "Okulun elektrik/teknik düzeneğini kontrol etmek", weights: ["teknik": 2, "dismekan": 1]),
                    TestOption(id: "4b", emoji: "🎨", text: "Okulun afişlerini ve sosyal medyasını tasarlamak", weights: ["dijital": 2, "uretim": 1]),
                    TestOption(id: "4c", emoji: "🗄️", text: "Kütüphaneyi kayıt ve düzenle yönetmek", weights: ["ofis": 2, "dijital": 1]),
                    TestOption(id: "4d", emoji: "❤️", text: "Yeni gelen öğrencilere eşlik edip uyum sağlamak", weights: ["saglik": 2, "ofis": 1]),
                    TestOption(id: "4e", emoji: "🥘", text: "Okul bahçesine kermes için ürün hazırlamak", weights: ["uretim": 2, "saglik": 1]),
                    TestOption(id: "4f", emoji: "🧭", text: "Gezi için rota belirleyip yer tespiti yapmak", weights: ["dismekan": 2, "teknik": 1])
                 ]),
    TestQuestion(id: 5,
                 text: "Çevrendeki insanların sana en sık söylediği cümle hangisi?",
                 options: [
                    TestOption(id: "5a", emoji: "💪", text: "\"Senin ellerin sağlam, her şeyi tamir edersin\"", weights: ["teknik": 2, "uretim": 1]),
                    TestOption(id: "5b", emoji: "🖱️", text: "\"Bilgisayarda ne ararsan sen bulursun\"", weights: ["dijital": 2, "ofis": 1]),
                    TestOption(id: "5c", emoji: "✅", text: "\"Çok düzenlisin, işini planlı yaparsın\"", weights: ["ofis": 2, "saglik": 1]),
                    TestOption(id: "5d", emoji: "😊", text: "\"Çok iyi anlaşırsın, herkes seni sever\"", weights: ["saglik": 2, "uretim": 1]),
                    TestOption(id: "5e", emoji: "🍰", text: "\"Yaptığın şeyler çok lezzetli / güzel oluyor\"", weights: ["uretim": 2, "dijital": 1]),
                    TestOption(id: "5f", emoji: "🚀", text: "\"Çok enerjiksin, hiç oturup duramazsın\"", weights: ["dismekan": 2, "teknik": 1])
                 ]),
    TestQuestion(id: 6,
                 text: "Beş yıl sonra hangi hedef seni daha çok heyecanlandırır?",
                 options: [
                    TestOption(id: "6a", emoji: "🔧", text: "Kalfalığımı alıp usta olma yolunda ilerlemek", weights: ["teknik": 2, "dismekan": 1]),
                    TestOption(id: "6b", emoji: "🖼️", text: "Kendi tasarımlarımı insanlara satmak", weights: ["dijital": 2, "uretim": 1]),
                    TestOption(id: "6c", emoji: "💼", text: "Düzenli bir ofiste uzman olarak çalışmak", weights: ["ofis": 2, "dijital": 1]),
                    TestOption(id: "6d", emoji: "🌟", text: "İnsanlara iyi gelen bir işte çalışmak", weights: ["saglik": 2, "ofis": 1]),
                    TestOption(id: "6e", emoji: "🏪", text: "Kendi ürünümü üretip satan bir işletme kurmak", weights: ["uretim": 2, "teknik": 1]),
                    TestOption(id: "6f", emoji: "⚓", text: "Denizde, şantiyede ya da yollarda büyük işlerde olmak", weights: ["dismekan": 2, "teknik": 1])
                 ])
]

// MARK: - Ekran

struct FieldTestView: View {

    @State private var currentIndex = 0
    /// Soru id → seçilen seçenek id'si.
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
                    OptionRow(emoji: option.emoji,
                              text: option.text,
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

        // Dokunsal geri bildirim — seçim değişimi hissedilir (Android ile aynı)
        Haptics.selection()

        withAnimation {
            if currentIndex + 1 < testQuestions.count {
                currentIndex += 1
            } else {
                isFinished = true
            }
        }
    }

    // MARK: - Motor (web ile aynı)

    /// Cevaplardan grup puanlarını hesaplar (web'deki `recommendFields` ile aynı).
    private var groupScores: [String: Int] {
        var scores: [String: Int] = [:]
        for question in testQuestions {
            guard let optionId = selectedOptions[question.id],
                  let option = question.options.first(where: { $0.id == optionId }) else { continue }
            for (groupId, points) in option.weights {
                scores[groupId, default: 0] += points
            }
        }
        return scores
    }

    /// En yüksek puanlı 3 grup (puana göre sıralı).
    private var rankedGroups: [GroupScore] {
        let scores = groupScores
        return fieldGroups
            .map { GroupScore(group: $0, score: scores[$0.id] ?? 0) }
            .sorted { $0.score > $1.score }
            .prefix(3)
            .map { $0 }
    }

    /// Önerilen MESEM alanları — üst grupların alanlarından ilk 3 tanesi.
    private var recommendedFields: [String] {
        Array(rankedGroups.flatMap { $0.group.fields }.prefix(3))
    }

    // MARK: - Sonuç

    private var resultView: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xl) {
            if let first = rankedGroups.first {
                // Hero
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(AppColor.primarySoft)
                            .frame(width: 84, height: 84)
                        Text("🧭")
                            .font(.system(size: 36))
                    }
                    .accessibilityHidden(true)

                    Text("Sana en uygun alan:")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)

                    Text(first.group.name)
                        .fontScreenTitle()
                        .foregroundColor(AppColor.navy)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(first.group.blurb)
                        .fontBody()
                        .foregroundColor(AppColor.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, AppSpacing.md)
            }

            // Önerilen gruplar
            ForEach(rankedGroups) { item in
                let fields = Array(item.group.fields.prefix(3))
                ListGroup(header: "\(item.group.name) · \(item.score) puan") {
                    ForEach(fields, id: \.self) { field in
                        ListRow(icon: "checkmark.circle.fill",
                                iconColor: AppColor.success,
                                iconBackground: AppColor.success.opacity(0.12),
                                title: field,
                                showsChevron: false)
                        if field != fields.last {
                            ListDivider()
                        }
                    }
                }

                if let lifeLine = item.group.lifeLines.first {
                    Text(lifeLine)
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.top, AppSpacing.xs)
                }
            }

            // Önerilen MESEM alanları
            if !recommendedFields.isEmpty {
                ListGroup(header: "Önerilen meslek alanları (MESEM)") {
                    ForEach(recommendedFields, id: \.self) { field in
                        ListRow(icon: "checkmark.circle.fill",
                                iconColor: AppColor.success,
                                iconBackground: AppColor.success.opacity(0.12),
                                title: field,
                                showsChevron: false)
                        if field != recommendedFields.last {
                            ListDivider()
                        }
                    }
                }
            }

            NoticeBanner(
                text: "Bu test web'deki Alan Seçim Asistanı ile aynı soruları ve aynı puanlama motorunu kullanır; sonuçların birebir aynıdır.",
                style: .info,
                icon: "info.circle"
            )
            .padding(.horizontal, AppSpacing.md)

            // Aksiyonlar
            VStack(spacing: AppSpacing.md) {
                BarPrimaryButton(title: "Bu alandaki ilanları gör") {
                    resultsQuery = recommendedFields.first ?? ""
                    showJobResults = true
                }
                .padding(.horizontal, AppSpacing.md)
                .accessibilityLabel("Bu alandaki ilanları gör")

                SecondaryButton(title: "Testi Tekrarla") {
                    withAnimation {
                        currentIndex = 0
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
    let emoji: String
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

                Text(emoji)
                    .font(.system(size: 17))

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

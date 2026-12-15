//
//  Patika.swift
//  Stajyeri
//
//  Staj Patikası — mevcut durum + hedef → aşamalı yol haritası.
//  Web kaynağı: lib/stajPatikasi.ts (veri ve buildPatika mantığı).
//

import Foundation

// MARK: - Kimlikler

enum PatikaStatusID: String, CaseIterable, Identifiable, Hashable {
    case grade8 = "8_sinif"
    case apprentice = "cirak"
    case journeyman12 = "kalfa_12"
    case vocational12 = "mtal_12"
    case graduate = "mezun"

    var id: String { rawValue }
}

enum PatikaGoalID: String, CaseIterable, Identifiable, Hashable {
    case master = "usta"
    case workplace = "isyeri"
    case university = "universite"
    case employment = "is"

    var id: String { rawValue }
}

enum PatikaTrack: String, Hashable {
    case mesem = "MESEM"
    case mtal = "MTAL"
}

// MARK: - Modeller

struct PatikaStatusOption: Identifiable, Hashable {
    let id: PatikaStatusID
    let emoji: String
    let label: String
    let description: String
}

struct PatikaGoalOption: Identifiable, Hashable {
    let id: PatikaGoalID
    let emoji: String
    let label: String
    let description: String
}

struct PatikaStageLink: Hashable {
    let path: String
    let label: String
}

struct PatikaStage: Identifiable, Hashable {
    let order: Int
    let emoji: String
    let title: String
    let period: String
    let description: String
    let wage: String?
    let documents: [String]
    let hints: [String]
    let link: PatikaStageLink?
    /// nil değeri web'deki 'all' karşılığıdır.
    let goals: [PatikaGoalID]?

    var id: Int { order }
}

struct PatikaWageMilestone: Identifiable, Hashable {
    let label: String
    let badge: String

    var id: String { label }
}

struct PatikaResult {
    let track: PatikaTrack
    let status: PatikaStatusOption
    let goal: PatikaGoalOption
    let stages: [PatikaStage]
    let wageMilestones: [PatikaWageMilestone]
    let supportNote: String
}

// MARK: - İçerik

enum PatikaContent {

    static let statuses: [PatikaStatusOption] = [
        PatikaStatusOption(
            id: .grade8,
            emoji: "🎒",
            label: "8. sınıfı bitirdim / 9. sınıfa hazırlanıyorum",
            description: "Alan seçimi ve MESEM kayıt süreci başlayacak."
        ),
        PatikaStatusOption(
            id: .apprentice,
            emoji: "🔧",
            label: "MESEM çırağıyım (9-11. sınıf)",
            description: "Haftada 4 gün işletmede pratik yapıyorum."
        ),
        PatikaStatusOption(
            id: .journeyman12,
            emoji: "⚙️",
            label: "MESEM kalfa eğitimindeyim (12. sınıf)",
            description: "Kalfalık sınavına hazırlanıyorum."
        ),
        PatikaStatusOption(
            id: .vocational12,
            emoji: "🏫",
            label: "Meslek lisesi 12. sınıftayım",
            description: "3 gün işletme + 2 gün okul modelindeyim."
        ),
        PatikaStatusOption(
            id: .graduate,
            emoji: "🎓",
            label: "Mezun oldum (kalfa / meslek lisesi)",
            description: "Sıradaki adımlarımı planlıyorum."
        )
    ]

    static let goals: [PatikaGoalOption] = [
        PatikaGoalOption(
            id: .master,
            emoji: "🏅",
            label: "Usta belgesi almak",
            description: "Mesleği tam yetkiyle, belgeyle yapmak."
        ),
        PatikaGoalOption(
            id: .workplace,
            emoji: "🏪",
            label: "Kendi işyerimi açmak",
            description: "Kendi işimin patronu olmak."
        ),
        PatikaGoalOption(
            id: .university,
            emoji: "🎓",
            label: "Üniversiteye geçmek",
            description: "MYO veya lisans eğitimine devam etmek."
        ),
        PatikaGoalOption(
            id: .employment,
            emoji: "💼",
            label: "Maaşlı olarak işe girmek",
            description: "Becerimi edinip düzenli işte çalışmak."
        )
    ]

    static let mesemStages: [PatikaStage] = [
        PatikaStage(
            order: 1,
            emoji: "🧭",
            title: "Alanını Seç",
            period: "8. sınıf",
            description: "İlgi ve çalışma tarzına en uygun MESEM alanını belirle; kararında rehber öğretmenin ve ailenin görüşünü de al.",
            wage: nil,
            documents: [
                "Alan tercih formu (LGS sonrası yönlendirme)",
                "Veli bilgilendirmesi"
            ],
            hints: [
                "Meslek rehberinde alanları gezip \"ne iş yapar\" sorusuna bak",
                "Alanı seçerken iş bulma potansiyelini de düşün"
            ],
            link: PatikaStageLink(path: "/alan-secim", label: "Alan Seçim Testini Çöz"),
            goals: nil
        ),
        PatikaStage(
            order: 2,
            emoji: "🔧",
            title: "Çıraklığa Başla",
            period: "9. sınıf",
            description: "Veli onayıyla MESEM kaydını yaptır; eğitim sözleşmesi imzalanır, haftada 4 gün işletmede 1 gün okulda öğrenirsin.",
            wage: "Net asgari ücretin en az %30'u",
            documents: [
                "Veli onayı",
                "Eğitim sözleşmesi",
                "İş kazası ve meslek hastalıkları sigortası (zorunlu)"
            ],
            hints: [
                "İşletme seçerken usta öğreticilik belgesi olan işletmeleri tercih et",
                "İlk yılın hedefi: iş güvenliği ve meslek kültürü"
            ],
            link: PatikaStageLink(path: "/ilanlar", label: "Çıraklık ilanlarına göz at"),
            goals: nil
        ),
        PatikaStage(
            order: 3,
            emoji: "🛠️",
            title: "Çıraklığında Derinleş",
            period: "10-11. sınıf",
            description: "4+1 modelle yılın 12 ayı işletmedesin; öğrendiğin becerileri CV’ne yaz, usta öğreticinden düzenli geri bildirim al.",
            wage: "Net asgari ücretin en az %30'u — işletmeye ayrıca İMEP desteği ödenir",
            documents: [],
            hints: [
                "CV’ni oluştur ve her yıl güncelle",
                "Sigorta primlerinin yatığını velinle birlikte kontrol et"
            ],
            link: PatikaStageLink(path: "/cv-olustur", label: "Stajyer CV’si oluştur"),
            goals: nil
        ),
        PatikaStage(
            order: 4,
            emoji: "⚙️",
            title: "Kalfa Eğitimi ve Sınavı",
            period: "12. sınıf",
            description: "12. sınıfta kalfa eğitimine geçersin; okul modülleriyle kalfalık sınavına hazırlanırsın.",
            wage: "Net asgari ücretin en az %50'si",
            documents: [
                "Kalfalık sınav başvurusu",
                "Kalfalık belgesi (sınavı geçince)"
            ],
            hints: [
                "Sınav öncesi ustandan pratiği eksiksiz tekrar et",
                "Kalfalık belgesi mesleği tek başına yapma yetkisi verir"
            ],
            link: PatikaStageLink(path: "/staj-ucretleri", label: "Ücret haklarını incele"),
            goals: nil
        ),
        PatikaStage(
            order: 5,
            emoji: "🧱",
            title: "Ustalık Yolu",
            period: "Kalfalıktan sonra 3 yıl",
            description: "Kalfalık sonrası 3 yıl mesleğinde çalışıp ustalık eğitimini tamamlayarak ustalık sınavına girersin.",
            wage: "Ücret işletmeyle serbestçe belirlenir — deneyiminle artar",
            documents: [
                "3 yıl çalışma kaydı",
                "Ustalık eğitimi tamamlama",
                "Ustalık sınavı"
            ],
            hints: [
                "Mümkünse farklı işletmelerde deneyim kazan",
                "Usta öğreticilik eğitimi alıp öğrenci eğitmeye başlayabilirsin"
            ],
            link: nil,
            goals: [.master, .workplace]
        ),
        PatikaStage(
            order: 6,
            emoji: "🏅",
            title: "Usta Belgesi",
            period: "Belge aşaması",
            description: "Ustalık belgesi seni mesleğin tam yetkili ustası yapar; bazı mesleklerde işyeri açmanın şartıdır.",
            wage: nil,
            documents: ["Ustalık belgesi (yurt genelinde geçerli)"],
            hints: [
                "Belge, maaş ve pozisyon pazarlığında en güçlü kozun",
                "Kendi atölyen için işyeri açma ruhsatına hazırlan"
            ],
            link: nil,
            goals: [.master, .workplace]
        ),
        PatikaStage(
            order: 7,
            emoji: "🏪",
            title: "Kendi İşyerini Aç",
            period: "Girişim",
            description: "Ustalık belgenle işyeri açabilirsin; vergi, ruhsat ve SGK süreçleri için esnaf odanı ve destek programlarını araştır.",
            wage: nil,
            documents: [
                "Ustalık belgesi (şart olan mesleklerde zorunlu)",
                "Vergi kaydı ve esnaf odası tescili",
                "İşyeri açma ve çalışma ruhsatı"
            ],
            hints: [
                "Halk eğitim merkezlerinin girişimcilik kurslarına bak",
                "Çırak alarak İMEP desteğinden yararlanabilirsin"
            ],
            link: PatikaStageLink(path: "/tesvik-rehberi", label: "Çırak alırsan devlet desteği"),
            goals: [.workplace]
        ),
        PatikaStage(
            order: 8,
            emoji: "🎓",
            title: "Üniversiteye Geçiş",
            period: "Mezuniyet sonrası",
            description: "Kalfalık belgenle önlisans (MYO) programlarına geçebilir, açık öğretimle lisans hedefleyebilirsin; meslek liseliere MYO’larda ayrılmış kontenjanlar vardır.",
            wage: nil,
            documents: [
                "Kalfalık / mezuniyet belgesi",
                "ÖSYM tercih başvurusu"
            ],
            hints: [
                "Alanınla uyumlu MYO bölümü avantaj sağlayabilir",
                "Açık öğretim, işiyle birlikte devam etmek için uygundur"
            ],
            link: nil,
            goals: [.university]
        ),
        PatikaStage(
            order: 9,
            emoji: "💼",
            title: "Maaşlı İşe Giriş",
            period: "İstihdam",
            description: "CV’ni güncelle, alanındaki ilanlara başvur; kalfalık belgeni ve işletme deneyimini öne çıkar.",
            wage: nil,
            documents: [
                "Güncel CV",
                "Kalfalık belgesi (varsa)",
                "Referanslar (usta öğreticin)"
            ],
            hints: [
                "İşletme sayfasından stajyer alan firmaları takip et",
                "Mülakat sorularını alanına göre çalış"
            ],
            link: PatikaStageLink(path: "/ilanlar", label: "Aktif ilanları gör"),
            goals: [.employment]
        )
    ]

    static let mtalStages: [PatikaStage] = [
        PatikaStage(
            order: 1,
            emoji: "🏫",
            title: "Beceri Eğitimine Başla",
            period: "12. sınıf",
            description: "Haftada 3 gün işletmede, 2 gün okulda eğitim görürsün; usta öğretici gözetiminde gerçek üretimde yer alırsın.",
            wage: "Net asgari ücretin en az %30'u",
            documents: [
                "Eğitim sözleşmesi",
                "SGK tescili (primi devlet karşılar)"
            ],
            hints: [
                "Becerilerini CV’ne işle",
                "Devamsızlık yapma; belge şartına takılma"
            ],
            link: PatikaStageLink(path: "/ilanlar", label: "Beceri eğitimi ilanları"),
            goals: nil
        ),
        PatikaStage(
            order: 2,
            emoji: "🎓",
            title: "Mezuniyet",
            period: "Diploma",
            description: "Okulu bitirdiğinde meslek lisesi diplomanı alırsın; ustalık yoluna veya üniversiteye yönelebilirsin.",
            wage: nil,
            documents: [
                "Meslek lisesi diploması",
                "Staj / beceri eğitimi sicili"
            ],
            hints: ["Diploma + alan deneyimi ikilisi işe alımda güçlüdür"],
            link: nil,
            goals: nil
        ),
        PatikaStage(
            order: 3,
            emoji: "🧱",
            title: "Ustalık Yolu",
            period: "Mezuniyet + 3 yıl çalışma",
            description: "Mezuniyetten sonra mesleğinde 3 yıl çalışıp ustalık eğitimini tamamlayarak ustalık sınavına girebilirsin.",
            wage: "Ücret işletmeyle serbestçe belirlenir — deneyiminle artar",
            documents: [
                "3 yıl çalışma kaydı",
                "Ustalık eğitimi tamamlama",
                "Ustalık sınavı"
            ],
            hints: [
                "Farklı işletmelerde deneyim kazanmak pazarlığında güç katar",
                "Usta öğreticilik eğitimiyle öğrenci eğitebilirsin"
            ],
            link: nil,
            goals: [.master, .workplace]
        ),
        PatikaStage(
            order: 4,
            emoji: "🏅",
            title: "Usta Belgesi",
            period: "Belge aşaması",
            description: "Ustalık belgesi seni mesleğin tam yetkili ustası yapar; bazı mesleklerde işyeri açmanın şartıdır.",
            wage: nil,
            documents: ["Ustalık belgesi (yurt genelinde geçerli)"],
            hints: [
                "Belge, maaş ve pozisyon pazarlığında en güçlü kozun",
                "Kendi atölyen için işyeri açma ruhsatına hazırlan"
            ],
            link: nil,
            goals: [.master, .workplace]
        ),
        PatikaStage(
            order: 5,
            emoji: "🏪",
            title: "Kendi İşyerini Aç",
            period: "Girişim",
            description: "Ustalık belgenle işyeri açabilirsin; vergi, ruhsat ve SGK süreçleri için esnaf odanı ve destek programlarını araştır.",
            wage: nil,
            documents: [
                "Ustalık belgesi (şart olan mesleklerde zorunlu)",
                "Vergi kaydı ve esnaf odası tescili",
                "İşyeri açma ve çalışma ruhsatı"
            ],
            hints: [
                "Halk eğitim merkezlerinin girişimcilik kurslarına bak",
                "Çırak alarak İMEP desteğinden yararlanabilirsin"
            ],
            link: PatikaStageLink(path: "/tesvik-rehberi", label: "Çırak alırsan devlet desteği"),
            goals: [.workplace]
        ),
        PatikaStage(
            order: 6,
            emoji: "🎓",
            title: "Üniversiteye Geçiş",
            period: "Mezuniyet sonrası",
            description: "Meslek lisesi diplomanla MYO’larda ayrılmış kontenjanlardan yararlanabilir, açık öğretimle lisans hedefleyebilirsin.",
            wage: nil,
            documents: [
                "Meslek lisesi diploması",
                "ÖSYM tercih başvurusu"
            ],
            hints: [
                "Alanınla uyumlu MYO bölümü avantaj sağlayabilir",
                "Açık öğretim, işiyle birlikte devam etmek için uygundur"
            ],
            link: nil,
            goals: [.university]
        ),
        PatikaStage(
            order: 7,
            emoji: "💼",
            title: "Maaşlı İşe Giriş",
            period: "İstihdam",
            description: "CV’ni güncelle, alanındaki ilanlara başvur; diploma ve beceri eğitimi sicilini öne çıkar.",
            wage: nil,
            documents: [
                "Güncel CV",
                "Meslek lisesi diploması",
                "Referanslar (usta öğreticin)"
            ],
            hints: [
                "İşletme sayfasından stajyer alan firmaları takip et",
                "Mülakat sorularını alanına göre çalış"
            ],
            link: PatikaStageLink(path: "/ilanlar", label: "Aktif ilanları gör"),
            goals: [.employment]
        )
    ]

    static func status(for id: PatikaStatusID) -> PatikaStatusOption {
        statuses.first { $0.id == id } ?? statuses[0]
    }

    static func goal(for id: PatikaGoalID) -> PatikaGoalOption {
        goals.first { $0.id == id } ?? goals[0]
    }

    fileprivate static func startOrder(for status: PatikaStatusID) -> Int {
        switch status {
        case .grade8: return 1
        case .apprentice: return 2
        case .journeyman12: return 3
        case .vocational12: return 1
        case .graduate: return 4
        }
    }
}

// MARK: - Yol haritası mantığı

func buildPatika(durum: PatikaStatusID, hedef: PatikaGoalID) -> PatikaResult {
    let status = PatikaContent.status(for: durum)
    let goal = PatikaContent.goal(for: hedef)
    let track: PatikaTrack = durum == .vocational12 ? .mtal : .mesem
    let startOrder = PatikaContent.startOrder(for: durum)
    let ladder = track == .mtal ? PatikaContent.mtalStages : PatikaContent.mesemStages

    let stages = ladder.filter { stage in
        if stage.order < startOrder { return false }
        guard let goals = stage.goals else { return true }
        return goals.contains(hedef)
    }

    let wageMilestones: [PatikaWageMilestone]
    if track == .mtal {
        wageMilestones = [
            PatikaWageMilestone(label: "Beceri eğitimi (12)", badge: "Net asgari %30+"),
            PatikaWageMilestone(label: "SGK primi", badge: "Devletçe karşılanır"),
            PatikaWageMilestone(label: "Mezun", badge: "Serbest pazarlık")
        ]
    } else {
        wageMilestones = [
            PatikaWageMilestone(label: "Çırak (9-11)", badge: "Net asgari %30+"),
            PatikaWageMilestone(label: "Kalfa (12)", badge: "Net asgari %50+"),
            PatikaWageMilestone(label: "Usta", badge: "Serbest pazarlık")
        ]
    }

    let supportNote = "İMEP kapsamında işletme, çırak öğrenci başına brüt asgari ücretin %30’u tutarında destek alır; SGK primleri Hazine tarafından karşılanır. Senin ücretin düşmez, işverenin maliyeti azalır."

    return PatikaResult(
        track: track,
        status: status,
        goal: goal,
        stages: stages,
        wageMilestones: wageMilestones,
        supportNote: supportNote
    )
}

// MARK: - Paylaşım metni

func buildPatikaSummary(durumLabel: String,
                         hedefLabel: String,
                         stageTitles: [String]) -> String {
    "Stajyeri.net Staj Patikam:\n" +
    "Şu anki durumum: \(durumLabel)\n" +
    "Hedefim: \(hedefLabel)\n" +
    "Yol haritam: \(stageTitles.joined(separator: " → "))\n" +
    "Sen de oluştur: https://www.stajyeri.net/patika"
}

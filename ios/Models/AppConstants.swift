//
//  AppConstants.swift
//  Stajyeri
//
//  mobile/shared/constants.json içeriğinin Swift karşılığı + yasal sabitler.
//  Tek doğruluk kaynağı: mobile/shared/constants.json ve API_CONTRACT.md.
//

import Foundation

enum AppConstants {

    // MARK: - Marka

    static let brandName = "Stajyeri.net"
    static let tagline = "MESEM ve Meslek Lisesi Öğrencilerine Özel"
    static let webBase = "https://stajyeri.vercel.app"

    /// Kanonik kamu sitesi (web `lib/seo.ts` → SITE_URL ile birebir).
    /// Mobildeki "web'de aç" yönlendirmeleri bu adresi kullanır.
    static let publicSite = "https://www.stajyeri.net"

    /// Kanonik sitede bir yol aç (ör. "/tesvik-simulasyon").
    static func publicURL(path: String) -> URL? {
        URL(string: publicSite + path)
    }

    static var kvkkURL: URL { URL(string: "\(webBase)/kvkk")! }

    /// 18 yaş altı veli onay bağlantısı: https://stajyeri.vercel.app/veli-onay/<token>
    static func guardianConsentURL(token: String) -> URL {
        URL(string: "\(webBase)/veli-onay/\(token)")!
    }

    // MARK: - Program Tipleri (5 değer — API_CONTRACT.md §4.1)

    static let programTypes: [ProgramType] = [
        ProgramType(value: "MESEM_4_1",
                    label: "MESEM (4 Gün İşletme + 1 Gün Okul)",
                    shortLabel: "MESEM (4 Gün İşletme)"),
        ProgramType(value: "MTAL_3_DAYS",
                    label: "MTAL 12. Sınıf (3 Gün Staj + 2 Gün Okul)",
                    shortLabel: "MTAL 12. Sınıf (3 Gün Staj)"),
        ProgramType(value: "SUMMER_INTERN",
                    label: "Yaz Stajı / Beceri Eğitimi",
                    shortLabel: "Yaz Stajı / Beceri Eğitimi"),
        ProgramType(value: "UNIV_MANDATORY",
                    label: "Üniversite Zorunlu Stajı (MYO / Lisans)",
                    shortLabel: "Üniversite Zorunlu Stajı"),
        ProgramType(value: "UNIV_VOLUNTARY",
                    label: "Üniversite Gönüllü / Yaz Stajı",
                    shortLabel: "Üniversite Gönüllü / Yaz Stajı")
    ]

    static func programType(for value: String?) -> ProgramType? {
        programTypes.first { $0.value == value }
    }

    /// Program tipi etiketi (kısa) — Android `AppConstants.programLabel` ile birebir.
    static func programTypeLabel(_ value: String?) -> String {
        guard let value, !value.isEmpty else { return "-" }
        return programType(for: value)?.shortLabel ?? value
    }

    // MARK: - Eğitim Seviyeleri

    static let educationLevels: [String] = [
        "MESEM (Çırak - 9, 10, 11. Sınıf)",
        "MESEM (Kalfa - 12. Sınıf)",
        "Meslek Lisesi (12. Sınıf Stajyeri)",
        "Üniversite / Önlisans Stajyeri"
    ]

    // MARK: - Alan Listeleri (iki grup)

    /// MESEM / meslek lisesi alanları (41)
    static let mesemFields: [String] = [
        "Adalet",
        "Aile ve Tüketici Hizmetleri",
        "Ayakkabı ve Saraciye Teknolojisi",
        "Bilişim Teknolojileri",
        "Biyomedikal Cihaz Teknolojileri",
        "Büro Yönetimi ve Yönetici Asistanlığı",
        "Çocuk Gelişimi ve Eğitimi",
        "Denizcilik",
        "El Sanatları Teknolojisi",
        "Elektrik-Elektronik Teknolojisi",
        "Endüstriyel Otomasyon Teknolojileri",
        "Gemi Yapımı",
        "Gıda Teknolojisi",
        "Grafik ve Fotoğraf",
        "Güzellik Hizmetleri",
        "Halkla İlişkiler",
        "Harita-Tapu-Kadastro",
        "Hasta ve Yaşlı Hizmetleri",
        "Hayvan Yetiştiriciliği ve Sağlığı",
        "İnşaat Teknolojisi",
        "Kimya Teknolojisi",
        "Konaklama ve Seyahat Hizmetleri",
        "Kuyumculuk Teknolojisi",
        "Laboratuvar Hizmetleri",
        "Makine ve Tasarım Teknolojisi",
        "Matbaa Teknolojisi",
        "Metal Teknolojisi",
        "Mobilya ve İç Mekan Tasarımı",
        "Moda Tasarım Teknolojileri",
        "Motorlu Araçlar Teknolojisi",
        "Muhasebe ve Finansman",
        "Müzik Aletleri Yapımı",
        "Plastik Teknolojisi",
        "Seramik ve Cam Teknolojisi",
        "Tarım",
        "Tekstil Teknolojisi",
        "Tesisat Teknolojisi ve İklimlendirme",
        "Uçak Bakım",
        "Ulaştırma Hizmetleri",
        "Yenilenebilir Enerji Teknolojileri",
        "Yiyecek İçecek Hizmetleri"
    ]

    /// Üniversite staj alanları (24)
    static let universityFields: [String] = [
        "Bilgisayar Mühendisliği", "Yazılım Mühendisliği", "Elektrik-Elektronik Mühendisliği",
        "Makine Mühendisliği", "Endüstri Mühendisliği", "İnşaat Mühendisliği",
        "Mimarlık", "İç Mimarlık", "İşletme", "İktisat", "Pazarlama",
        "İnsan Kaynakları Yönetimi", "Uluslararası Ticaret ve Lojistik",
        "Bankacılık ve Finans", "Grafik Tasarım", "İletişim ve Medya", "Dijital Pazarlama",
        "Psikoloji", "Sosyal Hizmet", "Turizm İşletmeciliği",
        "Gastronomi ve Mutfak Sanatları", "Hemşirelik", "Fizyoterapi ve Rehabilitasyon", "Veri Bilimi"
    ]

    /// Filtre sekmeleri (constants.json → fieldTabs)
    struct FieldTab: Identifiable, Hashable {
        let key: String
        let label: String
        let fields: [String]
        var id: String { key }
    }

    static let fieldTabs: [FieldTab] = [
        FieldTab(key: "mesem", label: "Meslek Alanı (MESEM)", fields: mesemFields),
        FieldTab(key: "univ", label: "Üniversite Stajı", fields: universityFields)
    ]

    /// Tüm alanlar (tek listede seçim için).
    static var allFields: [String] { mesemFields + universityFields }

    /// Alanın hangi gruba ait olduğu.
    static func fieldTabKey(for field: String) -> String {
        mesemFields.contains(field) ? "mesem" : "univ"
    }

    // MARK: - 81 İl

    static let turkeyCities: [String] = [
        "Adana", "Adıyaman", "Afyonkarahisar", "Ağrı", "Amasya", "Ankara", "Antalya", "Artvin",
        "Aydın", "Balıkesir", "Bilecik", "Bingöl", "Bitlis", "Bolu", "Burdur", "Bursa",
        "Çanakkale", "Çankırı", "Çorum", "Denizli", "Diyarbakır", "Edirne", "Elazığ", "Erzincan",
        "Erzurum", "Eskişehir", "Gaziantep", "Giresun", "Gümüşhane", "Hakkari", "Hatay", "Isparta",
        "Mersin", "İstanbul", "İzmir", "Kars", "Kastamonu", "Kayseri", "Kırklareli", "Kırşehir",
        "Kocaeli", "Konya", "Kütahya", "Malatya", "Manisa", "Kahramanmaraş", "Mardin", "Muğla",
        "Muş", "Nevşehir", "Niğde", "Ordu", "Rize", "Sakarya", "Samsun", "Siirt", "Sinop",
        "Sivas", "Tekirdağ", "Tokat", "Trabzon", "Tunceli", "Şanlıurfa", "Uşak", "Van", "Yozgat",
        "Zonguldak", "Aksaray", "Bayburt", "Karaman", "Kırıkkale", "Batman", "Şırnak", "Bartın",
        "Ardahan", "Iğdır", "Yalova", "Karabük", "Kilis", "Osmaniye", "Düzce"
    ]

    // MARK: - Durumlar (API_CONTRACT.md §2)

    /// applications.status — "fulfilled" YOKTUR.
    static let applicationStatusValues = ["pending", "approved", "rejected"]

    /// Durum etiketleri (web → lib/appStatus.ts ile birebir).
    static let applicationStatusLabels: [String: String] = [
        "pending": "İncelemede",
        "approved": "Olumlu",
        "rejected": "Olumsuz"
    ]

    static func applicationStatusLabel(for status: String?) -> String {
        guard let status else { return "İncelemede" }
        return applicationStatusLabels[status] ?? "İncelemede"
    }

    /// applications.guardian_status
    static let guardianStatusValues = ["not_required", "pending", "approved", "rejected"]

    /// guardian_consents.status — expires_at varsayılan now()+7 gün
    static let guardianConsentStatusValues = ["pending", "approved", "rejected", "expired"]

    /// guardian_consents.provider
    static let guardianProviders = ["link", "sms", "edevlet"]

    /// notifications.type
    static let notificationTypes = ["info", "success", "warning", "error"]

    /// Veli onay metni sürümü (guardian_consents.consent_text_version)
    static let consentTextVersion = "v1"

    // MARK: - Staj Ücreti Hesaplayıcı (3308 sayılı Kanun)

    /// 2026 net asgari ücret (aylık). Asgari ücret güncellendiğinde burayı güncelleyin.
    static let netMinimumWageMonthly: Double = 28075.50

    /// Çırak / aday çırak: net asgari ücretin en az %30'u.
    static let apprenticeRate: Double = 0.30
    /// Kalfalık yeterliliği kazanmış öğrenci: net asgari ücretin en az %50'si.
    static let journeymanRate: Double = 0.50

    /// Üniversite (MYO / Lisans) stajı 3308 kapsamı DIŞINDADIR — kanuni taban yok.
    static func isUniversityInternship(_ level: String) -> Bool {
        level.contains("Üniversite")
    }

    /// Eğitim seviyesine göre 3308 s. Kanun kapsamında alt sınır oranı.
    /// Üniversite stajı için 0 döner (kanuni taban yoktur).
    static func wageRate(forEducationLevel level: String) -> Double {
        if isUniversityInternship(level) { return 0 }
        if level.contains("Kalfa") {
            return journeymanRate
        }
        return apprenticeRate
    }

    // MARK: - Yaş sınırı

    /// 18 yaş altı başvurularda veli muvafakati zorunludur (3308 s. Kanun).
    static let guardianAgeLimit = 18

    /// Doğum yılından yaşı hesaplar.
    static func age(fromBirthYear birthYear: Int) -> Int {
        Calendar.current.component(.year, from: Date()) - birthYear
    }

    static func requiresGuardian(birthYear: Int?) -> Bool {
        guard let birthYear else { return false }
        return age(fromBirthYear: birthYear) < guardianAgeLimit
    }
}
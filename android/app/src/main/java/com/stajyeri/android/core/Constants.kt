package com.stajyeri.android.core

/**
 * Tek doğruluk kaynağı: mobile/shared/constants.json
 * (Marka, program tipleri, eğitim seviyeleri, MESEM + Üniversite alanları, 81 il)
 */
object Brand {
    const val NAME = "Stajyeri.net"
    const val WEB = "https://stajyeri.vercel.app"
    const val TAGLINE = "MESEM ve Meslek Lisesi Öğrencilerine Özel"
    const val KVKK_URL = "https://stajyeri.vercel.app/kvkk"
    const val GUARDIAN_APPROVAL_BASE_URL = "https://stajyeri.vercel.app/veli-onay"
}

data class ProgramType(val value: String, val label: String, val shortLabel: String)

data class FieldTab(val key: String, val label: String, val fields: List<String>)

object AppConstants {

    const val USER_TYPE_STUDENT = "student"
    const val USER_TYPE_EMPLOYER = "employer"

    // applications.status — check constraint ile birebir ("fulfilled" YOKTUR)
    const val STATUS_PENDING = "pending"
    const val STATUS_APPROVED = "approved"
    const val STATUS_REJECTED = "rejected"

    val applicationStatusValues = listOf(STATUS_PENDING, STATUS_APPROVED, STATUS_REJECTED)

    /** lib/appStatus.ts ile birebir durum etiketleri. */
    fun applicationStatusLabel(status: String?): String = when (status) {
        STATUS_PENDING -> "İncelemede"
        STATUS_APPROVED -> "Olumlu"
        STATUS_REJECTED -> "Olumsuz"
        else -> "İncelemede"
    }

    // applications.guardian_status (default: not_required)
    const val GUARDIAN_NOT_REQUIRED = "not_required"
    const val GUARDIAN_PENDING = "pending"
    const val GUARDIAN_APPROVED = "approved"
    const val GUARDIAN_REJECTED = "rejected"

    val guardianStatusValues =
        listOf(GUARDIAN_NOT_REQUIRED, GUARDIAN_PENDING, GUARDIAN_APPROVED, GUARDIAN_REJECTED)

    fun guardianStatusLabel(status: String?): String = when (status) {
        GUARDIAN_APPROVED -> "Veli onaylı"
        GUARDIAN_PENDING -> "Veli onayı bekleniyor"
        GUARDIAN_REJECTED -> "Veli onayı reddedildi"
        else -> "Veli onayı gerekmiyor"
    }

    // guardian_consents.status (default: pending, expires_at = now() + 7 gün)
    const val CONSENT_PENDING = "pending"
    const val CONSENT_APPROVED = "approved"
    const val CONSENT_REJECTED = "rejected"
    const val CONSENT_EXPIRED = "expired"

    val guardianConsentStatusValues =
        listOf(CONSENT_PENDING, CONSENT_APPROVED, CONSENT_REJECTED, CONSENT_EXPIRED)

    const val CONSENT_PROVIDER_LINK = "link"
    const val CONSENT_TEXT_VERSION = "v1"

    val guardianProviders = listOf("link", "sms", "edevlet")

    val notificationTypes = listOf("info", "success", "warning", "error")

    val programTypes: List<ProgramType> = listOf(
        ProgramType(
            value = "MESEM_4_1",
            label = "MESEM (4 Gün İşletme + 1 Gün Okul)",
            shortLabel = "MESEM (4 Gün İşletme)"
        ),
        ProgramType(
            value = "MTAL_3_DAYS",
            label = "MTAL 12. Sınıf (3 Gün Staj + 2 Gün Okul)",
            shortLabel = "MTAL 12. Sınıf (3 Gün Staj)"
        ),
        ProgramType(
            value = "SUMMER_INTERN",
            label = "Yaz Stajı / Beceri Eğitimi",
            shortLabel = "Yaz Stajı / Beceri Eğitimi"
        ),
        ProgramType(
            value = "UNIV_MANDATORY",
            label = "Üniversite Zorunlu Stajı (MYO / Lisans)",
            shortLabel = "Üniversite Zorunlu Stajı"
        ),
        ProgramType(
            value = "UNIV_VOLUNTARY",
            label = "Üniversite Gönüllü / Yaz Stajı",
            shortLabel = "Üniversite Gönüllü / Yaz Stajı"
        ),
    )

    fun programLabel(value: String?): String =
        programTypes.firstOrNull { it.value == value }?.shortLabel
            ?: value?.takeIf { it.isNotBlank() }
            ?: "-"

    val educationLevels: List<String> = listOf(
        "MESEM (Çırak - 9, 10, 11. Sınıf)",
        "MESEM (Kalfa - 12. Sınıf)",
        "Meslek Lisesi (12. Sınıf Stajyeri)",
        "Üniversite / Önlisans Stajyeri",
    )

    val mesemFields: List<String> = listOf(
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
        "Yiyecek İçecek Hizmetleri",
    )

    val universityFields: List<String> = listOf(
        "Bilgisayar Mühendisliği",
        "Yazılım Mühendisliği",
        "Elektrik-Elektronik Mühendisliği",
        "Makine Mühendisliği",
        "Endüstri Mühendisliği",
        "İnşaat Mühendisliği",
        "Mimarlık",
        "İç Mimarlık",
        "İşletme",
        "İktisat",
        "Pazarlama",
        "İnsan Kaynakları Yönetimi",
        "Uluslararası Ticaret ve Lojistik",
        "Bankacılık ve Finans",
        "Grafik Tasarım",
        "İletişim ve Medya",
        "Dijital Pazarlama",
        "Psikoloji",
        "Sosyal Hizmet",
        "Turizm İşletmeciliği",
        "Gastronomi ve Mutfak Sanatları",
        "Hemşirelik",
        "Fizyoterapi ve Rehabilitasyon",
        "Veri Bilimi",
    )

    /** constants.json → fieldTabs: alan seçimi iki sekmede gösterilir. */
    val fieldTabs: List<FieldTab> = listOf(
        FieldTab(key = "mesem", label = "Meslek Alanı (MESEM)", fields = mesemFields),
        FieldTab(key = "univ", label = "Üniversite Stajı", fields = universityFields),
    )

    val allFields: List<String> = mesemFields + universityFields

    val turkeyCities: List<String> = listOf(
        "Adana", "Adıyaman", "Afyonkarahisar", "Ağrı", "Amasya", "Ankara", "Antalya", "Artvin",
        "Aydın", "Balıkesir", "Bilecik", "Bingöl", "Bitlis", "Bolu", "Burdur", "Bursa",
        "Çanakkale", "Çankırı", "Çorum", "Denizli", "Diyarbakır", "Edirne", "Elazığ", "Erzincan",
        "Erzurum", "Eskişehir", "Gaziantep", "Giresun", "Gümüşhane", "Hakkari", "Hatay", "Isparta",
        "Mersin", "İstanbul", "İzmir", "Kars", "Kastamonu", "Kayseri", "Kırklareli", "Kırşehir",
        "Kocaeli", "Konya", "Kütahya", "Malatya", "Manisa", "Kahramanmaraş", "Mardin", "Muğla",
        "Muş", "Nevşehir", "Niğde", "Ordu", "Rize", "Sakarya", "Samsun", "Siirt", "Sinop",
        "Sivas", "Tekirdağ", "Tokat", "Trabzon", "Tunceli", "Şanlıurfa", "Uşak", "Van", "Yozgat",
        "Zonguldak", "Aksaray", "Bayburt", "Karaman", "Kırıkkale", "Batman", "Şırnak", "Bartın",
        "Ardahan", "Iğdır", "Yalova", "Karabük", "Kilis", "Osmaniye", "Düzce",
    )

    // 3308 sayılı Kanun kapsamında asgari ücret üzerinden yaklaşık hesaplama
    const val MIN_WAGE_YEAR = 2026
    const val MIN_WAGE_GROSS = 33_030.00   // Aylık brüt asgari ücret (TL)
    const val MIN_WAGE_NET = 28_075.50     // Aylık net asgari ücret (TL)

    const val APPRAISE_RATIO_CIRAK = 0.30  // Çırak: asgari ücretin %30'u
    const val APPRAISE_RATIO_KALFA = 0.50  // Kalfa: asgari ücretin %50'si

    const val ADULT_AGE = 18

    /** Veli onay bağlantısı geçerlilik süresi (gün) — DB default now()+7 gün. */
    const val CONSENT_VALIDITY_DAYS = 7
}
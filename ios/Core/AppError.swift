//
//  AppError.swift
//  Stajyeri
//
//  Hata modeli ve API_CONTRACT.md §5'teki Türkçe hata metinleri.
//

import Foundation

/// Uygulama genelinde kullanılan hata tipi.
enum AppError: LocalizedError {
    /// Secrets.xcconfig eksik/yanlış.
    case configuration
    /// Oturum yok veya süresi doldu.
    case notLoggedIn
    /// Ağ hatası / zaman aşımı.
    case network
    /// Sunucudan 4xx/5xx yanıt geldi.
    case server(status: Int, message: String, code: String?)
    /// Yanıt çözümlenemedi.
    case decoding
    /// İşlem iptal edildi.
    case cancelled
    /// Diğer.
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .configuration:
            return "Uygulama yapılandırması eksik. Lütfen Secrets.xcconfig ayarlarını kontrol edin."
        case .notLoggedIn:
            return ErrorTexts.loginRequired
        case .network:
            return "İnternet bağlantısı yok veya sunucuya ulaşılamıyor. Lütfen tekrar deneyin."
        case .server(_, let message, _):
            return message.isEmpty ? ErrorTexts.general : message
        case .decoding:
            return ErrorTexts.general
        case .cancelled:
            return "İşlem iptal edildi."
        case .unknown(let message):
            return message.isEmpty ? ErrorTexts.general : message
        }
    }

    /// Postgres/PostgREST hata kodu (ör. "23505").
    var sqlState: String? {
        if case .server(_, _, let code) = self {
            return code
        }
        return nil
    }
}

/// API_CONTRACT.md §5 — Arayüzde gösterilecek sabit hata metinleri.
enum ErrorTexts {
    static let general = "Beklenmeyen bir hata oluştu."
    static let loginRequired = "Kaydetmek için giriş yapmalısın."
    static let alreadyApplied = "Bu ilana zaten başvurdunuz. Durumunu Başvurularım sayfasından takip edebilirsiniz."
    static let guardianRequired = "18 yaş altı başvurular için veli adı-soyadı zorunludur (3308 sayılı Kanun kapsamında veli muvafakati)."
    static let guardianPhone = "Veli telefon numarası geçerli değil; onay bağlantısı bu numara iletilir."
    static let kvkk = "Devam etmek için KVKK Aydınlatma Metni'ni onaylamanız gerekiyor."
    static let emailRegistered = "Bu e-posta adresi ile zaten bir hesabınız var. Lütfen giriş yapın."

    // Staj Defteri (API_CONTRACT §4.9) — Android `Messages` ile birebir
    static let stajEntryOnlyApproved = "Staj Defteri'ni yalnızca başvurusu onaylanan (Olumlu) stajlar için kullanabilirsin."
    static let stajEntryDailyNotice = "3308 sayılı Kanun gereği staj defterini günlük olarak doldur. Her gün için yapılan işi yaz; aynı güne ikinci kayıt eklenemez."
    static let stajEntryEmptyHint = "Her staj gününde yaptığın işi kaydet; staj sonunda defterin hazır olsun."
    static let stajEntryEmptyHintBlocked = "Yalnızca onaylı (Olumlu) başvurular için defter tutulabilir."

    // İMEP / 3308 Teşvik Simülatörü
    static let imepLeadInvalid = "Lütfen ad soyad ve telefon alanlarını doldurun."
    static let imepLeadSent = "Talebiniz alındı! İMEP danışmanımız en kısa sürede sizi arayacak."
    static let imepLeadForbidden = "Talep gönderimi bu cihazdan şu anda kullanılamıyor. Web formundan danışmanlık talebi oluşturabilirsiniz."

    // İşveren Paneli
    static let employerStatusForbidden = "Başvuru durumu veritabanı yetkisi nedeniyle bu cihazdan güncellenemiyor. Web işveren panelinden güncelleyebilirsiniz."
    static let employerLoginRequired = "İşveren paneline erişmek için giriş yapmalısın."
    static let employerCompanyRequired = "Önce şirket bilgilerini kaydetmelisin."
    static let employerTitleRequired = "İlan başlığı zorunludur."
    static let employerCityRequired = "İl zorunludur."
    static let employerDistrictRequired = "İlçe zorunludur."
    static let employerCompanyNameRequired = "Şirket adı zorunludur."
    static let employerJobSaved = "İlanın kaydedildi."
    static let employerJobUpdated = "İlan güncellendi."
    static let employerJobDeleted = "İlan silindi."
    static let employerCompanySaved = "Şirket bilgileriniz kaydedildi."
}
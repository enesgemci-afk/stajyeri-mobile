package com.stajyeri.android.core

/**
 * Tek doğruluk kaynağı: mobile/shared/API_CONTRACT.md §5 (Hata / Durum Sözlüğü)
 */
object Messages {
    const val NO_SESSION = "Kaydetmek için giriş yapmalısın."
    const val ALREADY_APPLIED =
        "Bu ilana zaten başvurdunuz. Durumunu Başvurularım sayfasından takip edebilirsiniz."
    const val GUARDIAN_REQUIRED =
        "18 yaş altı başvurular için veli adı-soyadı zorunludur (3308 sayılı Kanun kapsamında veli muvafakati)."
    const val GUARDIAN_PHONE_INVALID =
        "Veli telefon numarası geçerli değil; onay bağlantısı bu numara iletilir."
    const val KVKK_REQUIRED = "Devam etmek için KVKK Aydınlatma Metni'ni onaylamanız gerekiyor."
    const val EMAIL_ALREADY_REGISTERED =
        "Bu e-posta adresi ile zaten bir hesabınız var. Lütfen giriş yapın."
    const val GENERIC = "Beklenmeyen bir hata oluştu."

    // Ek durum metinleri
    const val NETWORK = "İnternet bağlantısı yok. Lütfen bağlantınızı kontrol edip tekrar deneyin."
    const val SESSION_EXPIRED = "Oturumunuz sona erdi. Lütfen tekrar giriş yapın."
    const val INVALID_CREDENTIALS =
        "E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin."
    const val INVALID_EMAIL = "Lütfen geçerli bir e-posta adresi girin."
    const val WEAK_PASSWORD = "Şifreniz en az 6 karakter olmalıdır."
    const val EMAIL_NOT_CONFIRMED =
        "E-posta adresinizi henüz doğrulamadınız. Gelen kutunuza gönderdiğimiz bağlantıyı onaylayın."
    const val RECOVER_SENT =
        "Şifre sıfırlama bağlantısı e-posta adresinize gönderildi. Gelen kutunuzu kontrol edin."
    const val SIGNUP_SUCCESS =
        "Kaydınız oluşturuldu. E-posta adresinize gönderdiğimiz doğrulama bağlantısını onaylayarak giriş yapabilirsiniz."
    const val CONFIG_ERROR =
        "Uygulama yapılandırması eksik. local.properties dosyasında supabase.url ve supabase.anonKey değerlerini tanımlayın."
    const val SESSION_REQUIRED = "Bu işlemi yapmak için giriş yapmalısın."
    const val SELECT_AT_LEAST_ONE = "Lütfen en az bir seçenek işaretleyin."
    const val PHONE_INVALID = "Lütfen geçerli bir telefon numarası girin."
    const val NAME_REQUIRED = "Lütfen ad soyad girin."
    const val BIRTH_YEAR_INVALID = "Lütfen geçerli bir doğum yılı girin."
    const val CV_SAVED = "Özgeçmişiniz kaydedildi."
    const val ALERT_SAVED = "İş uyarınız kaydedildi. Yeni ilanlarda size haber vereceğiz."
    const val ALERT_REMOVED = "İş uyarınız kaldırıldı."
    const val LOGGED_OUT = "Çıkış yapıldı."

    // Staj Defteri
    const val STAJ_ENTRY_WORK_REQUIRED = "Yapılan iş tanımını yazmalısın."
    const val STAJ_ENTRY_DATE_REQUIRED = "Geçerli bir tarih seçmelisin."
    const val STAJ_ENTRY_DUPLICATE = "Bu tarih için zaten bir kayıt var. Başka bir gün seçin."
    const val STAJ_ENTRY_ONLY_APPROVED =
        "Staj Defteri'ni yalnızca başvurusu onaylanan (Olumlu) stajlar için kullanabilirsin."
    const val STAJ_ENTRY_DAILY_NOTICE =
        "3308 sayılı Kanun gereği staj defterini günlük olarak doldur. Her gün için yapılan işi yaz; aynı güne ikinci kayıt eklenemez."
    const val STAJ_ENTRY_EMPTY_HINT =
        "Her staj gününde yaptığın işi kaydet; staj sonunda defterin hazır olsun."
    const val STAJ_ENTRY_EMPTY_HINT_BLOCKED =
        "Yalnızca onaylı (Olumlu) başvurular için defter tutulabilir."
    const val STAJ_ENTRY_SAVED = "Staj defteri kaydı eklendi."
    const val STAJ_ENTRY_UPDATED = "Staj defteri kaydı güncellendi."
    const val STAJ_ENTRY_DELETED = "Staj defteri kaydı silindi."
    const val RESPONSE_TIME_BADGE = "Ortalama yanıt süresi"

    // Staj Kalite Puanı
    const val RATING_ONLY_APPROVED =
        "Değerlendirme yapabilmek için stajının onaylanmış (Olumlu) olması gerekir."
    const val RATING_ALREADY_EXISTS = "Bu staj için zaten bir değerlendirme yaptın."
    const val RATING_SAVED = "Değerlendirmen kaydedildi. Teşekkürler!"
    const val RATING_DIMS_REQUIRED = "Dört kalite boyutunun tamamını puanlamalısın."
    const val RATING_TRAINER_NAME_REQUIRED = "Usta öğretici adını yazmalısın."
    const val RATING_LOGIN_REQUIRED = "Değerlendirme yapmak için giriş yapmalısın."

    // İMEP / 3308 Teşvik Simülatörü
    const val IMEP_LEAD_FORM_INVALID = "Lütfen ad soyad ve telefon alanlarını doldurun."
    const val IMEP_LEAD_SENT = "Talebiniz alındı! İMEP danışmanımız en kısa sürede sizi arayacak."
    const val IMEP_LEAD_FORBIDDEN =
        "Talep gönderimi bu cihazdan şu anda kullanılamıyor. Web formundan danışmanlık talebi oluşturabilirsiniz."

    // İşveren Paneli
    const val EMPLOYER_STATUS_FORBIDDEN =
        "Başvuru durumu veritabanı yetkisi nedeniyle bu cihazdan güncellenemiyor. Web işveren panelinden güncelleyebilirsiniz."
    const val EMPLOYER_LOGIN_REQUIRED = "İşveren paneline erişmek için giriş yapmalısın."
    const val EMPLOYER_COMPANY_REQUIRED = "Önce şirket bilgilerini kaydetmelisin."
    const val EMPLOYER_TITLE_REQUIRED = "İlan başlığı zorunludur."
    const val EMPLOYER_CITY_REQUIRED = "İl zorunludur."
    const val EMPLOYER_DISTRICT_REQUIRED = "İlçe zorunludur."
    const val EMPLOYER_COMPANY_NAME_REQUIRED = "Şirket adı zorunludur."
    const val EMPLOYER_JOB_SAVED = "İlanın kaydedildi."
    const val EMPLOYER_JOB_UPDATED = "İlan güncellendi."
    const val EMPLOYER_JOB_DELETED = "İlan silindi."
    const val EMPLOYER_COMPANY_SAVED = "Şirket bilgileriniz kaydedildi."
}
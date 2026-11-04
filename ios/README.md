# Stajyeri.net — iOS Uygulaması

MESEM ve meslek lisesi öğrencilerine yönelik staj ilan platformu **Stajyeri.net**'in
iOS uygulaması. SwiftUI + async/await ile sıfırdan geliştirilmiştir; üçüncü parti ağ
kütüphanesi kullanılmaz.

- **Platform:** iOS 16+ (iPhone)
- **Dil:** Swift 5.9+, SwiftUI
- **Mimari:** MVVM (`@MainActor ObservableObject` ViewModel'ler)
- **Ağ:** `URLSession` + `async/await` + `Codable` (elle yazılmış Supabase istemcisi)
- **Token saklama:** Keychain (`access_token`, `refresh_token`, `userId`)
- **Backend:** Supabase (GoTrue + PostgREST + Storage) — bkz. `../shared/API_CONTRACT.md`

---

## 1. İçindekiler / Proje Yapısı

```
ios/
  StajyeriApp.swift            App girişi
  App/
    RootView.swift             Oturum yönlendirmesi (token varsa Ana Sayfa, yoksa Giriş)
    MainTabView.swift          Ana Sayfa / İlanlar / Favoriler / Başvurular / Profil
    Info.plist                 Yapılandırma anahtarları + izin açıklamaları
  Core/
    SupabaseClient.swift       URLSession tabanlı Supabase istemcisi
    APIEndpoint.swift          Uç tanımları (GoTrue / PostgREST / Storage)
    KeychainStore.swift        Güvenli token saklama
    SessionManager.swift       Oturum durumu, profil verisi, bildirim rozeti
    Secrets.swift              Info.plist üzerinden yapılandırma okuma
    AppError.swift             Hata modeli + API_CONTRACT.md §5 metinleri
    Loadable.swift             loading / empty / error durum yönetimi
  Models/                      Codable modeller + AppConstants (constants.json)
  Services/
    AuthService, JobService, ApplicationService, FavoriteService,
    NotificationService, CVService, StajEntryService
  Features/
    Auth/        Giriş, Kayıt, Şifremi Unuttum
    Home/        Ana Sayfa (hero, arama, öne çıkan ilanlar, araçlar)
    Jobs/        İlanlar + filtre sheet'i, ilan detayı, kart
    Apply/       Başvuru formu (KVKK + 18 yaş altı veli akışı)
    Favorites/   Favoriler + iş uyarısı + eşleşen ilanlar
    Applications/Başvurularım (durum rozetleri)
    Journal/     Staj Defteri (günlük ekle / düzenle / sil)
    Notifications/Bildirimler
    Profile/     Profil düzenleme
    CV/          CV Oluştur (+ cv-photos fotoğraf yükleme)
    Tools/       Staj Ücretleri Hesaplayıcı, Alan Seçim Testi
  DesignSystem/
    Theme.swift                Renk / tipografi / radius / gölge token'ları
    Components.swift           Buton, rozet, chip, kart, boş/yükleme/hata görünümleri
    FieldPicker.swift          Alan seçimi (MESEM / Üniversite sekmeleri)
  Secrets.xcconfig.example     Yapılandırma şablonu
  project.yml                  XcodeGen proje tanımı (isteğe bağlı)
```

---

## 2. Xcode'da Açma

### Seçenek A — XcodeGen (önerilen)

```bash
brew install xcodegen
cd mobile/ios
xcodegen generate
open Stajyeri.xcodeproj
```

### Seçenek B — Elle proje oluşturma

1. Xcode → **File ▸ New ▸ Project ▸ iOS App**
   - Product Name: `Stajyeri`
   - Interface: **SwiftUI**, Language: **Swift**
   - Minimum Deployment: **iOS 16.0**
2. Xcode'un oluşturduğu `ContentView.swift` ve `StajyeriApp.swift` dosyalarını silin.
3. Bu klasördeki `StajyeriApp.swift`, `App/`, `Core/`, `Models/`, `Services/`,
   `Features/`, `DesignSystem/` klasörlerini projeye sürükle-bırak ekleyin
   (**Copy items if needed** işaretli olsun).
4. `App/Info.plist` dosyasını projeye ekleyin ve hedef ayarlarında
   **Info.plist File** değerini `App/Info.plist` yapın
   (**Generate Info.plist File = NO**).
5. Build Settings:
   - `SWIFT_VERSION = 5.9`
   - `TARGETED_DEVICE_FAMILY = 1` (iPhone)
   - `MARKETING_VERSION = 1.0.0`, `CURRENT_PROJECT_VERSION = 1`

---

## 3. Bundle ID Önerisi

| Alan | Değer |
|---|---|
| Bundle Identifier | `net.stajyeri.mobile` |
| Display Name | `Stajyeri` |
| Version | `1.0.0` (build `1`) |
| Development Team | (kendi Apple Developer takımınız) |
| Signing | Automatic |

> Alternatif: `com.stajyeri.net.ios`. Bundle ID'yi Apple Developer portalındaki
> App ID ile birebir aynı seçin.

---

## 4. Secrets.xcconfig Ayarı

Uygulama Supabase yapılandırmasını **Info.plist** üzerinden okur; değerler
`Secrets.xcconfig` içinden gelir. Bu dosya **git'e commit edilmez**
(`.gitignore` içinde yer alır).

1. `mobile/ios/Secrets.xcconfig.example` dosyasını **`Secrets.xcconfig`** adıyla kopyalayın.
2. Değerleri doldurun:

```
SUPABASE_URL = https:/$()/eftlmmunitzrnfenqlbv.supabase.co
SUPABASE_ANON_KEY = <Supabase → Project Settings → API → anon public key>
```

> ⚠️ xcconfig dosyalarında `//` yorum başlangıcıdır. URL içindeki `//` bu yüzden
> `https:/$()/...` biçiminde kaçışlanır. Bu satırı değiştirmeyin.

3. Xcode hedef ayarlarında **Configuration** dosyasını bağlayın:
   - Project ▸ Info ▸ Configurations ▸ Debug/Release ▸
     **Based on configuration file** → `Secrets.xcconfig`
   (XcodeGen kullanıyorsanız `project.yml` bunu otomatik yapar.)

Yapılandırma eksikse uygulama açılırken uyarı gösterilir ve ağ isteği atmaz
(`Secrets.isConfigured`).

---

## 5. Çalıştırma

1. `Secrets.xcconfig` ayarını yapın (yukarıdaki bölüm).
2. Xcode'da bir simülatör seçin (ör. **iPhone 15 / iOS 17+**) veya cihaz bağlayın.
3. **⌘R** ile çalıştırın.

İlk açılışta **Splash** oturum kontrolü yapar:
token varsa **Ana Sayfa**, yoksa **Giriş** ekranı gösterilir.

Test için:
- Kayıt olun (e-posta doğrulaması açıksa doğrulama sonrası giriş yapın).
- Ana Sayfa → araçlar: **Staj Ücretleri Hesaplayıcı**, **Alan Seçim Testi**, **CV Oluştur**.
- İlanlar sekmesinden filtreleyip ilan detayına girin → **Başvur**.

---

## 6. Ekranlar (V1 — Öğrenci)

| Ekran | Notlar |
|---|---|
| Splash / Oturum | Keychain'de token varsa doğrulama yapar (`GET /auth/v1/user`) |
| Giriş | `POST /auth/v1/token?grant_type=password` + Şifremi unuttum (`/auth/v1/recover`) |
| Kayıt | `/auth/v1/signup` → `profiles` upsert (`user_type: "student"`) + isteğe bağlı okul adı → `student_profiles` |
| Ana Sayfa | Hero başlık, arama, öne çıkan ilanlar (son 6), araç kartları, bildirim zili |
| İlanlar | Liste + filtre sheet'i (serbest metin, alan — MESEM/Üniversite sekmeleri, staj modeli, şehir, ilçe, yayın tarihi, sıralama). Filtreleme **istemcide** yapılır |
| İlan Detayı | İşletme, `has_master_trainer` rozeti, alan/şehir/program/kota/ücret, servis+yemek, **güven skoru** (`get_company_trust_scores`), **yanıt süresi rozeti** (`get_company_response_time`), benzer ilanlar, favori, "Başvur" |
| Başvuru | Ad soyad, telefon, doğum yılı, mesaj; 18 yaş altıysa veli adı+telefonu; **KVKK onayı zorunlu**. Sıra: `student_profiles` → `applications` (`kvkk_consented_at`) → `notify_employer_new_application` → `guardian_consents` + paylaşılabilir veli onay linki (ShareLink) |
| Favorilerim | Favori ilanlar, iş uyarısı (alan/şehir), son 30 günün eşleşen ilanları |
| Başvurularım | Durum rozetleri + işveren yanıtı + **Staj Defteri** erişimi |
| Staj Defteri | Günlük listesi; yeni gün ekle / düzenle / sil. `staj_entries`, `UNIQUE(application_id, entry_date)`. Yalnızca **onaylı (Olumlu)** başvurularda kayıt açılabilir |
| Bildirimler | Okunmamış sayısı rozette, liste, okundu işaretleme |
| Profil | Bilgi düzenleme (ad, telefon, meslek alanı, eğitim seviyesi, okul), CV, araçlar, KVKK, çıkış |
| CV Oluştur | `student_cvs` (skills/experiences **jsonb**), `cv-photos` bucket'ına fotoğraf yükleme |
| Staj Ücretleri | 3308 s. Kanun — çırak %30, kalfa %50 (net asgari ücret üzerinden yaklaşık aylık) |
| Alan Seçim Testi | 6 soruluk skorlama → MESEM alanları + üniversite programları önerisi |

### Durum etiketleri (web ile birebir — `lib/appStatus.ts`)

| `applications.status` | Etiket | Rozet rengi |
|---|---|---|
| `pending` | **İncelemede** | amber |
| `approved` | **Olumlu** | emerald (yeşil) |
| `rejected` | **Olumsuz** | kırmızı |

> ⚠️ `fulfilled` diye bir durum **YOKTUR**.
> `guardian_status`: `not_required` / `pending` / `approved` / `rejected`
> (`pending` = 18 yaş altı başvuruda yasal kilit).

---

## 7. Uygulanan Kritik Kurallar (API_CONTRACT.md)

- **Başvuru sırası (§4.4)** birebir uygulanır; `23505` →
  "Bu ilana zaten başvurdunuz. Durumunu Başvurularım sayfasından takip edebilirsiniz."
- **KVKK kapalıysa gönderim engellenir:**
  "Devam etmek için KVKK Aydınlatma Metni'ni onaylamanız gerekiyor."
  (`kvkk_consented_at` kaydı tutulur.)
- **18 yaş altı** başvurularda veli adı zorunlu, veli telefonu ≥ 10 rakam;
  `guardian_consents` kaydı (`consent_text_version: "v1"`, `provider: "link"`)
  oluşturulur ve `https://stajyeri.vercel.app/veli-onay/<token>` bağlantısı
  **ShareLink** ile paylaşılır. Veli onay sayfası girişsizdir (RPC'ler web tarafında).
- **`applications.student_id` → `student_profiles.id`** (profiles.id DEĞİL).
- **`job_alerts` PK = `student_id`** → insert `23505` verirse `PATCH` ile güncellenir.
- **`student_cvs.profile_id` UNIQUE** → insert `23505` verirse `PATCH` ile güncellenir;
  `skills` / `experiences` jsonb dizileri olarak gönderilir.
- **Bildirimler istemciden yazılamaz** — yalnızca `SELECT` ve `UPDATE is_read`.
- **RLS gerçeği (§8):** `applications`, `favorites`, `job_alerts` tablolarında
  `select using (true)` politikaları olabilir. Uygulama **her sorguda kendi
  filtresini** kullanır (`student_id=eq.<kendi id>`, `profile_id=eq.<uid>`) ve
  başka kullanıcıların verisini asla çekmez/süzmez.
- **4904 sayılı Kanun:** öğrencilerden ücret alınmaz → uygulama içi satın alma yoktur.

---

## 8. App Store'a Çıkış Notları

### 8.1 Gizlilik Etiketleri (App Privacy)

App Store Connect'te aşağıdaki veri türlerini **"Toplanıyor"** olarak işaretleyin
(hepsi kullanıcı hesabıyla ilişkilidir, takip amaçlı DEĞİLDİR):

| Veri | Kullanım | Amaç |
|---|---|---|
| Ad Soyad | Kullanıcı İçeriği | Hesap ve başvuru oluşturma |
| E-posta adresi | Kullanıcı İçeriği | Kimlik doğrulama, bildirim |
| Telefon numarası | Kullanıcı İçeriği | Başvuru iletişimi, veli onayı |
| Fotoğraflar (CV profil fotoğrafı) | Kullanıcı İçeriği | CV oluşturma (opsiyonel) |
| Eğitim bilgileri (okul, alan, seviye) | Kullanıcı İçeriği | Staj eşleştirme |
| Kullanıcı etkinliği (başvurular, favoriler) | Kullanıcı İçeriği | Hizmetin sunumu |

- **Çocuklar:** 18 yaş altı başvurularda veli muvafakati (`guardian_consents`)
  zorunludur; veriler yalnızca staj başvurusu amacıyla işlenir.
- **Konum verisi toplanmaz** (yalnızca kullanıcının seçtiği il/ilçe metni).
- **Takip (ATT) yoktur**, üçüncü parti reklam/analiz SDK'sı yoktur.
- **Satın alma yoktur** (4904 s. Kanun).

### 8.2 İzin Açıklamaları (Info.plist)

| İzin | Açıklama |
|---|---|
| `NSPhotoLibraryUsageDescription` | CV'nize profil fotoğrafı ekleyebilmeniz için fotoğraf seçmenize izin verilir. |
| `NSCameraUsageDescription` | CV'nize profil fotoğrafı çekerek ekleyebilmeniz için kamera izni istenir. |
| `NSPhotoLibraryAddUsageDescription` | Belge/fotoğraflarınızı cihazınıza kaydedebilmeniz için izin istenir. |

> Not: Fotoğraf seçimi `PhotosPicker` ile yapıldığından tam kütüphane erişimi
> gerekmez; izin metinleri yalnızca kullanıcı deneyimi ve App Store incelemesi
> için eklenmiştir.

### 8.3 Yasal Ekranlar

- **KVKK Aydınlatma Metni:** `https://stajyeri.vercel.app/kvkk`
  (Giriş, Kayıt ve Başvuru ekranlarından bağlantı verilir; başvuru onayı
  `kvkk_consented_at` ile kayıt altına alınır.)
- **Veli Onay Sayfası:** `https://stajyeri.vercel.app/veli-onay/<token>`
  (girişsiz, 7 gün geçerli — `expires_at`)
- Uygulama içi satın alma **yoktur**; öğrencilerden ücret talep edilmez.

### 8.4 Derleme Öncesi Kontrol Listesi

- [ ] `Secrets.xcconfig` doğru (ve git'te değil!)
- [ ] Bundle ID / takım / imza ayarları
- [ ] Versiyon: `MARKETING_VERSION` + `CURRENT_PROJECT_VERSION`
- [ ] Gizlilik etiketleri ve izin açıklamaları Türkçe olarak girildi
- [ ] App Store screenshots (6.7" / 6.5" / 5.5") ve tanıtım metni
- [ ] `ITSAppUsesNonExemptEncryption = false` (ihracat uygunluğu)

---

## 9. Tipografi Notu

Tasarım dili **Plus Jakarta Sans** kullanır (web ile aynı). Yazı tipi uygulamaya
eklenirse `AppFont` otomatik bulur; **eklenmezse SF Pro'ya düşer** (bozulma olmaz).
Tüm metinler Dynamic Type ile ölçeklenir (`@ScaledMetric`).

UTF-8 Türkçe karakter desteği (ç, ğ, ı, İ, ö, ş, ü) tüm kaynak dosyalarda ve ağ
isteklerinde korunur; arama `tr_TR` locale ile büyük/küçük harf duyarsız yapılır.

---

## 10. Sorun Giderme

| Belirti | Çözüm |
|---|---|
| "Uygulama yapılandırması eksik" | `Secrets.xcconfig` oluşturuldu mu? Configuration'a bağlandı mı? |
| 401 / oturum düşüyor | Token süresi dolmuştur; uygulama otomatik yeniler, yenilenemezse Giriş'e yönlendirir |
| "Bu ilana zaten başvurdunuz" | `UNIQUE(job_id, student_id)` — normal davranış |
| Veli onayı e-postası bekleniyor | 18 yaş altı başvurularda link öğrenci tarafından paylaşılır (ShareLink) |
| Staj defterine kayıt eklenemiyor | Yalnızca `status = "approved"` (Olumlu) başvurularda `staj_entries` insert'i çalışır |
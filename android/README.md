# Stajyeri.net — Android Uygulaması (V1 · Öğrenci)

MESEM ve Meslek Lisesi öğrencileri için staj ilan platformu **Stajyeri.net**'in Android uygulaması.
Uygulama, web uygulamasıyla **aynı Supabase projesine** doğrudan bağlanır (aracı sunucu yoktur).

- **Dil:** Kotlin
- **UI:** Jetpack Compose (Material 3) — Türkçe, UTF-8
- **Mimari:** MVVM (ViewModel + StateFlow), tek module `app`
- **Ağ:** Retrofit 2.11 + kotlinx.serialization + OkHttp 4.12
- **minSdk 26 / targetSdk 35 / compileSdk 35**

---

## 1. Kurulum

### 1.1 Gereksinimler

- Android Studio (Ladybug veya üzeri önerilir)
- JDK 17 (Android Studio ile gelir)
- Android SDK 35

### 1.2 Yapılandırma — `local.properties`

Uygulama Supabase bağlantı bilgilerini **build zamanında** `local.properties` dosyasından okur
ve `BuildConfig` içine yazar. Bu dosya depoya **commit edilmez** (bkz. `.gitignore`).

```bash
# Proje kökünde (mobile/android):
cp local.properties.example local.properties
```

`local.properties` içeriği:

```properties
supabase.url=https://<proje-ref>.supabase.co
supabase.anonKey=<SUPABASE_ANON_KEY>
```

> `supabase.anonKey` Supabase projesinde **Project Settings → API** altındaki
> `anon` / `public` anahtarıdır. Bu anahtar herkese açıktır (public by design);
> yetkilendirme RLS kurallarıyla sağlanır. Uygulama bu anahtarı log'lamaz.

### 1.3 Açma ve çalıştırma

1. Android Studio → **Open** → `mobile/android` klasörünü seçin.
2. Gradle senkronizasyonunu bekleyin (ilk açılışta bağımlılıklar indirilir).
3. Bir cihaz/emülatör seçin (API 26+).
4. **Run ▶** (veya `./gradlew :app:installDebug`).

Gradle wrapper jar'ı depoda yoksa bir kez `gradle wrapper --gradle-version 8.9`
veya Android Studio'nun "Sync" adımı oluşturur.

---

## 2. Ekranlar (V1 — Öğrenci)

| # | Ekran | Açıklama |
|---|---|---|
| 1 | **Splash / Oturum kontrolü** | Token varsa Anasayfa'ya, yoksa Giriş'e yönlendirir. Yapılandırma eksikse hata + tekrar dene. |
| 2 | **Giriş** | GoTrue `password` grant. "Şifremi unuttum" → `/auth/v1/recover`. Hata metinleri API_CONTRACT §5 ile birebir. |
| 3 | **Kayıt** | `/auth/v1/signup` → `profiles` upsert (`user_type: "student"`) → `student_profiles.school_name` kaydı (okul adı alanı). |
| 4 | **Anasayfa** | Hero başlık + arama, öne çıkan ilanlar (son 6), araç kartları (Staj Ücretleri, Alan Seçim Testi), bildirim rozeti, alt sekme çubuğu. |
| 5 | **İlanlar (Keşfet)** | İstemci tarafı filtreleme (§4.1): serbest metin (tr-TR), **Meslek alanı (MESEM / Üniversite sekmeli, çoklu seçim)**, staj modeli (5 program tipi), şehir + ilçe (dinamik), yayın tarihi (Tümü/Bugün/Son 7/Son 30 gün), sıralama (En Yeni/En Eski). Boş/yükleniyor/hata durumları. |
| 6 | **İlan Detayı** | İşletme logosu/renkli avatar, `has_master_trainer` rozeti, alan/şehir/program/kota/ücret, servis+yemek ikonları, **güven skoru** (`rpc/get_company_trust_scores`), **yanıt hızı rozeti** (`rpc/get_company_response_time`), benzer ilanlar, favori butonu, "Başvur". |
| 7 | **Başvuru** | Ad soyad, telefon, doğum yılı, mesaj; **18 yaş altıysa veli adı + veli telefonu**; **KVKK onayı zorunlu**. Ayrıntılar aşağıda. |
| 8 | **Favorilerim** | Favori ilanlar + iş uyarısı (alan/şehir — `job_alerts`) + son 30 günün eşleşen ilanları. |
| 9 | **Başvurularım** | Durum rozetleri (İncelemede / Olumlu / Olumsuz), veli onayı bekleniyor rozeti, "İşveren yanıt verdi" bilgisi, ilanı gör + **"Defteri Aç"**. |
| 10 | **Staj Defteri** | `staj_entries` günlükleri: liste + yeni gün ekle / düzenle / sil. Yalnızca başvurusu **Olumlu** olan stajlarda çalışır; aynı güne tek kayıt (`23505` → uyarı). |
| 11 | **Bildirimler** | Okunmamış sayısı rozette, liste, tek tek okundu işaretleme, "Tümünü oku". |
| 12 | **Profil** | Ad, telefon, okul, meslek alanı, eğitim seviyesi düzenleme; CV Oluştur; araçlara kısayollar; çıkış. |
| 13 | **CV Oluştur** | `student_cvs`: ad, telefon, e-posta, şehir, eğitim seviyesi, alan, okul, hakkında, beceriler[], deneyimler[]. Kaydet (varsa PATCH, yoksa POST; `profile_id` UNIQUE → `23505`'te PATCH). |
| 14 | **Staj Ücretleri** | 3308 sayılı Kanun: çırak %30, kalfa %50 (2026 asgari ücreti: brüt 33.030,00 ₺ / net 28.075,50 ₺). Eğitim seviyesi + il girişi → aylık tahmini net/brüt. |
| 15 | **Alan Seçim Testi** | 6 soruluk skorlama; sonucu MESEM + üniversite alanları içinden (sekme etiketiyle) önerir. |

### Başvuru akışı (§4.4 — sıra birebir)

1. `student_profiles` yoksa oluşturulur (alan + eğitim seviyesi ile).
2. Yaş kontrolü: `birth_year` → 18 altıysa veli adı zorunlu, veli telefonu ≥ 10 rakam.
3. `applications` insert: `{job_id, student_id, status:"pending", phone, message, birth_year, guardian_status, kvkk_consented_at}`
   - `23505` → "Bu ilana zaten başvurdunuz. Durumunu Başvurularım sayfasından takip edebilirsiniz."
   - Kolon yoksa (eski DB) yeni alanlar olmadan yeniden denenir (geriye uyum).
4. `rpc/notify_employer_new_application {p_job_id}` — **hata yutulur**.
5. 18 yaş altıysa `guardian_consents` insert (`consent_token` = UUID) ve
   `https://stajyeri.vercel.app/veli-onay/<token>` bağlantısı **kopyala + WhatsApp paylaş**
   butonlarıyla gösterilir (bağlantı 7 gün geçerli).

KVKK onay kutusu işaretlenmeden gönderim engellenir:
*"Devam etmek için KVKK Aydınlatma Metni'ni onaylamanız gerekiyor."*

### Başvuru durum etiketleri (`lib/appStatus.ts` ile birebir)

| `status` | Etiket | Rozet rengi |
|---|---|---|
| `pending` | **İncelemede** | amber |
| `approved` | **Olumlu** | emerald |
| `rejected` | **Olumsuz** | kırmızı |

> `fulfilled` değeri **yoktur** — şema `pending \| approved \| rejected` check constraint'ine bağlıdır.

---

## 3. Supabase kurulum notları

Uygulama şu uçları kullanır (ayrıntılar `mobile/shared/API_CONTRACT.md`):

| Alan | Değer |
|---|---|
| Base URL | `https://<proje-ref>.supabase.co` |
| Auth | `/auth/v1/...` (signup, token, recover, logout, user) |
| Data | `/rest/v1/...` (PostgREST, `Accept-Profile: public`) |
| RPC | `/rest/v1/rpc/get_company_trust_scores`, `get_company_response_time`, `notify_employer_new_application` |

Kullanılan tablolar: `profiles`, `student_profiles`, `company_details`, `job_posts`,
`applications`, `favorites`, `job_alerts`, `student_cvs`, `notifications`, `guardian_consents`, `staj_entries`.

Önemli davranışlar:

- **Bildirimler istemciden yazılamaz** (insert yalnızca `create_notification` RPC'siyle).
  Uygulama sadece `SELECT` ve `UPDATE is_read` yapar.
- **`job_alerts` PK = `student_id`** → insert `23505` verirse `PATCH` ile güncellenir (upsert mantığı).
- **`student_cvs.profile_id` UNIQUE** → insert `23505` verirse `PATCH` ile güncellenir.
- **`staj_entries`** insert'i yalnızca başvuru `status = 'approved'` iken çalışır (RLS).
  `UNIQUE(application_id, entry_date)` → aynı güne ikinci kayıt `23505` → kullanıcıya uyarı gösterilir.
- **Veli onay sayfası girişsizdir**; mobil yalnızca `guardian_consents` kaydı oluşturur ve
  paylaşılabilir bağlantıyı üretir. Onaylama işlemi web tarafındaki
  `rpc/get_guardian_consent` / `rpc/approve_guardian_consent` uçlarıyla yapılır.

### RLS / gizlilik notu

`applications`, `favorites`, `job_alerts` tablolarında select politikaları `using (true)` olabilir.
Uygulama bu durumu kötüye **kullanmaz**: her sorguda kendi filtresini ekler
(`student_id=eq.<kendi id>`, `profile_id=eq.<uid>`) ve listeleri kendi verisiyle sınırlar.

### Yasal

- Başvuruda `kvkk_consented_at` zorunludur (açık rıza kayıt altına alınır).
- 18 yaş altı başvurularda veli muvafakati (`guardian_consents`) zorunludur (3308 s. Kanun).
- 4904 s. Kanun gereği öğrencilerden ücret alınmaz; uygulama içi satın alma yoktur.
- KVKK metni: <https://stajyeri.vercel.app/kvkk>

---

## 4. Proje yapısı

```
mobile/android/
├── app/src/main/java/com/stajyeri/android/
│   ├── MainActivity.kt              # Tek Activity (Compose)
│   ├── StajyeriApp.kt               # Navigation graph + alt sekme çubuğu
│   ├── StajyeriApplication.kt       # AppContainer (manuel DI)
│   ├── core/                        # Sabitler, Türkçe metinler, hata eşleme
│   ├── di/AppContainer.kt           # Repository bağımlılıkları (lazy)
│   ├── data/
│   │   ├── SessionManager.kt        # EncryptedSharedPreferences (token/uid)
│   │   ├── remote/                  # SupabaseClient + Retrofit arayüzleri + DTO'lar
│   │   └── repository/              # Auth, Job, Application, Favorites, CV, Notification, StajEntry
│   └── ui/
│       ├── theme/                   # Color.kt, Type.kt, Theme.kt (DESIGN_TOKENS.md)
│       ├── components/              # Kart, buton, rozet, chip, boş/yükleniyor/hata durumları
│       ├── navigation/Routes.kt
│       ├── splash/ auth/ home/ jobs/ apply/ favorites/ applications/
│       ├── staj/ (Staj Defteri) notifications/ profile/ tools/
├── app/build.gradle.kts             # BuildConfig: SUPABASE_URL / SUPABASE_ANON_KEY
├── gradle/libs.versions.toml        # Versiyon kataloğu
├── local.properties.example
└── README.md
```

### Tasarım

Tüm renk, tipografi ve radius değerleri `mobile/shared/DESIGN_TOKENS.md` dosyasından
`ui/theme/` altına birebir taşınmıştır. Marka rengi `#00A8B5` (teal), vurgu `#FF6B00`.

### Güvenlik

- Token'lar `EncryptedSharedPreferences` içinde saklanır.
- Şifre/token **asla log'lanmaz** (OkHttp logging interceptor bilinçli olarak yoktur).
- `local.properties` ve içindeki anahtarlar git'e dahil edilmez.

---

## 5. Derleme komutları

```bash
./gradlew assembleDebug      # APK (debug)
./gradlew assembleRelease    # APK (release — imzalama yapılandırması sizde)
./gradlew test               # Birim testleri
```

## 6. Bilinen sınırlar (V1)

- Öğrenci girişi dışındaki roller (işveren/usta öğretici) kapsam dışıdır.
- CV fotoğrafı yükleme (bucket `cv-photos`) V1'de arayüze alınmadı; alan `photo_url` olarak hazırdır.
- Bildirimler uygulama içi listelenir; push bildirimi yoktur.
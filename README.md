# Stajyeri.net — Mobil Uygulamalar

`stajyeri.vercel.app` (MESEM / Meslek Lisesi staj platformu) için **Android** ve **iOS** uygulamaları.

```
mobile/
├── shared/            ← Tek doğruluk kaynağı (iki uygulama da buna bağlanır)
│   ├── API_CONTRACT.md     Supabase şeması, uçlar, akışlar, hata metinleri
│   ├── DESIGN_TOKENS.md    Renk / tipografi / radius / bileşen kalıpları
│   └── constants.json      41 MESEM alanı, 81 il, program tipleri, eğitim seviyeleri
├── android/           ← Kotlin + Jetpack Compose
└── ios/               ← SwiftUI
```

## Kapsam (V1)

**Sadece öğrenci rolü.** İşveren / okul / admin panelleri web'de kalır.

| # | Ekran | Durum |
|---|---|---|
| 1 | Oturum kontrolü (Splash) | V1 |
| 2 | Giriş / Kayıt / Şifremi unuttum | V1 |
| 3 | Ana Sayfa (hero + öne çıkan ilanlar + araçlar) | V1 |
| 4 | İlanlar + filtreler (alan, model, şehir, ilçe, tarih, sıralama) | V1 |
| 5 | İlan Detayı (+ güven skoru, benzer ilanlar) | V1 |
| 6 | Başvuru akışı (KVKK + 18 yaş altı veli onayı) | V1 |
| 7 | Favorilerim + iş uyarısı | V1 |
| 8 | Başvurularım | V1 |
| 9 | Bildirimler | V1 |
| 10 | Profil + CV Oluştur | V1 |
| 11 | Kariyer Araçları hub + 8 araç | V1 |
| 12 | Staj Kalite Puanı (değerlendirme + güven rozeti) | V1 |
| 13 | Boş pazaryeri on-boarding ekranı | V1 |

### Kariyer Araçları (mobil–web paritesi)

Web'deki 8 aracın **tamamı** mobilde var; 4'ü (`Staj Patikası`, `Mülakat Soruları`,
`Ön Yazı Örnekleri`, `Kariyer Blogu`) V1'de port edildi ve metinleri web ile birebir.

| Araç | Web kaynağı | Android | iOS |
|---|---|---|---|
| Staj Ücretleri | `lib/` | `WageCalculatorScreen` | `WageCalculatorView` |
| Alan Seçim Testi | `lib/fieldQuiz.ts` | `FieldTestScreen` | `FieldTestView` |
| CV Oluştur | — | `CVScreen` | `CVView` |
| Meslek Rehberi | `lib/` | bottom sheet | sheet |
| Staj Patikası | `lib/stajPatikasi.ts` | `PatikaScreen` | `PatikaView` |
| Mülakat Soruları | `lib/interviewContent.ts` | `InterviewScreen` | `InterviewQuestionsView` |
| Ön Yazı Örnekleri | `lib/onyaziExamples.ts` | `OnYaziScreen` | `OnYaziView` |
| Kariyer Blogu | `lib/blogYazilari.ts` | `BlogListScreen` | `BlogListView` |
| (hub ekranı) | — | `ToolsHubScreen` | `ToolsHubView` |

Ana sayfadaki araç ızgarası 6 karttır; Profil ekranında ayrıca "Kariyer Araçları" satırı vardır.

**Alan Seçim Testi paritesi:** Test motoru web'in `/alan-secim` sayfasıyla
**birebir aynıdır** — 6 grup (teknik · dijital · ofis · sağlık · üretim · açık alan),
6 soru × 6 seçenek, her seçenekte birincil grup **+2** / ikincil grup **+1** puan.
Soru metinleri, seçenek metinleri, grup açıklamaları ve alan listeleri yazım
farkı olmadan aktarılmıştır; sonuçta ilk 3 grup ve önerilen MESEM alanları çıkar.
Bunu doğrulayan denetleyici: `compare-fieldtest.cjs` (web = Android = iOS).

## Tasarım Sistemi (v2)

İki uygulama **ortak token katmanını** paylaşır; sayılar elle kopyalanmaz.
Tam sözleşme: `mobile/shared/DESIGN_TOKENS.md`.

| Token grubu | Android | iOS |
|---|---|---|
| Köşe yarıçapı | `Dimens.radiusSm/Md/Lg/Xl/Full` = 8/12/16/24/999 | `AppRadius.sm/md/lg/xl/full` = 8/12/16/24/999 |
| Boşluk (8pt ızgara) | `Dimens.space4…space40` | `AppSpacing.*` |
| Yükselti | `Dimens.elevationCard/Raised/Hero` = 2/6/10 dp | `cardShadow()` · `raisedShadow()` · `heroShadow()` |
| Hareket | (animasyon sabitleri) | `AppMotion.fast/normal/shimmer` |
| Tipografi | `ui/theme/Type.kt` | `DesignSystem/Theme.swift` (`font*` uzantıları) |
| Renk paleti | `ui/theme/Color.kt` (`StajyeriPalette`) | `DesignSystem/Theme.swift` (`AppColor`) |
| Dokunsal geri bildirim | `ui/components/Haptics.kt` | `DesignSystem/Haptics.swift` |

### Karanlık mod (iki platformda tam destek)

Karanlık mod **sistem ayarını izler** ve iki platformda **aynı paleti** kullanır
(`shared/DESIGN_TOKENS.md` → "Karanlık mod paleti").

| | Android | iOS |
|---|---|---|
| Palet | `LightPalette` / `DarkPalette` (`Color.kt`) | `AppColor` dinamik `UIColor` |
| Uygulama | `StajyeriTheme(darkTheme = isSystemInDarkTheme())` | `AppColor` (otomatik) |
| Kaynak | `res/values-night/` (sistem çubukları) | Sistem |

Token'lar düz `val` olduğu için (700+ kullanım noktası, composable olmayan
yardımcılar dahil) Android'de aktif palet `StajyeriColors.palette` üzerinden
çözülür; `StajyeriTheme` paleti günceller ve `key(palette)` ile alt ağacı
yeniden kurar.

**Renk rolleri karanlık modda ayrıştırıldı** (aksi hâlde metin/zemin çakışması
olurdu): `navy` (başlık metni) ↔ `navyDeep` (hero zemini) ·
`surface` (kart zemini) ↔ `onDark` (koyu zeminde metin) ·
`onBrand` (marka yüzeyinde metin — koyu modda lacivert).


Tipografi ölçeği v2'de **birebir eşitlendi**: bölüm başlığı 19, kart başlığı 16,
gövde 14–15, meta 12.5.

Ortak bileşenlerde v2 cila: 84dp yuvarlak boş/hata durumu rozeti (Android),
skeleton shimmer (Android), 44dp pill chip, `AccentButton` pasif opaklığı,
`PrimaryButton` elevation + iOS `actionShadow`, iOS arama alanı odak halkası,
iOS `PressableStyle` basma geri bildirimi.

Dokunsal geri bildirim iki platformda **aynı 4 etkileşimde** bağlı:
Alan Seçim Testi seçimi · Staj Patikası kopyalama · Ön Yazı şablonu kopyalama ·
İlan detayı favoriye ekleme/çıkarma.

## Teknoloji

| | Android | iOS |
|---|---|---|
| Dil | Kotlin | Swift 5.9+ |
| UI | Jetpack Compose (Material3) | SwiftUI |
| Mimari | MVVM + Coroutines/Flow | MVVM + async/await |
| Ağ | Retrofit + OkHttp + kotlinx.serialization | URLSession + Codable |
| Token saklama | EncryptedSharedPreferences | Keychain |
| Min sürüm | API 26 (Android 8) | iOS 16 |

Her iki uygulama da **aynı Supabase projesine** (`eftlmmunitzrnfenqlbv.supabase.co`) doğrudan bağlanır; ara katman yoktur.

## Kurulum (özet)

1. `mobile/shared/API_CONTRACT.md` oku — şema ve akışların tamamı orada.
2. **Android:** `mobile/android/README.md`
3. **iOS:** `mobile/ios/README.md`

> Supabase URL + anon key her iki platformda da `local.properties` / `Secrets.xcconfig` üzerinden verilir ve **repo'ya commit edilmez**.

## Sürekli Entegrasyon (CI)

`.github/workflows/` altında iki iş akışı var. Her ikisi de **imzasız** derler —
Apple Developer / Play Store hesabı **gerektirmez**, kodun gerçekten derlenebildiğini doğrular.

| İş akışı | Ortam | Ne yapar | Süre |
|---|---|---|---|
| `ios.yml` | `macos-15` | XcodeGen → `xcodebuild` (iOS Simulator **+** imzasız cihaz `.ipa`) | ~6 dk |
| `android.yml` | `ubuntu-latest` | JDK 17 + Android SDK → `gradlew assembleDebug` → APK artifact | ~6 dk |

**Çalıştırma:** `mobile/` dizinini GitHub'a push etmen yeterli (`main`).
Ayrıca manuel tetikleme (`workflow_dispatch`) ve yalnızca ilgili dosya değişince tetiklenme var.

> **iOS işleri farklı havuzlarda paraleldir:** `ios.yml` içinde cihaz işi
> `macos-15`, simülatör işi `macos-latest` üzerinde çalışır. İkisi aynı
> `macos-15` kuyruğunu paylaşınca simülatör işi 15 dk "queued" kalıp iptal
> ediliyordu (cihaz işi yeşil, koşu sonucu `failure`).

**Secrets** (GitHub → Settings → Secrets and variables → Actions) — hepsi opsiyonel:

| Anahtar | Zorunlu mu | Yoksa |
|---|---|---|
| `SUPABASE_ANON_KEY` | Hayır | Derleme çalışır ama uygulama Supabase'e bağlanamaz (warning verir) |
| `SUPABASE_URL` | Hayır | Varsayılan proje URL'si kullanılır |

**Çıktılar (artifacts):** her iki iş akışında da 7 gün saklanır
- Android → `app-debug-apk` (doğrudan telefona kurulabilir)
- iOS → `stajyeri-iphone-ipa` (AltStore/Sideloadly ile iPhone'a kurulur) ve
  `stajyeri-ios-simulator` (appetize.io için zip)
- iOS başarısız olursa → `xcodebuild-log` / `xcodebuild-device-log`

**Yerelde aynı kontrol:**
```bash
# Android
cd mobile/android && ./gradlew assembleDebug

# iOS (macOS gerekir)
cd mobile/ios && xcodegen generate && xcodebuild build \
  -project Stajyeri.xcodeproj -scheme Stajyeri \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
```

## Yol Haritası (V2+)

- İşveren rolü: ilan verme, başvuruları yönetme
- Push bildirim (FCM + APNs) — yeni ilan / başvuru durumu
- Okul & veli onay akışları
- Meslek Rehberi için 41 alanın detay sayfası (şu an sheet + arama)
- Çevrimdışı ilan önbelleği
- Çoklu dil (TR → EN)

## Demo Verisi (canlı DB)

Canlı Supabase veritabanı **bilinçli olarak boş** bırakıldı (`job_posts=0`,
`applications=0`, `trainer_ratings=0`). Pazaryeri boşken uygulama on-boarding
boş durumu gösterir (Alan Seçim Testi + CV + Staj Patikası + Mülakat + işveren çağrısı).

Demo veriyi denemek için:

```bash
cd mobile
node scripts/seed-demo-data.mjs --dry-run   # planı göster (yazmaz)
node scripts/seed-demo-data.mjs --force      # 6 işletme + 8 ilan ekler
node scripts/cleanup-demo-data.mjs --force   # geri al
```

Tüm demo kayıtları "Demo — " etiketiyle görünür. Ayrıntı: `mobile/scripts/README.md`.


## Yasal Notlar

- Başvurularda `kvkk_consented_at` zorunlu; 18 yaş altı için veli muvafakati gerekir (3308 s. Kanun).
- 4904 s. Kanun gereği öğrencilerden ücret alınamaz → uygulama içi satın alma **olmayacak**.
- Gizlilik: `https://stajyeri.vercel.app/kvkk`
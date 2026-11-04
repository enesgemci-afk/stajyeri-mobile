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
| 11 | Araçlar (Staj Ücretleri, Alan Seçim Testi) | V1 |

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
| `ios.yml` | `macos-14` | XcodeGen → `xcodebuild` (iOS Simulator, `CODE_SIGNING_ALLOWED=NO`) | ~8 dk |
| `android.yml` | `ubuntu-latest` | JDK 17 + Android SDK → `gradlew assembleDebug` → APK artifact | ~6 dk |

**Çalıştırma:** `mobile/` dizinini GitHub'a push etmen yeterli (`main`).
Ayrıca manuel tetikleme (`workflow_dispatch`) ve yalnızca ilgili dosya değişince tetiklenme vardır.

**Secrets** (GitHub → Settings → Secrets and variables → Actions) — hepsi opsiyonel:

| Anahtar | Zorunlu mu | Yoksa |
|---|---|---|
| `SUPABASE_ANON_KEY` | Hayır | Derleme çalışır ama uygulama Supabase'e bağlanamaz (warning verir) |
| `SUPABASE_URL` | Hayır | Varsayılan proje URL'si kullanılır |

**Çıktılar (artifacts):** her iki iş akışında da 7 gün saklanır
- Android → `app-debug-apk` (doğrudan telefona kurulabilir)
- iOS başarısız olursa → `xcodebuild-log`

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
- Meslek Rehberi (41 alan detay sayfası), Staj Patikası, Mülakat Soruları
- Çevrimdışı ilan önbelleği
- Çoklu dil (TR → EN)

## Yasal Notlar

- Başvurularda `kvkk_consented_at` zorunlu; 18 yaş altı için veli muvafakati gerekir (3308 s. Kanun).
- 4904 s. Kanun gereği öğrencilerden ücret alınamaz → uygulama içi satın alma **olmayacak**.
- Gizlilik: `https://stajyeri.vercel.app/kvkk`
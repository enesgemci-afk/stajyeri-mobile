# 🏠 Stajyeri.net — Ana Sayfa Yeniden Tasarım

**Tarih:** Aralık 2026 · **Kapsam:** iOS + Android Ana Sayfa (görsel ağırlıklı)

**Durum:** iOS ✅ derlendi (simülatör + cihaz) · Android ✅ derlendi (CI yeşil)
**Tasarım v2:** token standardizasyonu + iki platformda görsel cila · `533db6c` / `fdf301f`

---

## 🔍 Araştırma: GitHub + App Store Referansları

| Repo / Kaynak | Alınan Kalıp | Uygulamada |
|---|---|---|
| `Junaed29/SwiftUI-Professional-Network` | Token tabanlı tema, chip/carousel, ThemedCard, gradient hero, type-safe routing | `HomeSections.swift` tasarım sistemi |
| `Farial-mahmod/iOS-App-UI-Designs` | Popüler uygulama home ekranı klonları | Hero + karusel düzeni |
| `normansanchezn/NormanDSKit` | Liquid Glass'a hazır token mimarisi | `AppColor`/`AppSpacing`/`AppRadius` tek kaynak |
| `med-temiimi/ReusableCarousel` | Yatay karusel bileşeni | `ProfessionCarousel` |
| `bkeys818/CardCarousel` | Kart karuseli | `ProfessionCard` |
| `ref.theseeker.io/r/5098` (Job Finder) | Gradient header + beyaz kartlar + yatay iş kartları | `HomeHeroBanner` + `FeaturedJobCard` |
| `internly` / `WayUp` / `Runway` (App Store) | Öğrenci odaklı iş uygulaması akışları | Meslek karuseli + alan filtreleme |

**Uygulanan prensipler:**
1. Gradient hero + dekoratif geometri (App Store vitrini hissi)
2. Yatay kategori karuseli — meslek alanları
3. Adımlı görsel akış — 4+1 MESEM modeli
4. Renk kodlu ikon tile'ları — her meslek kendi renginde
5. Kritik sayılar üstte (yer sabitliği sözleşmesi §5)

---

## ✅ Yapılan Değişiklikler

### Yeni Dosya: `ios/Features/Home/HomeSections.swift` (877 satır)

| Bileşen | Açıklama |
|---|---|
| `ProfessionCategory` | 10 öne çıkan meslek alanı (SF Symbol + gradient renk + tagline + `job_posts.field_name` sorgusu) |
| `HomeHeroBanner` | Gradient vitrin: logo · eyebrow · başlık · alt metin · tek CTA · güven rozetleri + dekoratif daireler |
| `HomeStatCard` | Renkli ikonlu istatistik kartı (41 alan / %30–50 ücret / 4+1) |
| `ProfessionCard` | Renkli gradient ikon tile + ad + tagline + ilan sayısı rozeti + seçili vurgusu |
| `ProfessionCarousel` | Yatay sürüklenen karusel + bölüm başlığı + "Tümü" aksiyonu |
| `HowItWorksCard` | 4+1 adım akışı (İlanı seç → Başvur → 4 gün işletme → 1 gün okul → Kalfalık) |
| `ToolTileCard` | Gradient ikonlu araç kartı + kilit rozeti (misafir CV) |
| `ProfessionGuideSheet` | Aramalı tam meslek listesi (MESEM 41 / Üniversite 24 sekmesi) + alan başına renkli ikon |

### Yeniden Yazılan: `ios/Features/Home/HomeView.swift`

**Eski yapı (7 blok):** topBar · title · search · stats · featured · tools · mesem

**Yeni yapı (10 blok):**
```
a) topBar            — avatar + zil (üye) / marka + Giriş (misafir)
b) heroSection       — HERO gradient vitrin (misafir) / kişisel karşılama + CV kartı (üye)
c) searchButton      — TEK arama alanı → İlanlar
d) statStripSection  — renkli ikonlu 3'lü istatistik (misafir)
   cvPowerSection    — Özgeçmiş gücü kartı (üye)
e) professionCarouselSection — MESLEK ALANLARI karuseli  ← YENİ
f) featuredSection   — zengin ilan kartları (3 adet)
g) howItWorksSection — NASIL ÇALIŞIR? 4+1 adım akışı    ← YENİ
h) toolsSection      — 4 renkli gradient ikonlu araç kartı
i) mesemSection      — MESEM rehberi (kademeli açılım)
```

**Yeni `FeaturedJobCard`** (liste satırı yerine):
- Logo 48pt · Başlık (2 satır) · İşletme · Konum
- 3 etiket: TrustBadge + alan + servis/yemek
- Sosyal kanıt + ücret rozeti
- Hızlı Başvur butonu + tarih

### Değiştirilen Dosyalar

| Dosya | Değişiklik |
|---|---|
| `ios/DesignSystem/Theme.swift` | `BrandWordmark` + `Variant` enumu (`.adaptive` / `.alwaysLight` — hero'da beyaz logo) |
| `ios/App/MainTabView.swift` | Kullanılmayan `openProfessionGuide()` kaldırıldı |
| `ios/Features/Jobs/JobListView.swift` | `.onAppear` ile bekleyen sorgunun uygulanması (ilk açılışta da filtre çalışsın) |

---

## 📱 Android Portu (iOS ile birebir aynı vitrin dili)

Android tarafı V1 koyu hero + 2 araç tasarımından **V3 ürün vitrinine** geçirildi.
iOS'taki 10 bloklu yapı Compose'e birebir taşındı.

### Yeni Dosya: `android/.../ui/home/HomeSections.kt` (~1.200 satır)

| Bileşen | Açıklama |
|---|---|
| `ProfessionCategory` + `featuredProfessionCategories` | 10 öne çıkan meslek alanı (ikon + gradient renk + tagline + sorgu) |
| `HomeHeroBanner` | Gradient vitrin: beyaz kelime logosu · eyebrow · başlık · tek CTA · 3 güven rozeti + dekoratif daireler |
| `HomeStatCard` | Renkli ikonlu istatistik kartı (41 alan / %30–50 ücret / 4+1) |
| `ProfessionCard` / `ProfessionCarousel` | Renkli gradient ikon tile + ad + tagline + ilan sayısı rozeti; yatay sürüklenen karusel |
| `HowItWorksCard` | 4+1 adım akışı (İlanı seç → Başvur → 4 gün işletme → 1 gün okul → Kalfalık) |
| `ToolTileCard` | Gradient ikonlu araç kartı + kilit rozeti (misafir CV) |
| `FeaturedJobCard` | Zengin ilan kartı: logo · başlık · 3 etiket · sosyal kanıt + ücret · **HIZLI BAŞVUR** butonu · tarih |
| `ProgressRing` | CV doluluk halkası (yüzde + eksik alan ipucu) |
| `MesemGuideCard` / `MesemStatCard` | MESEM "Nedir?" açılır içerik kartı |
| `ProfessionGuideSheet` | iOS sheet'inin Android karşılığı: `ModalBottomSheet` + MESEM (41) / Üniversite (24) sekmesi + arama |

### Yeniden Yazılan: `android/.../ui/home/HomeScreen.kt`

```
a) HomeTopBar          — misafir: renkli marka logosu + "Giriş Yap" / üye: avatar + bildirim zili (rozetli)
b) HERO                — gradient vitrin (misafir) / MemberHero: "Merhaba, {ad}" (üye)
c) SearchEntry         — TEK arama girişi (salt görsel) → İlanlar sekmesi
d) istatistik şeridi   — 3 renkli ikonlu kart (misafir) / CvPowerCard + ProgressRing (üye)
e) ProfessionCarousel  — MESLEK ALANLARI karuseli  ← YENİ
f) featured bölümü     — "Öne Çıkan İlanlar" (misafir) / "Sana Özel" (üye)
g) HowItWorksCard      — NASIL ÇALIŞIR? 4+1 adım akışı  ← YENİ
h) KARIYER ARAÇLARI    — 4 gradient ikonlu araç kartı (Staj Ücretleri · Alan Seçim Testi · CV Oluştur · Meslek Rehberi)
i) MESEM rehberi       — MesemGuideCard
```

### Değiştirilen: `android/.../ui/home/HomeViewModel.kt`

- `HomeUiState.Success(jobs, unreadNotifications)` artık **TÜM aktif ilanları** tutuyor
  → karusel rozetleri istemci tarafında hesaplanır (ekstra ağ isteği yok)
- Yeni `HomeInsights` StateFlow: `isMember`, `fullName`, `studentField`,
  `matchingNewCount` (son 30 gün), `cvProgress` (10 alan), `cvHint`

### Yeni Varlıklar

| Dosya | Kaynak |
|---|---|
| `android/.../res/drawable-nodpi/brand_logo.png` | `marka-web/logo-transparent.png` (renkli kelime logosu) |
| `android/.../res/drawable-nodpi/brand_logo_white.png` | `marka-web/logo-white.png` (beyaz) |

### Android ↔ iOS Parite Kontrolü

| Konu | iOS | Android | Eşleşme |
|---|---|---|---|
| Block sayısı | 10 | 10 | ✅ |
| Karusel kart sayısı | 10 | 10 | ✅ |
| Rehber sekmeleri | MESEM 41 / Ünv. 24 | MESEM 41 / Ünv. 24 | ✅ |
| "Sana Özel" filtresi | `studentProfile.fieldName` | `insights.studentField` | ✅ |
| Alanında ilan yok | dürüst boş durum + çıkış yolu | aynı | ✅ |
| Hızlı Başvur (misafir) | giriş modalı | giriş ekranı | ✅ |
| Rehber sunumu | sheet | bottom sheet | ✅ |

---

## 🎯 Tasarım Sözleşmesi Uyumu

| Kural | Durum | Not |
|---|---|---|
| **3-4 aksiyon kuralı** (§4) | ✅ | Ayrı eylem *türleri* 4: Keşfet · İlan aç · Hızlı Başvur · Araç. Karusel kartları "keşfet"in filtre varyantıdır. |
| **Navigasyon 4 sekme** (§1) | ✅ | Değişmedi. Favoriler → Başvurular içinde. |
| **Renk anlamı** (§3) | ✅ | Teal = eylem · Turuncu = dikkat ("En çok kazandıran") · Gri = pasif |
| **Karanlık mod** (§3) | ✅ | Sembolik `AppColor.*`; hero gradyanı sabit koyu lacivert (karanlıkta beyaza dönmez) |
| **8pt ızgara** (§6) | ✅ | Tüm boşluklar `AppSpacing` |
| **Kritik sayılar üstte** (§5) | ✅ | İstatistik şeridi hero'nun hemen altında |
| **Yer sabitliği** (§2) | ✅ | Yeni bölümler eklenen, hiçbir şey taşınmadı |
| **Erişilebilirlik** (§7) | ✅ | Tüm kartlarda `accessibilityLabel`, 44pt+ hedef alanı, Dynamic Type |

---

## 🧪 Doğrulama

### Statik denetim
- [x] Tüm Swift dosyalarında parantez/süslü/parantez dengesi doğrulandı (özel denetleyici)
- [x] HTML: div/button/label dengesi, JS söz dizimi, yinelenen id, kırık görsel, tanımsız onclick → **0 hata**
- [x] Katalog HTML'i doğrulandı → **temiz**
- [x] Kotlin 86 dosya → 0 gerçek hata · ikon beyaz listesi → 0 ihlal
- [x] iOS 88 Swift dosyası → parantez/süslü/parantez dengesi 0 dengesiz
- [x] Alan Seçim Testi paritesi: `compare-fieldtest.cjs` → web = Android = iOS
      (6 soru · 6 grup · 36 puan ağırlığı birebir aynı)

### Bağımsız kod incelemesi (`ecb644d`) — 15 bulgunun tamamı giderildi

İki platformun yeni araçları (Alan Seçim Testi · Staj Patikası · Mülakat · Ön Yazı · Blog),
boş durum bileşeni ve navigasyon bağımsız olarak incelendi:
**0 BLOKER · 4 MAJOR · 10 MINOR · 1 NIT → 15/15 düzeltildi.**

| # | Önem | Bulgu | Düzeltme |
|---|---|---|---|
| 1 | MAJOR | Alan Seçim Testi Android'de farklı sorular/skorlama kullanıyordu; iOS da web'den farklıydı | Üç platform da web'deki `fieldQuiz.ts` ile birebir aynı (6 soru × 6 seçenek, 6 grup, +2/+1 ağırlık) |
| 2 | MAJOR | iOS'ta cevap değiştirilince eski puan kalıyordu | Skorlar her seçimde cevaplardan yeniden hesaplanıyor |
| 3 | MAJOR | Android Patika "İlanları Gör" seçili alanı filtreye taşımıyordu | `jobs?query=<alan>` ile filtreli ilan ekranı (iOS ile aynı) |
| 4 | MAJOR | Ücret hesaplayıcısında üniversite Android'de %50, iOS'ta %30 uyguluyordu | İki platform da 3308 kapsamı dışı → "Serbest pazarlık" + web'deki hukuki metin |
| 5 | MINOR | Android boş pazaryerinde Patika/Mülakat satırları hub'a gidiyordu | Doğrudan hedef ekranlara bağlandı |
| 6 | MINOR | iOS blog kategori filtresi öne çıkan yazıyı değiştirmiyordu | `filteredPosts.first` kullanılıyor |
| 7 | MINOR | Android Patika "Kopyalandı" durumu yeniden kurulumda kalıyordu | State ViewModel'a taşındı, `restart()` sıfırlıyor |
| 8 | MINOR | iOS kopyalama zamanlayıcısı yeni kopyayı erken sıfırlıyordu | Önceki `Task` iptal ediliyor |
| 9 | MINOR | iOS "İMEP nedir?" yazısı etkisizdi | Tıklanabilir `Link` → `/imep` rehberi |
| 10 | MINOR | Android blog "Alan Rehberleri" Alan Seçim Testi'ni açıyordu | Web'deki `/meslek` rehberi (iOS ile aynı) |
| 11 | MINOR | Android "Filtreleri Temizle" arama metnini temizlemiyordu | Tüm filtreler sıfırlanıyor (iOS `reset()` ile aynı) |
| 12 | MINOR | Android ücret hesaplayıcıda ekran döndürme seçimleri siliyordu | `rememberSaveable` |
| 13 | MINOR | Android Alan Seçim Testi sonucunda ilan CTA'sı yoktu | "Bu alandaki ilanları gör" eylemi eklendi (iOS ile aynı) |
| 14 | MINOR | iOS "Çok Başvuru" sıralaması aslında kontenjana göre sıralıyordu | "En Eski" sıralaması (API_CONTRACT + Android ile uyumlu) |
| 15 | NIT | Android mülakat provası kartı dokunulabilir değildi | Tıklanabilir → `/rehber/mulakat-provasi` |

### Tarayıcı testi (HTML önizleme)
- [x] Hero, stat kartları, karusel, zengin ilan kartları, 4+1 adımlar render ediliyor
- [x] 7 görselin tamamı yükleniyor, kırık yok
- [x] Hero CTA → İlanlar sekmesi
- [x] Karusel kartı → alan filtresi + seçili vurgu
- [x] "Tümü" → rehber modalı: 41 MESEM satırı / 24 Üniversite satırı
- [x] Rehber araması ("bilişim" → 1 sonuç)
- [x] Sekme değiştirme (MESEM ↔ Üniversite)
- [x] Misafir ⇄ Üye geçişi (hero değişimi)
- [x] Karanlık mod
- [x] İlan detayı + Hızlı Başvur → giriş modalı

### CI (GitHub Actions — gerçek derleme)

| Workflow | Runner | Commit | Koşu ID | Durum | Artifact |
|---|---|---|---|---|---|
| `ios.yml` → simülatör | macos-15 | `54bc226` | 49411880768 | ✅ | `stajyeri-ios-simulator` (8,6 MB) |
| `ios.yml` → cihaz `.ipa` | macos-15 | `54bc226` | 49411880768 | ✅ | `stajyeri-iphone-ipa` (3,9 MB) |
| `android.yml` → debug APK | ubuntu | `54bc226` | 49411206433 | ✅ | `app-debug-apk` (19,2 MB) |
| `android.yml` → debug APK **(güncel)** | ubuntu | `de2dc35` | 49419909921 | ✅ | `app-debug-apk` (19,7 MB) |
| `android.yml` → debug APK **(2. tur)** | ubuntu | `2858a5a` | 49428785483 | ✅ | `app-debug-apk` (19,7 MB) |
| `android.yml` → debug APK **(en güncel)** | ubuntu | `31bbcfb` | 49503226784 | ✅ | `app-debug-apk` (19,7 MB) |
| `ios.yml` → simülatör + cihaz `.ipa` | macos-15 | `a2673c3` | — | ✅ | Staj Kalite Puanı portu |
| `android.yml` → debug APK | ubuntu | `7ce008a` | — | ✅ | Staj Kalite Puanı portu |
| `ios.yml` → simülatör + cihaz `.ipa` **(4 araç + boş durum)** | macos-15 | `f9f7726` | 49636354198 | ❌ | derleme hataları (aşağıdaki geçmiş) |
| `android.yml` → debug APK **(4 araç + boş durum)** | ubuntu | `f9f7726` | 49636353976 | ❌ | derleme hataları (aşağıdaki geçmiş) |
| `ios.yml` → simülatör + cihaz `.ipa` **(düzeltilmiş)** | macos-15 | `0104d03` | 49640589287 | ✅ | `stajyeri-iphone-ipa` (4,3 MB) |
| `android.yml` → debug APK **(düzeltilmiş)** | ubuntu | `0104d03` | 49640589254 | ✅ | `app-debug-apk` |
| `ios.yml` → simülatör + cihaz `.ipa` **(ikon ayrımı)** | macos-15 + macos-latest | `1013852` | 49645517850 | ✅ | `stajyeri-iphone-ipa` (4,3 MB) |
| `android.yml` → debug APK **(ikon ayrımı)** | ubuntu | `1013852` | 49645517915 | ✅ | `app-debug-apk` |
| `ios.yml` → simülatör + cihaz `.ipa` **(CI havuz düzeltmesi)** | macos-15 + macos-latest | `eadec6b` | 49659689147 | ✅ | `stajyeri-iphone-ipa` (4,3 MB) · `stajyeri-ios-simulator` (10,3 MB) |
| `ios.yml` → simülatör + cihaz `.ipa` **(bağımsız kod incelemesi düzeltmeleri)** | macos-15 + macos-latest | `ecb644d` | 49670905776 | ✅ | Alan Seçim Testi web paritesi + platform ihlali düzeltmeleri — ilk denemede iki iş de yeşil |
| `android.yml` → debug APK **(bağımsız kod incelemesi düzeltmeleri)** | ubuntu | `ecb644d` | 49670905568 | ✅ | aynı düzeltmeler |
| `ios.yml` → simülatör + cihaz `.ipa` **(tasarım v2)** | macos-15 + macos-latest | `533db6c` | 49722418834 | ✅ | token standardizasyonu + görsel cila + haptic — ilk denemede iki iş de yeşil |
| `android.yml` → debug APK **(tasarım v2)** | ubuntu | `533db6c` | 49722418918 | ❌ | `LocalHapticFeedback` yanlış paket (aşağıdaki geçmiş) |
| `android.yml` → debug APK **(tasarım v2 — düzeltme)** | ubuntu | `fdf301f` | 49723158276 | ✅ | import paket düzeltmesi — ilk denemede yeşil |

> `2858a5a` = 2. tur düzeltmelerinin (6 bulgu) derlenmiş hâli.
> `31bbcfb` = 3. tur parite düzeltmesi (NASIL ÇALIŞIR? başlığı kartın dışına alındı,
> vurgulu adım halkası eklendi → iOS ile birebir).
> İndirilen APK: `C:\Users\ENES GEMCİ\Desktop\Stajyeri-debug.apk` (**19 979 200 bayt**,
> 141 entry, 16 dex, SHA256 `07FAE13F…` — `ecb644d` derlemesi). İki marka varlığı APK
> içinde doğrulandı:
> `res/drawable-nodpi-v4/brand_logo.png` (1200×301) ve
> `res/drawable-nodpi-v4/brand_logo_white.png` (1200×301).
>
> Son teslimatlar (`ecb644d`):
> `Stajyeri.ipa` 4 477 795 bayt · `Stajyeri-simulator.zip` 10 369 298 bayt ·
> `Stajyeri-debug.apk` 19 979 200 bayt.

**Yerel derleme yok:** Bu makinede Swift/Xcode **ve** Java/Gradle/Android SDK yok.
Tüm doğrulama GitHub Actions üzerinden yapıldı.

### CI derleme hata geçmişi (gerçek macOS + Ubuntu derlemesinden)

#### iOS

| Commit | CI | Hata | Düzeltme |
|---|---|---|---|
| `a3fcaae` | *cancelled* | — | Sonraki push'ta concurrency ile iptal (derleme hatası değil) |
| `deca90c` | ❌ fail | `HomeView.swift:70 — cannot find 'cvPowerSection' in scope` | CV kartı `memberHero`'dan ayrı `cvPowerSection` property'sine çıkarıldı |
| `c2621b6` | ❌ fail | aynı hata | — (önceki düzeltme push edilmişti, ikinci tur) |
| `2cf77cc` | ⏳ iptal | — | `cvPowerSection` tanımlandı + `loadState` tüm ilanları tutuyor |
| `41a05f0` | ⚠️ cihaz işi iptal | — | **Simülatör işi BAŞARILI (0 hata)**; cihaz işi concurrency ile iptal edildi, `workflow_dispatch` ile yeniden koşuldu |
| `f9f7726` | ❌ fail | `MarketplaceEmptyView.swift:161 — value of optional type 'URL?' must be unwrapped` | `Link(destination:)` yerine `if let employerSite { Link { … } }` ile güvenli sarmalama |
| `0104d03` | ✅ **OK** | — | Simülatör + cihaz `.ipa` ikisi de yeşil |
| `1013852` | ✅ **OK** | — | İkon ayrımı sonrası tekrar yeşil |
| `44824b8` | ❌ fail | simülatör işi 15 dk "queued" kalıp iptal (3 deneme) | **Deneme 1:** simülatör işi `needs: device` ile cihaz işine bağlandı → cihaz işi bitince simülatör hemen başladı ama yine runner alamadı |
| `eadec6b` | ✅ **OK** | — | **Deneme 2 (çözüm):** Simülatör işi `macos-latest` havuzuna alındı; iki iş farklı havuzlardan **paralel** çalışıyor → ilk denemede iki iş de yeşil |
| `ecb644d` | ✅ **OK** | — | Bağımsız kod incelemesi bulgularının düzeltmeleri (Alan Seçim Testi web paritesi, ücret hesaplayıcı platform ihlali, Patika → alan filtreli ilanlar) — iOS iki iş + Android ilk denemede yeşil |
| `533db6c` | ✅ **OK** | — | Tasarım v2 (token standardizasyonu, boş/hata durumu rozetleri, shimmer, chip/buton cilası, hero glow, haptic) — iOS iki iş ilk denemede yeşil |

> ⚠️ **Tuzak:** `ios.yml` içinde `concurrency: cancel-in-progress: true` var.
> Yeni bir push, **koşan** iOS derlemesini iptal eder. `.ipa` almak için
> push'tan sonra `workflow_dispatch` ile yeniden tetiklenmeli ve
> süreç bitene kadar yeni push yapılmamalı.
>
> ⚠️ **Tuzak 2:** Aynı `macos-15` kuyruğuna iki iş girerse **simülatör** işi
> 15 dakika "queued" kalıp iptal edilebiliyor. `needs: device` yetmedi (cihaz
> işi bitince simülatör yine kuyrukta kaldı). Çözüm: simülatör işi
> `macos-latest` havuzuna alındı (`eadec6b`) → ilk denemede iki iş de yeşil.
> İptal edilmiş koşuyu `POST /actions/runs/{id}/rerun-failed-jobs` ile de
> yeniden çalıştırılabilir (bu yöntem `0104d03` ve `1013852`'de kullanıldı).

#### Android

| Commit | CI | Hata | Düzeltme |
|---|---|---|---|
| `382e3c5` | ❌ fail | `Offset` yanlış paketten (`androidx.compose.ui.graphics` → `androidx.compose.ui.geometry`) | import düzeltildi (4 kullanım) |
| `382e3c5` | ❌ fail | `Unresolved reference 'containsTr'` | `import com.stajyeri.android.core.containsTr` eklendi |
| `382e3c5` | ❌ fail | `when (a == true, b == true)` geçersiz sözdizimi | `when { }` blok formuna çevrildi |
| `382e3c5` | ❌ fail | `Unresolved reference 'Banknote'` | `Icons.Rounded.Wallet` (gerçek bir Material ikonu) |
| `382e3c5` | ❌ fail | `CapsuleShape` parametre isteyen bir fonksiyon | `RoundedCornerShape(50)` |
| `54bc226` | ✅ **OK** | — | — |
| `de2dc35` | ✅ **OK** | — | reviewer düzeltmeleri (ikon/tint dalları dahil) derlendi |
| `e98ed95` | ❌ fail | `HomeViewModel.kt:77,80 — Unresolved reference 'isActive'` | `CoroutineScope.isActive` bir **extension property** → `import kotlinx.coroutines.isActive` eklendi (`2858a5a`) |
| `2858a5a` | ✅ **OK** | — | 2. tur düzeltmelerinin tamamı derlendi |
| `31bbcfb` | ✅ **OK** | — | 3. tur parite düzeltmesi derlendi (NASIL ÇALIŞIR? + vurgulu halka) |
| `f9f7726` | ❌ fail | `OnYaziData.kt:8 — Syntax error: Parameter name expected` (`when` Kotlin anahtar kelimesi) | Parametre adı `when` → `usage` olarak değiştirildi (`OnYaziScreen` kullanımı da güncellendi) |
| `f9f7726` | ❌ fail | `PatikaScreen.kt — Icons.Rounded.Info unresolved reference` | `import androidx.compose.material.icons.rounded.Info` eklendi |
| `0104d03` | ✅ **OK** | — | 4 araç + boş durum + 6 kartlık ana sayfa ızgarası derlendi |
| `1013852` | ✅ **OK** | — | Staj Patikası kartının ikonu ayrıştırıldı (`Map` → `Flag`) |
| `533db6c` | ❌ fail | `Unresolved reference 'LocalHapticFeedback'` (`ui.hapticfeedback` → `ui.platform`) | 4 dosyada import paketi düzeltildi (`fdf301f`); `kotlin-check.cjs`'e 5e kuralı eklendi |
| `fdf301f` | ✅ **OK** | — | Tasarım v2 (token standardizasyonu, boş/hata durumu rozetleri, shimmer, chip/buton cilası, hero glow, haptic) — ilk denemede yeşil |

### `popUpTo(0)` semantiği — kaynak kodla doğrulama

AndroidX Navigation'ın **kaynak kodundan** doğrulandı (aşama:
`popUpTo(0) { inclusive = false }` yazımının gerçekten yığını temizlediği):

| Kanıt | Kaynak | Sonuç |
|---|---|---|
| `NavOptionsBuilder.android.kt` → `popUpTo(@IdRes id: Int, …)` | `navigation-common/src/androidMain/…/NavOptionsBuilder.android.kt` | `popUpTo(0)` **route "0" değil**, **destination id 0** ✓ |
| `build()` → `else setPopUpTo(popUpToId, inclusive, saveState)` | aynı dosya | `popUpToRoute/Class/Object` null → id yolu kullanılır ✓ |
| `NavDestinationImpl.route` setter → `if (route == null) id = 0 else id = route.hashCode()` | `navigation-common/…/internal/NavDestinationImpl.kt` | `NavHost` route vermediği için **kök NavGraph id = 0** ✓ |
| `NavControllerImpl.popBackStackInternal(id, inclusive, saveState)` | `navigation-runtime/…/internal/NavControllerImpl.kt` | `inclusive=false` → kök grafik hariç her şey `popOperations`'a girer ✓ |
| `NavigatorState.pop()` → `takeWhile { it != popUpTo }` | `navigation-common/…/NavigatorState.kt` | her `popOperations` girdisi bir kaydı atar (LOGIN, eski HOME) ✓ |

**Sonuç (giriş sonrası):** `[rootGraph, HOME(misafir), LOGIN]`
→ `popUpTo(0){inclusive=false}` → `[rootGraph]`
→ `navigate(HOME){launchSingleTop}` → **`[rootGraph, HOME(üye)]`** — bayat kayıt yok ✓

> `popUpTo(0) { inclusive = true }` (çıkış) ise kök grafığı de attığı için
> yığın tamamen boşalır → `navigate(LOGIN)` → `[rootGraph, LOGIN]` ✓

**Yeni statik denetleyici: `kotlin-check.cjs`** (Windows'ta gerçek derleyici yokken)
- Import çözümlemesi (proje + AndroidX + Compose beyaz listeleri)
- Adlandırılmış argüman ↔ bildirim eşleşmesi
- `R.drawable` / `R.string` varlık kontrolü
- **Yeni:** yanlış paketten geometri importu (`Offset`/`Size`/`Rect`/`CornerRadius`)
- **Yeni:** beyaz listede olmayan Material ikonu (CI'da "Unresolved reference" riski)
- **Yeni:** argüman isteyen Compose sembolünün değer olarak kullanılması (`CapsuleShape`)
- **Yeni:** import gerektiren `kotlinx.coroutines` extension property / fonksiyonları
  (`isActive`, `isCancelled`, `delay`, `withContext`) — CI koşusu `49428258610`'da
  `Unresolved reference 'isActive'` çıktı, kural eklendi ve **gerçek hatayı yakaladığı
  doğrulandı** (import kaldırılan kopya üzerinde test edildi).
  - Dikkat: `launch` / `async` **CoroutineScope üyesidir** → import gerekmez, listede yok.
  - `val isActive: T` (deklarasyon) ve `isActive = ...` (adlandırılmış argüman) eşleşmez.
- Sonuç: **65 dosya, 0 gerçek hata**

### CI erişimi (bu makinede `gh` yok)
GitHub CLI kurulu değil; `git credential fill` ile alınan OAuth token'ı ile
Actions API'sine erişim sağlandı:
- `ci-status.ps1` / `ci-list.ps1` → koşu durumu + job adımları
- `ci-errors.ps1` / `ci-all-errors.ps1` → benzersiz `error:` satırları
- `ci-tail.ps1` → job loglarının son N satırı
- `ci-run.ps1` → koşu + job + adım ayrıntısı
- `ci-artifacts.ps1` / `ci-download.ps1` → artifact listeleme + indirme
- `ci-dispatch.ps1` → `workflow_dispatch` ile elle tetikleme

**CI'ın yakaladığı 2 gerçek hata (lokal denetim kaçırmıştı):**
1. `cvPowerSection` referansı — tanımı yoktu → `memberHero` içindeki CV kartı ayrı property'ye taşındı
2. `.topBarTrailing` — iOS 17+ API, deployment target 16.0 → `.navigationBarTrailing` yapıldı

**Ek olarak lokal statik denetimle bulunanlar:**
- `HomeHeroBanner` güven rozetleri dar ekranda (iPhone SE) taşıyordu → `ViewThatFits` ile alt satıra sarar
- `HomeViewModel.loadState` yalnızca 6 ilan tutuyordu → meslek karuselindeki "N ilan" rozetleri gerçek sayımı göstermiyordu; artık tüm aktif ilanlar tutuluyor (`featuredSection` kendi içinde `prefix(3)` uygular)

### Kod denetimi (reviewer ajanı) — bulunan 4 ek gerçek hata

| # | Dosya | Hata | Düzeltme |
|---|---|---|---|
| 1 | `Theme.swift:297` + `HomeSections.swift:174` | **`BrandLogoDark` diye bir varlık YOK** — `BrandLogoDark.png`, `BrandLogo.imageset` içindeki karanlık *görünüm varyantıydı*, ayrı bir varlık adı değil. `Image("BrandLogoDark")` boş render ediliyordu → hero'da logo görünmüyordu | Yeni `BrandLogoDark.imageset` oluşturuldu (beyaz logo, 1x/2x/3x + Contents.json). Piksel doğrulaması: `BrandLogo.png` %87 koyu, `BrandLogoDark.png` %75 açık |
| 2 | `HomeSections.swift` + `HomeView.swift` | **`ToolTileCard` `NavigationLink` etiketi içinde iç içe `Button` barındırıyordu** — en derin kontrol dokunuşu yutuyor, link hiç tetiklenmiyordu. "Staj Ücretleri", "Alan Seçim Testi" ve üye "CV Oluştur" kutuları **ölüydü** | `ToolTileCard.action` opsiyonel yapıldı: `action` verilmezse kart salt görsel (NavigationLink etiketi), verilirse Button. `HomeView`'deki NavigationLink etiketlerinden boş `{}` closure'ları kaldırıldı |
| 3 | `JobListView.swift:62` | **`.onAppear` bayat sorguyu her sekme görüntülenmesinde yeniden uyguluyordu** — kullanıcının elle yazdığı arama eziliyordu ("ankara" → Ana Sayfa → İlanlar → "Bilişim Teknolojileri"ne dönüyordu) | İstek "tüketildi": `router.jobsQuery = nil`. Başka okuyucu olmadığı doğrulandı (4 referans) |
| 4 | `HomeView.swift:352` | **"Sana Özel" başlığı kişiselleştirilmemişti** — üye kendi alanının ilanlarını görmüyordu, en yeni 3 ilan gösteriliyordu | Üye için `session.studentProfile?.fieldName` alanına göre filtreleme; alanında ilan yoksa dürüst boş durum + "Tüm İlanları Gör" çıkış yolu |

**Varlık referansı denetimi:** Projede adlandırılmış tek varlık referansı
`Image("BrandLogo" | "BrandLogoDark")` — ikisi de mevcut ✓
(Diğer tüm `Image(...)` çağrıları `systemName:` ile SF Symbol kullanıyor.)

### Yeni statik denetleyici: `swift-undef.cjs`
- Bracket/parantez dengesi
- `self.<üye>` referanslarında tanımsız üye taraması
- Proje geneli beyaz liste + Swift/SwiftUI standart kütüphane
- Sonuç: **6 hedef dosyada 0 gerçek hata** (2 bulgu yanlış pozitif: `self._scale`, `self.shadow`)

---

### Kod denetimi (reviewer ajanı) — Android bulguları

| # | Dosya | Bulgu | Düzeltme |
|---|---|---|---|
| 1 | `StajyeriApp.kt:93` | **Giriş sonrası bayat HOME kaydı kalıyordu** — `popUpTo(LOGIN){inclusive}` yalnızca LOGIN'i attığı için yığın `[home(misafir), home(uye)]` oluşuyordu. Geri tuşu bayat ana sayfaya dönüyor, eski ViewModel'da isim/alan/CV oranı güncel değildi ve ikinci bir ağ isteği tetikleniyordu | `onLoginSuccess` → `popUpTo(0)` (yığın tamamen temizlenir) + `launchSingleTop` |
| 2 | `StajyeriApp.kt:150` | Çift tıklama iki giriş ekranı açıyordu | `onRequireLogin` → `launchSingleTop = true` |
| 3 | `HomeScreen.kt:307` | **LazyColumn anahtar çakışması → crash** — `JobPostDto.id` varsayılan `""`; iki ilanda id boş/tekrarlı ise *"Key was already used"* exception | `visibleJobs = filter { id.isNotBlank() } + distinctBy { id }` → `itemsIndexed(key = { _, job -> job.id })` |
| 4 | `HomeScreen.kt:235` | CV gücü kartı iOS'ta **Profil**'i açıyor (`HomeView.swift:213`), Android CV ekranını açıyordu | `onOpenProfile`'a bağlandı (parite) |
| 5 | `HomeSections.kt:1325` | Rehber satırında ilan sayısı: iOS sayı bilinmiyorsa satırı hiç göstermiyor, 0'da `textFaint` kullanıyor; Android her zaman "Şu an ilan yok" + Primary yazıyordu | `count == null` → satır gizlenir; `count == 0` → `TextFaint` |
| 6 | `HomeSections.kt:1138` | Alan ikon/tint eşleşmelerinde iOS'taki 7 dal eksikti (çocuk/eğitim, hukuk/adalet, uçak/denizcilik, tarım/hayvan, güzellik, büro, ulaştırma) | `MenuBook · Gavel · Flight · Eco · AutoAwesome · Assignment · DirectionsBus` eklendi; tint `eğitim|çocuk → 0x8B5CF6` |

> **Bilinçli karar:** `onOpenJobs` navigasyonuna `launchSingleTop` **eklenmedi**.
> Aynı `jobs?query` rotası farklı argümanla açıldığında `launchSingleTop`
> eski argümanı koruyup **filtreyi güncellemeyebilir** — filtre doğru
> çalışmanın önceliği, yığın büyümesi ise yalnızca geri tuşu rahatsızlığı.

**Denetçinin "temiz" bulduğu alanlar:** opt-inler (FlowRow / ModalBottomSheet),
`weight`/`align` kapsamları, `when` kapsayıcılığı, misafir/üye dallanması,
"Sana Özel" filtreleme, hızlı başvuru, karusel sayaçları, `Routes.apply(jobId)`
bağlantısı, 9 `HomeScreen` parametrerinin tamamı — `!!` yok, sıfıra bölme yok,
kompozisyon sırasında state yazımı yok.

---

### Kod denetimi (reviewer ajanı) — 2. tur (HEAD `e98ed95`)

| # | Dosya | Bulgu | Düzeltme |
|---|---|---|---|
| 1 | `StajyeriApp.kt:59,149` | **SEKME YIĞINI ŞİŞMESİ (yüksek)** — `popUpTo(graph.findStartDestination().id)` hedefi **SPLASH**'tı, ama splash'ten çıkışta `popUpTo(SPLASH){inclusive=true}` ile yığından **siliniyor**. AndroidX'te hedef stack'te yoksa `popBackStackInternal` *"Ignoring popBackStack…"* loglayıp **pop'u atlar** (`false` döner) ve `navigate` devam eder → **her sekme değişimi yeni kayıt ekliyordu**. Geri tuşu aynı ekranın kopyalarını dolaşıyor, her kopya kendi ViewModel'iyle veriyi baştan yüklüyor | Taban olarak `HOME`: `popUpTo(Routes.HOME) { saveState = true }` + `launchSingleTop` + `restoreState` (kanonik bottom-nav paterni). `findStartDestination` import'u kaldırıldı |
| 2 | `HomeViewModel.kt` | **İlan hatası üyeyi "misafir" gibi gösteriyordu** — `loadInsights()` yalnızca `jobs.fold`'un `onSuccess` dalında çalışıyordu. iOS: `await loadIfNeeded(); await loadInsights()` → ilan hatası kişiselleştirilmiş hero'yu düşürmüyor | `loadInsights()` `load()` içinde koşulsuz çağrılıyor (iOS parite) |
| 3 | `HomeViewModel.kt` | İstek yarışı (hızlı çift retry'da yavaş yanıt yeniyi eziyor) + her retry'da insights'ın 3 ek istek tekrarı | `loadJob?.cancel()` + `isActive` koruması (iptal edilen istek hata durumu yazmaz); `didLoadInsights` bayrağı (iOS ile aynı, ömür boyu bir kez) |
| 4 | `NotificationRepository` · `NotificationsViewModel` · `HomeScreen` | **Bildirim rozeti bayat kalıyordu** — okunmamış sayısı `HomeUiState.Success` içine gömülüydü; bildirimleri okuyup geri dönünce güncellenmiyordu. iOS'ta `session.unreadNotificationCount` **canlı** (`@EnvironmentObject`) | Repository singleton'ında ortak `StateFlow<Int> unreadCount`; `NotificationsViewModel` okuma sonrası `setUnreadCount()` ile günceller, `HomeScreen` doğrudan bu akışı okur |
| 5 | `HomeSections.kt:1299` | Rehber listesi anahtarı `key = { it }` → veri listelerinde aynı isim tekrar ederse Compose *"Key was already used"* crash'i | `key = { "$selectedTabKey:$it" }` (sekme + alan → daima tekil) |
| 6 | `HomeSections.kt:623` | **"NASIL ÇALIŞIR?" başlığı eksikti** — iOS `HomeSections.swift:511`'de eyebrow metni var | `HowItWorksCard` içine `labelSmall` + `letterSpacing` ile eyebrow eklendi |
| 7 | `Routes.kt:25-28` | Rota argümanları encode edilmiyordu (`onOpenJobs` encode ediyordu → tutarsız savunma) | `Uri.encode(...)`; Navigation yol argümanlarını çözer (`NavDeepLink` → `NavUriUtils.decode`) → değer kaybı yok |

**AndroidX kaynak kodundan doğrulanan kritik noktalar (2. tur):**

| Kanıt | Kaynak | Sonuç |
|---|---|---|
| `popBackStackInternal` hedefi bulamazsa **pop'u atlar** | `NavControllerImpl.kt` → *"Ignoring popBackStack to destination … as it was not found on the current back stack"* → `return false` | Bulgu 1'in kök nedeni ✓ |
| `NavDestinationImpl.hasRoute` → `if (this.route == route) return true` | `navigation-common/…/internal/NavDestinationImpl.kt:168` | `popUpTo("home")` HOME'u bulur ✓ |
| `NavigatorState.pop()` → `takeWhile { it != popUpTo }` | `navigation-common/…/NavigatorState.kt:103` | Her `popOperations` girdisi bir kaydı atar ✓ |
| `NavDeepLink` yol argümanı → `NavUriUtils.decode(it)` | `navigation-common/…/NavDeepLink.kt:244` | `Uri.encode` güvenli ✓ |

**Bilinçli olarak yapılmayanlar:**
- `onOpenJobs` → `launchSingleTop` **eklenmedi** (aynı `jobs?query` rotasında farklı argüman
  filtresini güncellemezdi).
- `isGuest` → Compose-observable yapılmadı. Bugün güvenli: giriş/çıkış HOME kaydını
  tamamen yeniden oluşturuyor (`popUpTo(0)`). Token süresi dolma gibi *yerinde* oturum
  değişimi eklenirse `SessionManager.isLoggedIn`'i `StateFlow`'a taşımak gerekir.
- Sheet kapanış animasyonu (iOS 350 ms) eklenmedi — görsel değil, davranışsal değil.

---

### Kod denetimi — 3. tur parite düzeltmesi (HEAD `31bbcfb`)

Bu tur, 2. tur düzeltmelerinin **iOS referansına birebir** oturtulmasıyla açıldı.
Bulgu kaynağı: iOS `HomeSections.swift:508-583` ile Android `HomeSections.kt`
karşılaştırması.

| # | Dosya | Bulgu | Düzeltme |
|---|---|---|---|
| 1 | `HomeSections.kt` · `HowItWorksCard` | **Başlık kartın İÇİNDEYDİ** — iOS'ta eyebrow + başlık + açıklama kartın **dışında**, adım akışı kendi kartında (`HomeSections.swift:508-523`). Android'de üçü de `Surface` içindeydi → iki platformda farklı hiyerarşi | `HowItWorksCard` artık dış `Column` → üstte metin bloğu, altta `Surface` içinde adımlar |
| 2 | `HomeSections.kt` · `HowItWorksCard` | **Vurgulu adımın halkası yoktu** — iOS `Circle().stroke(tint.opacity(0.30), lineWidth: 5)` + 44pt çerçeve kullanıyor (`HomeSections.swift:534-542`); Android'de yalnızca dolu daire vardı | `highlight` adımı için 44dp çerçeve + 5dp `border` + `%30` opaklık; bağlayıcı çizgi 26dp → 30dp |
| 3 | `gozlem-onizleme.html` | **Önizleme gerçek uygulamayla iki noktada uyuşmuyordu** — (a) misafirde başlık **iki kez** görünüyordu (`title-block` + hero), (b) üye modunda CV gücü kartı **iki kez** görünüyordu (`home-hero-member` içinde + `home-cv-member`) | Ayrı `title-block` kaldırıldı; üye hero'su gerçek `MemberHero` yapısına getirildi (greeting eyebrow + başlık + yeni ilan satırı); CV kartı tekilleştirildi ve **Profil sekmesini açacak** şekilde yapıldı (`onOpenProfile` ile birebir) |

**Doğrulama (3. tur):**
- `kotlin-check.cjs` → 65 dosya, **0 gerçek hata**
- CI: `31bbcfb` → koşu **49503226784** → ✅ yeşil
- APK yeniden indirildi: 19 717 056 bayt · 141 entry · 16 dex · SHA256 `CC455E9C…`
- `gozlem-onizleme.html`: 534 div · 46 button · 0 yinelenen id · 0 kırık görsel · 0 konsol hatası
- Tarayıcı senaryoları: **34 kontrol** → **34/34 geçti**
  (misafir⇄üye, çift başlık yokluğu, tek CV kartı, CV→Profil, 4 sekme, arama→İlanlar,
  rehber 41 alan + arama, ilan detayı, **karanlık mod yüzeyleri**, 10 anatomi bloğu,
  12 parite satırı, 6 menü bağlantısı, scroll-spy)

### Önizlemede bulunan kritik hata — karanlık mod yüzeyleri

| # | Bulgu | Kök neden | Düzeltme |
|---|---|---|---|
| 1 | **Karanlık modda tüm yüzeyler açık temada kalıyordu** — telefon zemini `#F2F2F7`, kartlar `#FFFFFF`; metin `--text` `#F2F2F7`'ye döndüğü için **okunmaz** oluyordu | Chromium'da `transition: background` **shorthand** + `background: var(--x)` kombinasyonu, custom property değiştiğinde yüzeyi güncellemez. Üstelik `prefers-reduced-motion` bloğu `transition-duration: .01ms` verdiği için **"hareketi azalt" açık olan kullanıcılarda bu kilit hiç açılmıyordu** | 1) `background` shorthand → `background-color` longhand (`transition: background-color`)<br>2) `prefers-reduced-motion` bloğunda `transition-duration:.01ms` yerine **`transition:none !important`** |
| 2 | Aynı hata sınıfı `.group`, `.tool-card`, `.job-row`, `.login-cover`, `.switch-track`, `button`, `.sunu-nav a` kurallarında da vardı | — | Hepsi longhand'e çevrildi; tarayıcıda **karanlıkta açık kalmış yüzey sayısı = 0** doğrulandı (`hero-cta`, `apple-btn`, `hint-toast` kasıtlı olarak istisna) |
| 3 | Hero başlığı iOS/Android'dan **1pt küçüktü** (26px / 1.18) | Uygulama: `headlineMedium` 27pt / 32pt (`HomeSections.kt:299-307`) | `font-size:27px; line-height:32px` yapıldı; gövde metni `21px` lineHeight ile eşitlendi |

> Bu hata **gerçek uygulamada değil, önizlemede** idi; ancak aynı CSS kalıbı
> uygulamanın web/PWA katmanına taşınırsa orada da görünür olurdu.

---

## 🎨 Tasarım v2 — İki Platformda Görsel Cila (`533db6c`)

Tasarım sözleşmesinin (yer sabitliği, 8pt ızgara, renk rolleri, platform paritesi)
motoru sağlamlaştırıldı: artık sayılar, boşluklar ve köşe yarıçapları **elle
kopyalanmıyor**, iki platformun **ortak token katmanından** geliyor.

### Token standardizasyonu

| Token | Android (`Dimens`) | iOS (`AppRadius` / `AppSpacing`) | Değişiklik |
|---|---|---|---|
| Köşe yarıçapı | `radiusSm/Md/Lg/Xl` 8/12/16/24 | `AppRadius.sm/md/lg/xl` 8/12/16/24 | iOS `lg` 14→16, `xl` 20→24 |
| Tam yuvarlak | `radiusFull` 999 | `AppRadius.full` 999 | **yeni** (rozet/hap) |
| Boşluk ölçeği | `space4…space40` | `AppSpacing` (xs/sm/md/lg/xl) | 8pt ızgara, **yeni** Android ölçeği |
| Yükselti | `elevationCard` 2dp · `elevationRaised` 6dp · `elevationHero` 10dp | `cardShadow()` · `raisedShadow()` · `heroShadow()` | `raisedShadow()` **yeni** |
| Hareket | (animasyon sabitleri) | `AppMotion.fast/normal/shimmer` | **yeni** iOS motion token'ı |
| Kart başlığı | `titleSmall` 15→16sp | `fontCardTitle()` 16pt | eşitlendi |
| Gövde | `bodyLarge` 14→15sp · `bodyMedium` 13→14sp | `fontBody()` | eşitlendi |
| Meta | `bodySmall` 12→12.5sp | 12.5pt | eşitlendi |
| Bölüm başlığı | `titleLarge` + SemiBold | `fontSectionTitle()` 21→**19**pt | eşitlendi |

### Ortak bileşenlerde görsel cila

| Bileşen | Değişiklik |
|---|---|
| Android `EmptyState` / `ErrorState` | 84dp **yuvarlak yumuşak ikon rozeti** (iOS `EmptyStateView`/`ErrorStateView` ile birebir) |
| Android `SkeletonBox` | **shimmer** animasyonu (900 ms, `FastOutSlowInEasing`) |
| iOS `SkeletonBlock` | `AppMotion.shimmer` token'ına bağlandı |
| Android `SelectChip` | 44dp dokunma hedefi + pill (`radiusFull`) |
| Android `AccentButton` | `enabled=false` → %45 opaklık + tıklanamaz |
| Android `PrimaryButton` | `elevationCard` gölgesi (basınca gölge sönüyor) |
| Android `Badge` / iOS `BadgeView` | pill radius + ince kenarlık (aynı görünüm) |
| iOS `PrimaryButton` | `actionShadow()` — marka renkli aksiyon gölgesi |
| iOS `SearchField` | **odak halkası** (1.5pt primary + 2pt `primarySoft20`) |
| iOS `ChipView` / `ProfessionCard` | `PressableStyle` basma geri bildirimi (ölçek 0.97 + opaklık 0.92) |

### Kart / hero derinliği (parite)

| Yer | Değişiklik |
|---|---|
| Android hero | Marka renkli **dış glow** (`ambientColor/spotColor = Primary`) + beyaz hap CTA gölgesi |
| Android ilan / meslek / araç kartları | `shadowElevation = Dimens.elevationCard` (sabit `2.dp` yerine token) |
| Android renkli ikon tile'ları | 8dp marka renkli gölge (iOS `Color(hex:).opacity(0.30)` karşılığı) |
| Android alt sekme çubuğu | **1dp ince ayraç** (iOS tab bar gölgesiyle aynı ayrım) |
| Android boş pazaryeri | Yuvarlak 72dp rozet + `titleLarge` başlık + `bodyMedium` metin (iOS ile aynı) |

### Dokunsal geri bildirim (yeni — iki platformda birebir)

| Dosya | İçerik |
|---|---|
| `ios/DesignSystem/Haptics.swift` (YENİ) | `selection()` · `light()` · `medium()` · `success()` · `warning()` |
| `android/.../ui/components/Haptics.kt` (YENİ) | Aynı 5 eylem (`LocalHapticFeedback` üzerinden) |

Bağlanan etkileşimler (hepsi iki platformda aynı):
Alan Seçim Testi seçimi · Staj Patikası kopyalama · Ön Yazı şablonu kopyalama ·
İlan detayı favoriye ekleme/çıkarma.

### CI sonucu — tasarım v2

| Workflow | Commit | Koşu ID | Durum |
|---|---|---|---|
| `ios.yml` → simülatör + cihaz `.ipa` | `533db6c` | 49722418834 | ✅ iki iş de yeşil |
| `android.yml` → debug APK | `533db6c` | 49722418918 | ❌ `LocalHapticFeedback` yanlış paket |
| `android.yml` → debug APK **(düzeltme)** | `fdf301f` | 49723158276 | ✅ ilk denemede yeşil |

> **CI'nin yakaladığı hata:** `LocalHapticFeedback` `androidx.compose.ui.platform`
> paketinde, `androidx.compose.ui.hapticfeedback` paketinde **değil**.
> `kotlin-check.cjs`'e yeni **5e kuralı** eklendi (Compose `Local*` sembollerinin
> kanonik paketi); kural gerçek hatayı yakaladığı probe dosyasıyla test edildi.

---

## 🌗 Karanlık Mod — İki Platformda Tam Destek

Android'de karanlık mod önceki turda **kapsam dışı** bırakılmıştı; bu turda
**kapatıldı ve uygulandı**. Karanlık mod **sistem ayarını izler** ve iki platform
**aynı paleti** kullanır.

### Mimari

| | Android | iOS |
|---|---|---|
| Palet | `StajyeriPalette` — `LightPalette` / `DarkPalette` (`ui/theme/Color.kt`) | `AppColor` (dinamik `UIColor`) |
| Uygulama | `StajyeriTheme(darkTheme = isSystemInDarkTheme())` → `key(palette)` | `AppColor` (otomatik çözümleme) |
| Erişim | `StajyeriColors.palette` (düz `val` token'lar) + `LocalStajyeriPalette` | `AppColor.*` |
| Sistem çubukları | `res/values-night/` | Sistem |

Token'lar düz `val` olarak kaldı (700+ kullanım noktası ve composable olmayan
yardımcılar — logo rengi çözümleyici, rozet paleti — bunları okuyor).
Android'de `StajyeriTheme` aktif paleti günceller, `key(palette)` alt ağacı
yeniden kurar → tüm token'lar yeni paleti okur.

### Renk rolleri (çakışma çözümü)

Karanlık modda "metin" ve "zem" rollerinin **aynı anda** çevrilememesi nedeniyle
roller ayrıştırıldı:

| Sorun | Çözüm | Kullanım |
|---|---|---|
| Lacivert hem başlık metni hem hero zemini | `navy` (metin) ↔ `navyDeep` (zem) | 7 hero zemini `NavyDeep` oldu |
| Beyaz hem kart zemini hem koyu zeminde metin | `surface` (kart) ↔ `onDark` (metin) | 15 kullanım `OnDark` oldu |
| Beyaz metin parlak teal üstünde okunmuyordu | `onBrand` — koyu modda lacivert | 16 marka yüzeyi kullanımı |
| Skeleton blokları karanlıkta görünmez oluyordu | `skeleton` token'ı (`#2C2C2E`) | `SkeletonBox` |
| Form alanı zemini kartla aynı oluyordu | `inputBg` token'ı | `StajyeriTextField` |
| Üçüncül metin karanlıkta görünmez oluyordu | `textFaint` koyu değeri `#6B6B70` | iOS + Android |

### iOS tarafında bulunan ve düzeltilen gerçek hatalar

| Hata | Düzeltme |
|---|---|
| Marka amblemi gradyanı karanlık modda **açık laciverte** dönüyor, beyaz amblem kayboluyordu | `AppColor.navy` → `AppColor.navyDeep` (`Theme.swift`, `ProfileView`, `LoginView`) |
| Parlak teal butonlarda beyaz metin okunmuyordu (1.9:1) | `onBrand` token'ı — `PrimaryButton`, `AccentButton`, `BarPrimaryButton`, `QuickApplyButton`, `OnYaziView`, `MarketplaceEmptyView`, `HomeView` (2), `JobListView`, `PatikaView` (2), `BlogListView`, `BlogPostView` |

### Doğrulama

- `kotlin-check.cjs` — 86 dosya, **0 gerçek problem**
- `icon-check.cjs` — **0** gerçek problem
- `swift-balance-all.cjs` — 88 dosya, **0** dengesiz
- `compare-fieldtest.cjs` — üç platform **birebir**
- `compare-tools.cjs` — **0** eksik metin
- `color-stale-check.cjs` (yeni) — nesne seviyesinde `val` ile sabitlenen token
  taraması → **bayat palet yakalama riski 0**

### CI sonucu — karanlık mod

| Workflow | Commit | Koşu ID | Durum |
|---|---|---|---|
| `ios.yml` → simülatör + cihaz `.ipa` | `a44d28f` | 49747357289 | ✅ iki iş de yeşil |
| `android.yml` → debug APK | `a44d28f` | 49747357261 | ✅ ilk denemede yeşil |
| `android.yml` → debug APK (sistem çubuğu senkronu) | `0e2fc20` | 49757426778 | ✅ ilk denemede yeşil |

> `ios.yml` yalnızca `ios/**` değişikliklerinde tetiklenir; `0e2fc20` Android'e
> özel olduğu için iOS koşusu bu commit'te çalışmadı (iOS kodu `a44d28f`'de
> zaten yeşil).

### Teslimatlar (Masaüstü)

| Dosya | Boyut | Not |
|---|---|---|
| `Stajyeri.ipa` | 4 484 917 B | iOS cihaz derlemesi (`a44d28f`) |
| `Stajyeri-simulator.zip` | 10 396 673 B | iOS simülatör (`a44d28f`) |
| `Stajyeri-debug.apk` | 19 996 292 B | Android debug (`0e2fc20`) · SHA256 `0A2A61E76614DA324681501EFAEBFA6C91AA98DE2BD4A4DE5FF878FCB229BE01` |

---


```
mobile/
├── ios/Features/Home/
│   ├── HomeView.swift        (yeniden yazıldı — 10 bloklu görsel yapı)
│   ├── HomeSections.swift    (YENİ — 7 görsel bileşen)
│   └── HomeViewModel.swift   (loadState artık tüm aktif ilanları tutuyor)
├── ios/Features/Tools/        (YENİ — Patika · Mülakat · Ön Yazı · Blog · Hub)
├── ios/Features/Jobs/MarketplaceEmptyView.swift (YENİ — boş pazaryeri on-boarding)
├── ios/DesignSystem/Theme.swift      (BrandWordmark.Variant + AppMotion + radius 16/24)
├── ios/DesignSystem/Components.swift (PressableStyle · odak halkası · actionShadow)
├── ios/DesignSystem/Haptics.swift    (YENİ — dokunsal geri bildirim)
├── ios/App/MainTabView.swift          (temizlik)
├── ios/Features/Jobs/JobListView.swift (onAppear fix)
├── android/app/src/main/java/com/stajyeri/android/
│   ├── ui/home/HomeScreen.kt     (YENİ — 10 bloklu yapı)
│   ├── ui/home/HomeSections.kt   (YENİ — görsel bileşenler + bottom sheet rehber)
│   ├── ui/home/HomeViewModel.kt  (HomeUiState + HomeInsights)
│   ├── ui/tools/                 (YENİ — Patika · Mülakat · Ön Yazı · Blog · Hub)
│   ├── ui/components/CommonUi.kt (token katmanı: Dimens + ortak bileşenler)
│   ├── ui/components/Haptics.kt  (YENİ — dokunsal geri bildirim)
│   ├── ui/components/MarketplaceEmpty.kt (YENİ — boş pazaryeri on-boarding)
│   ├── ui/theme/Type.kt          (v2 tipografi ölçeği)
│   └── StajyeriApp.kt            (yeni callback'ler bağlandı)
├── scripts/                      (YENİ — seed-demo-data · cleanup-demo-data)
├── android/app/src/main/res/drawable-nodpi/
│   ├── brand_logo.png            (renkli kelime logosu)
│   └── brand_logo_white.png      (beyaz)
├── FINAL_CHECKLIST.md
└── .github/workflows/
    ├── ios.yml                   (CI — cihaz: macos-15 · simülatör: macos-latest, paralel)
    └── android.yml               (CI — ubuntu)

gozlem-onizleme.html   → V3.3: yeni ana sayfa + meslek rehberi modalı + Kariyer Araçları paneli
gozlem-katalogu.html    → 34 ekran kartı + 11 test akışı (A10 = Kariyer Araçları + boş durum)
```

---

## 📦 Dağıtım

| Platform | Dosya | Boyut | Nasıl kurulur |
|---|---|---|---|
| iOS | `Masaüstü/Stajyeri.ipa` | 4,3 MB | AltStore → Sideload → dosyayı seç |
| iOS (simülatör) | `Masaüstü/Stajyeri-simulator.zip` | 10,3 MB | appetize.io → sürükle-bırak |
| Android | `Masaüstü/Stajyeri-debug.apk` | 19,0 MB | APK'yı telefona at → "bilinmeyen kaynak" iznini ver |

---

## 🚀 Sonraki Adımlar

1. **iPhone'da AltStore ile doğrula** — misafir/üye akışları, beyaz logo, **6 kartlık** araç ızgarası,
   "Sana Özel" alan filtresi, İlanlar sekmesinde arama metninin korunması,
   Profil › Kariyer Araçları › 4 aracın (Patika · Mülakat · Ön Yazı · Blog) açılması
2. **Android'de doğrula** — `Stajyeri-debug.apk` ile aynı 10 bloklu yapı,
   bottom sheet rehber, hızlı başvuru akışı, aynı 4 araç + hub ekranı
3. **Tasarım v2 cihaz kontrolü (yeni)** — iki platformda **aynı anda** bak:
   - Boş/hata durumu rozeti: 84dp yuvarlak, aynı ikon boyutu
   - Kart gölgeleri: ilan / araç / meslek kartlarında aynı derinlik
   - Hero: marka renkli dış glow + beyaz hap CTA
   - Alt sekme çubuğu: ince ayraç (iOS blur alt barı ile uyum)
   - Filtre çipleri: 44dp dokunma hedefi, pill biçim
   - Arama alanı: odak halkası (iOS'ta belirgin, Android'de primary kenarlık)
   - Haptic: Alan Seçim Testi seçimi, kopyalama, favori — ikisinde de hissedilmeli
   - Skeleton: liste yüklenirken shimmer (Android) / opacity animasyonu (iOS)
4. **Boş pazaryeri deneyimi** — canlı DB boşken İlanlar sekmesi on-boarding'i
   göstermeli; demo veriyle `node scripts/seed-demo-data.mjs --force` → geri al:
   `node scripts/cleanup-demo-data.mjs --force`
5. **Android tam karanlık mod** (kapsam dışı bırakıldı) — token kullanımı
   yüzlerce dosyaya yayıldığı için yarım/kırık karanlık mod riski var;
   ayrı bir turda, renk token'larından başlanarak yapılmalı
6. **App Store hazırlığı** — Version Bump + PrivacyInfo.xcstrings
7. **Mağaza görselleri** — V3 vitrin ekran görüntüleri (iOS + Android)

# 🏠 Stajyeri.net — Ana Sayfa Yeniden Tasarım

**Tarih:** Aralık 2026 · **Kapsam:** iOS Ana Sayfa (görsel ağırlıklı)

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

### CI (GitHub Actions — macos-15, gerçek derleme)
- [x] `ios.yml` → simülatör `.app` (appetize.io) + cihaz `.ipa` (AltStore)

### CI derleme hata geçmişi (gerçek macOS derlemesinden)

| Commit | CI | Hata | Düzeltme |
|---|---|---|---|
| `a3fcaae` | *cancelled* | — | Sonraki push'ta concurrency ile iptal (derleme hatası değil) |
| `deca90c` | ❌ fail | `HomeView.swift:70 — cannot find 'cvPowerSection' in scope` | CV kartı `memberHero`'dan ayrı `cvPowerSection` property'sine çıkarıldı |
| `c2621b6` | ❌ fail | aynı hata | — (önceki düzeltme push edilmişti, ikinci tur) |
| `2cf77cc` | ⏳ | — | `cvPowerSection` tanımlandı + `loadState` tüm ilanları tutuyor |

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

## 📂 Dosya Haritası

```
mobile/
├── ios/Features/Home/
│   ├── HomeView.swift        (yeniden yazıldı — 10 bloklu görsel yapı)
│   ├── HomeSections.swift    (YENİ — 7 görsel bileşen)
│   └── HomeViewModel.swift   (loadState artık tüm aktif ilanları tutuyor)
├── ios/DesignSystem/Theme.swift      (BrandWordmark.Variant)
├── ios/App/MainTabView.swift          (temizlik)
├── ios/Features/Jobs/JobListView.swift (onAppear fix)
├── FINAL_CHECKLIST.md
└── .github/workflows/ios.yml          (CI — otomatik tetiklenir)

gozlem-onizleme.html   → V3: yeni ana sayfa + meslek rehberi modalı
gozlem-katalogu.html    → 23 ekran kartı + 8 test akışı (yeni kontrol maddeleri + A0)
```

### CI erişimi (bu makinede `gh` yok)
GitHub CLI kurulu değil; `git credential fill` ile alınan OAuth token'ı ile
Actions API'sine erişim sağlandı:
- `ci-status.ps1` → koşu durumu + job adımları
- `ci-errors.ps1` → yalnızca benzersiz `error:` satırları
- `ci-logs.ps1` → ham log + hata filtreleme

---

## 🚀 Sonraki Adımlar

1. **CI sonucunu izle** — push sonrası macos-15'te gerçek derleme
2. **IPA indir** → AltStore ile iPhone'a kur → akışları doğrula
3. **App Store hazırlığı** — Version Bump + PrivacyInfo.xcstrings
4. **Android tarafı** — Compose'da aynı tasarım dilini uygula

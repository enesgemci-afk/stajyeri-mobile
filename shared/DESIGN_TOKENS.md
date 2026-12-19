# Stajyeri.net — Tasarım Token'ları

Web, Android ve iOS tek görsel dili paylaşır. Bu dosya **tek doğruluk kaynağıdır**.

## Renkler

| Token | Hex | Kullanım |
|---|---|---|
| `primary` | `#00A8B5` | Ana marka rengi (teal). Butonlar, linkler, aktif durumlar |
| `primaryDark` | `#008F9A` | Primary hover/pressed |
| `primarySoft` | `rgba(0,168,181,0.10)` | Primary arka plan, rozet, seçili chip |
| `primarySoft20` | `rgba(0,168,181,0.20)` | Border/glow |
| `navy` | `#0A1931` | **Başlık metni** (koyu modda aydınlıklar) |
| `navyDeep` | `#0A1931` | **Kalıcı koyu lacivert** — hero zemini, marka gradyanı |
| `onBrand` | `#FFFFFF` | Marka renkli (teal/turuncu) yüzeydeki metin ve ikon |
| `onDark` | `#FFFFFF` | Koyu zeminde (hero, splash) metin |
| `accent` | `#FF6B00` | Turuncu vurgu (CTA, bildirim rozeti, "İlan Ver") |
| `accentSoft` | `rgba(255,107,0,0.15)` | Accent arka plan |
| `accentLight` | `#FF8F3F` | Accent gradient bitişi |
| `bg` | `#F8FAFC` | Sayfa zemini |
| `surface` | `#FFFFFF` | Kart yüzeyi |
| `surfaceElevated` | `#FFFFFF` | İkincil yüzey (kart içi dolgu) |
| `inputBg` | `#F8FAFC` | Form alanı zemini |
| `skeleton` | `#E2E8F0` | Yükleme (skeleton) blok rengi |
| `textStrong` | `#1E293B` | Gövde metni |
| `textMuted` | `#475569` | İkincil metin |
| `textSoft` | `#64748B` | Üçüncül metin |
| `textFaint` | `#94A3B8` | Placeholder, meta |
| `border` | `#E2E8F0` | Varsayılan border |
| `borderSoft` | `#CBD5E1` | Daha belirgin border |
| `success` | `#059669` | Onay, olumlu bildirim (emerald-600) |
| `danger` | `#EF4444` | Hata, reddetme (red-500) |
| `info` | `#0EA5E9` | Bilgi (sky-500) |
| `cyan` | `#00E5FF` | Hero gradient metni |

### Karanlık mod paleti

Karanlık mod **sistem ayarını izler** (iOS ve Android'de aynı davranış).
Koyu değerler iki platformda **birebir** aynıdır:

| Token | Koyu hex | Not |
|---|---|---|
| `primary` | `#2AC5D2` | Koyu zeminde daha parlak teal |
| `primaryDark` | `#00A8B5` | |
| `primarySoft` | `rgba(42,197,210,0.14)` | |
| `primarySoft20` | `rgba(42,197,210,0.24)` | |
| `navy` | `#F2F2F7` | Başlık metni aydınlıklar |
| `navyDeep` | `#0A1931` | Hero zemini **değişmez** |
| `onBrand` | `#0A1931` | Marka yüzeyinde koyu mürekkep (beyaz okunmaz) |
| `onDark` | `#FFFFFF` | |
| `accent` | `#FF8F3F` | |
| `accentSoft` | `rgba(255,143,63,0.14)` | |
| `accentLight` | `#FFA45C` | |
| `bg` | `#000000` | Sayfa zemini |
| `surface` | `#1C1C1E` | Kart yüzeyi |
| `surfaceElevated` | `#2C2C2E` | |
| `inputBg` | `#2C2C2E` | Form alanı zemini |
| `skeleton` | `#2C2C2E` | Skeleton blokları görünür kalır |
| `textStrong` | `#F2F2F7` | |
| `textMuted` | `#EBEBF5` | |
| `textSoft` | `#8E8E93` | |
| `textFaint` | `#6B6B70` | Üçüncül metin — pasif ama okunabilir |
| `border` | `rgba(84,84,88,0.12)` | |
| `borderSoft` | `rgba(84,84,88,0.20)` | |
| `success` | `#30D158` | |
| `danger` | `#FF6961` | |
| `info` | `#409CFF` | |
| `cyan` | `#00E5FF` | Değişmez |

> **Rol ayrımı neden önemli?**
> `navy` ve `surface` gibi token'lar hem *metin* hem *zemin* rolünde
> kullanılıyordu. Karanlık modda ikisi aynı anda "çevrilemez": hero zemini
> koyu kalırken üstündeki metin beyaz kalmalıdır. Bu yüzden roller ayrıştırıldı:
>
> | Sorun | Çözüm |
> |---|---|
> | Lacivert hem başlık metni hem hero zemini | `navy` (metin) ↔ `navyDeep` (zem) |
> | Beyaz hem kart zemini hem koyu zeminde metin | `surface` (kart) ↔ `onDark` (metin) |
> | Beyaz metin parlak teal üstünde okunmuyordu | `onBrand` (koyu modda lacivert) |

## Tipografi

Aile: **Plus Jakarta Sans** (web). Android → `FontFamily.SansSerif` + custom TTF; iOS → `UIFont(name: "Plus JakartaSans")`, fallback `SF Pro`.

| Rol | Boyut | Ağırlık | Renk | Android token | iOS token |
|---|---|---|---|---|---|
| Hero başlık | 34–40 | 800 (black) | `navy` / beyaz | `displayLarge/Medium` | `fontHeroTitle()` |
| Ekran başlığı | 24 | 800 | `navy` | `headlineMedium` | `fontScreenTitle()` (30) |
| Bölüm başlığı | **19** | **600 (semibold)** | `navy` | `titleLarge` + SemiBold | `fontSectionTitle()` |
| Kart başlığı | **16** | 700 | `navy` | `titleSmall` | `fontCardTitle()` |
| Gövde | **14–15** | 500 | `textStrong` | `bodyLarge/Medium` | `fontBody()` |
| Meta / yardımcı | **12.5** | 600 | `textSoft` | `bodySmall` | `fontCaption()` |
| Etiket / rozet | 9–10 | 900, uppercase, +letterSpacing | duruma göre | `labelSmall` | `fontBadge()` |

> **Parite notu:** Bölüm başlığı, kart başlığı, gövde ve meta ölçekleri
> **v2'de iki platformda birebir eşitlendi** (Android sp ≈ iOS pt).

## Radius & Boşluk

| Token | Değer | Android | iOS |
|---|---|---|---|
| `radiusSm` | 8 (buton/chip küçük) | `Dimens.radiusSm` | `AppRadius.sm` |
| `radiusMd` | 12 (input, buton) | `Dimens.radiusMd` | `AppRadius.md` |
| `radiusLg` | 16 (kart) | `Dimens.radiusLg` | `AppRadius.lg` |
| `radiusXl` | 24 (hero kart, modal) | `Dimens.radiusXl` | `AppRadius.xl` |
| `radiusFull` | 999 (rozet, avatar, hap) | `Dimens.radiusFull` | `AppRadius.full` |
| `space4…space40` | 4 · 8 · 12 · 16 · 20 · 24 · 32 · 40 (8pt ızgara) | `Dimens.space*` | `AppSpacing.*` |
| Ekran yatay padding | 16 | `Dimens.screenPadding` | `AppSpacing.lg` |
| Kart iç padding | 16 | `Dimens.cardPadding` | `AppSpacing.lg` |
| Bölüm arası | 24–32 | `Dimens.sectionGap` | `AppSpacing.xl` |
| Chip dokunma hedefi | 44 | `Dimens.chipTouchTarget` | `minHeight: 44` |
| Genel dokunma hedefi | 48 | `Dimens.minTouchTarget` | `minHeight: 48` |

## Yükselti (gölge)

| Token | Değer | Android | iOS |
|---|---|---|---|
| `elevationCard` | kart gölgesi | 2dp | `cardShadow()` — `radius 10, opacity 0.06` |
| `elevationRaised` | yükseltilmiş yüzey / CTA | 6dp | `raisedShadow()` — `radius 16, opacity 0.10` |
| `elevationHero` | hero alan | 10dp | `heroShadow()` — `radius 20, opacity 0.10` |
| Aksiyon gölgesi | marka renkli | `Primary` spot/ambient | `actionShadow()` — `primary.opacity(0.30)` |
| İkon tile gölgesi | ikon renginde | 8dp, `ambient/spot = tint` | `Color(hex:).opacity(0.30), radius 8` |

## Hareket (motion)

| Token | Süre | Kullanım | Android | iOS |
|---|---|---|---|---|
| `fast` | 0.18 sn | basma geri bildirimi | ripple | `PressableStyle` (ölçek 0.97 + opaklık 0.92) |
| `normal` | 0.28 sn | kart/rozet geçişi | — | `AppMotion.normal` |
| `shimmer` | 0.9 sn | skeleton yükleme | `infiniteRepeatable` + `FastOutSlowInEasing` | `SkeletonBlock` opacity animasyonu |

## Bileşen Kalıpları

**Kart** — `surface` zemin, `radiusLg`, 1px `border`, kart gölgesi (`elevationCard`).
**Birincil buton** — `primary` zemin, beyaz metin, `radiusMd`, yükseklik 48, `actionShadow` gölgesi.
**Accent buton** — gradient `accent → accentLight`, beyaz metin, `radiusMd`; pasifken %45 opaklık.
**İkincil buton** — beyaz zemin, `border` border, `textStrong` metin.
**Input** — `#F8FAFC` zemin, `border` border, focus `primary` border + 2px `primarySoft20` ring, `radiusMd`, iç padding yatay 14 / dikey 12.
**Rozet (badge)** — `radiusFull`, 9px uppercase 900, dolgu `primarySoft`/`accentSoft`, ince kenarlık.
**Chip (filtre)** — `radiusFull`, min yükseklik 44, seçili: `primarySoft` zemin + `primary` metin/border; pasif: beyaz + `border`.
**Bottom bar (iOS/Android)** — beyaz zemin, üst 1px `border` ayracı, aktif ikon `primary`, pasif `textFaint`.
**Empty state** — 84px **yuvarlak yumuşak ikon rozeti** (`primarySoft` zemin / `danger.opacity(0.10)` hata durumunda), 32px ikon, başlık + açıklama, opsiyonel birincil buton.
**Skeleton** — `#E2E8F0` bloklar, 12 radius, 900 ms shimmer.

### İlan kartı v2 (öğrenci çekiciliği)

İki platformda **birebir** aynı anatomide — Android `JobCard.kt` · iOS `JobPostCardView.swift`:

| Katman | İçerik | Token |
|---|---|---|
| 1 | logo 48 + başlık (2 satır) + "şirket · şehir/ilçe" + sağda **ücret** pill (yeşil) veya **kontenjan** pill (turuncu, "3 kişi") | `primary` / `success` / `accent` |
| 2 | en fazla **3 etiket**: "Onaylı işletme" (güven) · alan · servis/yemek | `success` / `primarySoft` / `neutral` |
| 3 | **gerçek** "N kişi başvurdu" + "Yeni" (48 saatten yeni) + tarih | `primary` / `accent` / `textFaint` |
| 4 | tek teal eylem — "Hızlı Başvur" | `primary` zemin, `onBrand` metin |

- Sosyal kanıt **gerçek** veridir (`applications` sayımı, API_CONTRACT §4.1.1);
  sabit metin havuzu **yoktur**. Sayı 0 ise satır **gösterilmez**.
- **Kompakt kart** (`JobCompactCard.kt` / `JobCardView.swift`) yalnızca
  "Benzer İlanlar" yatay karuselinde kullanılır.

### Başvuru pipeline şeridi (4 adım)

Android `ApplicationStepper.kt` · iOS `ApplicationStepperView.swift` — yeni eylem **eklemez**:

| Adım | Kaynak | Bitti | Aktif | Olumsuz | Bekliyor |
|---|---|---|---|---|---|
| Başvurdun | `created_at` | teal dolu + ✓ | — | — | — |
| Veli onayı | `guardian_status` | teal dolu + ✓ | teal halka + nokta | kırmızı + ✕ | gri boş |
| İşveren yanıtı | `responded_at` | teal dolu + ✓ | teal halka + nokta | kırmızı + ✕ | gri boş |
| Staj onayı | `status` | teal dolu + ✓ | — | kırmızı + ✕ | gri boş |

Daire 26px · bağlantı çizgisi 2px (`primary` tamamlanan, `border` bekleyen).

### Defter kontrol paneli (Staj Defteri)

Android `JournalControlCard.kt` · iOS `JournalControlCard.swift` — iki platformda
**birebir** aynı sıra ve metinler:

| Katman | İçerik | Token |
|---|---|---|
| 1 | başlık "Defter Kontrolü" + sağda ilerleme açıklaması | `primary` ikon · `textStrong` · `textSoft` |
| 2 | ilerleme halkası 64 (7px) + 3 sayı kutusu: Gün · Saat · Seri | `primary` (hedef varsa) / `success` (yoksa) · `fill2` kutu |
| 3 | durum bandı (bilgi / dikkat / başarı) | `primary` · `accent` (uyarı) · `success` |
| 4 | eksik gün satırları — tarihe dokununca o güne yaz, "İzin" ile çıkar | `fill2` zemin · `border` ayraç · `textStrong` |
| 5 | hedef saat alanı + "okulundan öğren" ipucu | Input token · `textFaint` ipucu |
| 6 | eylemler — "Bu günü yaz" (yalnızca eksikse) · "Haftayı Kopyala" · "Defteri Paylaş" | `primary` birincil · `secondary` iki buton |

- **Durum rengi anlamı:** bilgi = `primary` (teal), dikkat = `accent` (turuncu),
  başarı = `success` (yeşil). Gri yalnızca pasif/ikincil metindir.
- **Eylem sayısı kuralı:** ekranda toplam **3–4** eylem. "Yeni Gün Ekle" alt
  sabit çubuktadır; eksik gün satırındaki "İzin" **bağlamsal** bir satır
  kontrolüdür ve eylem sayısına girmez.
- **Hedef saat yoksa** halka "3/5" yazar (bu hafta N/5 gün); hedef varsa "%42"
  yazar ve altında "90 / 240 saat" gösterilir. Uygulama kanuni süreyi
  **uydurmaz** — hedefi öğrenci okulundan girer.
- Panelin verisi **cihazda** hesaplanır (`shared/JOURNAL_RULES.md`); izin günü
  ve hedef saat **local-first** saklanır.

## Dokunsal Geri Bildirim (haptic)

İki platformda **birebir** aynı eylemler:

| Eylem | iOS | Android |
|---|---|---|
| Seçim değişimi (test seçeneği, filtre) | `Haptics.selection()` | `Haptics.selection(haptic)` |
| Kopyalama (Patika, Ön Yazı) | `Haptics.light()` | `Haptics.light(haptic)` |
| Favoriye ekleme/çıkarma | `Haptics.light()` | `Haptics.light(haptic)` |
| Başarılı gönderim | `Haptics.success()` | `Haptics.success(haptic)` |
| Uyarı | `Haptics.warning()` | `Haptics.warning(haptic)` |

Kaynak: `ios/DesignSystem/Haptics.swift` · `android/.../ui/components/Haptics.kt`

## İkon

Line/stroke ikonlar (Lucide web'de). Android: Material Icons Rounded. iOS: SF Symbols.
Yaygınlar: `Search`, `MapPin`, `Briefcase`, `Heart`, `Bell`, `User`, `Building2`, `GraduationCap`, `FileText`, `ChevronRight`, `Filter`, `Clock`, `Bus`, `Utensils`, `Users`, `Wallet`, `Check`, `X`.

## Ses Dili (UI metinleri)

Türkçe, samimi ama profesyonel. Öğrenciye "sen"; işverenlere seslenen tek satırlık
yönlendirmede ("İşveren misin?") nötr "siz" üslubu.
Örnek: "Doğru Stajı Keşfet", "Staj Bul", "Favorilerim", "Başvurularım", "Aramana devam et".
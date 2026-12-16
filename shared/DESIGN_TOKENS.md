# Stajyeri.net — Tasarım Token'ları

Web, Android ve iOS tek görsel dili paylaşır. Bu dosya **tek doğruluk kaynağıdır**.

## Renkler

| Token | Hex | Kullanım |
|---|---|---|
| `primary` | `#00A8B5` | Ana marka rengi (teal). Butonlar, linkler, aktif durumlar |
| `primaryDark` | `#008F9A` | Primary hover/pressed |
| `primarySoft` | `rgba(0,168,181,0.10)` | Primary arka plan, rozet, seçili chip |
| `primarySoft20` | `rgba(0,168,181,0.20)` | Border/glow |
| `navy` | `#0A1931` | Başlıklar, koyu hero alanı |
| `accent` | `#FF6B00` | Turuncu vurgu (CTA, bildirim rozeti, "İlan Ver") |
| `accentSoft` | `rgba(255,107,0,0.15)` | Accent arka plan |
| `accentLight` | `#FF8F3F` | Accent gradient bitişi |
| `bg` | `#F8FAFC` | Sayfa zemini |
| `surface` | `#FFFFFF` | Kart yüzeyi |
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

Türkçe, samimi ama profesyonel. Öğrenciye "sen", form/işveren alanlarında "siz".
Örnek: "Doğru Stajı Keşfet", "Staj Bul", "Favorilerim", "Başvurularım", "Aramana devam et".
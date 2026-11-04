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

| Rol | Boyut | Ağırlık | Renk |
|---|---|---|---|
| Hero başlık | 34–40 | 800 (black) | `navy` / beyaz |
| Ekran başlığı | 22–24 | 800 | `navy` |
| Bölüm başlığı | 17–18 | 800 | `navy` |
| Kart başlığı | 14–15 | 700 | `navy` |
| Gövde | 13–14 | 500 | `textStrong` |
| Meta / yardımcı | 11–12 | 600 | `textSoft` |
| Etiket / rozet | 9–10 | 900, uppercase, +letterSpacing | duruma göre |

## Radius & Boşluk

| Token | Değer |
|---|---|
| `radiusSm` | 8 (buton/chip küçük) |
| `radiusMd` | 12 (input, buton) |
| `radiusLg` | 16 (kart) |
| `radiusXl` | 24 (hero kart, modal) |
| `radiusFull` | 999 (rozet, avatar) |
| Ekran yatay padding | 16 |
| Kart iç padding | 16–20 |
| Bölüm arası | 24–32 |

## Gölge

- Kart: `0 4px 20px rgba(10,25,49,0.06)` (Android: elevation 2dp; iOS: `radius 10, opacity 0.06`)
- Hero/CTA: `0 10px 40px rgba(10,25,49,0.10)`
- Accent buton: `0 8px 24px rgba(255,107,0,0.25)`

## Bileşen Kalıpları

**Kart** — `surface` zemin, `radiusLg`, 1px `border`, kart gölgesi.
**Birincil buton** — `primary` zemin, beyaz metin, `radiusMd`, yükseklik 48.
**Accent buton** — gradient `accent → accentLight`, beyaz metin, `radiusMd`.
**İkincil buton** — beyaz zemin, `border` border, `textStrong` metin.
**Input** — `#F8FAFC` zemin, `border` border, focus `primary` border + 2px `primarySoft20` ring, `radiusMd`, iç padding yatay 14 / dikey 12.
**Rozet (badge)** — `radiusFull`, 9px uppercase 900, dolgu `primarySoft`/`accentSoft`.
**Chip (filtre)** — `radiusFull`, seçili: `primarySoft` zemin + `primary` metin/border; pasif: beyaz + `border`.
**Bottom bar (iOS/Android)** — beyaz zemin, üst 1px `border`, aktif ikon `primary`, pasif `textFaint`.
**Empty state** — ortalanmış ikon (48), `textSoft` açıklama, opsiyonel birincil buton.
**Skeleton** — `#E2E8F0` bloklar, 12 radius, hafif shimmer.

## İkon

Line/stroke ikonlar (Lucide web'de). Android: Material Icons Rounded. iOS: SF Symbols.
Yaygınlar: `Search`, `MapPin`, `Briefcase`, `Heart`, `Bell`, `User`, `Building2`, `GraduationCap`, `FileText`, `ChevronRight`, `Filter`, `Clock`, `Bus`, `Utensils`, `Users`, `Wallet`, `Check`, `X`.

## Ses Dili (UI metinleri)

Türkçe, samimi ama profesyonel. Öğrenciye "sen", form/işveren alanlarında "siz".
Örnek: "Doğru Stajı Keşfet", "Staj Bul", "Favorilerim", "Başvurularım", "Aramana devam et".
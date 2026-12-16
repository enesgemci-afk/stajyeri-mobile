package com.stajyeri.android.ui.theme

import androidx.compose.ui.graphics.Color

/**
 * Stajyeri renk paleti — açık ve koyu varyant.
 *
 * Karanlık değerler iOS `AppColor` ile **birebir** aynıdır
 * (bkz. `shared/DESIGN_TOKENS.md` → "Karanlık mod paleti").
 *
 * RENK ROLLERİ (karanlık modda karışmasın diye ayrıştırıldı)
 *  - `navy`    → başlık / hero **metni**. Koyu modda aydınlıklar (#F2F2F7).
 *  - `navyDeep`→ kalıcı koyu lacivert: hero **zemi** ve marka yüzeyi üstü mürekkep.
 *  - `onBrand` → marka renkli (teal / turuncu) yüzeylerdeki metin ve ikon.
 *
 * `Surface` token'ı hem kart zemini hem de "koyu zemin üstü metin" olarak
 * kullanıldığı için bu iki rol ayrıldı: kart zemini = `Surface`,
 * koyu zemin üstü metin = `OnDark`.
 */
data class StajyeriPalette(
    // Marka
    val primary: Color,
    val primaryDark: Color,
    val primarySoft: Color,
    val primarySoft20: Color,
    /** Başlık metni (koyu modda aydınlıklar). */
    val navy: Color,
    /** Kalıcı koyu lacivert — hero zemini ve marka üstü mürekkep. */
    val navyDeep: Color,
    /** Marka renkli yüzeylerdeki metin/ikon. */
    val onBrand: Color,
    /** Koyu zeminlerdeki metin (hero, splash, turuncu/teal buton). */
    val onDark: Color,
    // Vurgu
    val accent: Color,
    val accentSoft: Color,
    val accentLight: Color,
    // Zemin & yüzey
    val bg: Color,
    val surface: Color,
    val surfaceElevated: Color,
    /** Form alanı zemini. */
    val inputBg: Color,
    /** Yükleme (skeleton) blok rengi. */
    val skeleton: Color,
    // Metin
    val textStrong: Color,
    val textMuted: Color,
    val textSoft: Color,
    val textFaint: Color,
    // Ayraç
    val border: Color,
    val borderSoft: Color,
    // Durum
    val success: Color,
    val successSoft: Color,
    val danger: Color,
    val dangerSoft: Color,
    val info: Color,
    val infoSoft: Color,
    /** Hero gradient metni — her iki modda da aynı. */
    val cyan: Color,
)

/** Açık palet (varsayılan). */
val LightPalette = StajyeriPalette(
    primary = Color(0xFF00A8B5),
    primaryDark = Color(0xFF008F9A),
    primarySoft = Color(0x1A00A8B5), // rgba(0,168,181,0.10)
    primarySoft20 = Color(0x3300A8B5), // rgba(0,168,181,0.20)
    navy = Color(0xFF0A1931),
    navyDeep = Color(0xFF0A1931),
    onBrand = Color(0xFFFFFFFF),
    onDark = Color(0xFFFFFFFF),
    accent = Color(0xFFFF6B00),
    accentSoft = Color(0x26FF6B00), // rgba(255,107,0,0.15)
    accentLight = Color(0xFFFF8F3F),
    bg = Color(0xFFF8FAFC),
    surface = Color(0xFFFFFFFF),
    surfaceElevated = Color(0xFFFFFFFF),
    inputBg = Color(0xFFF8FAFC),
    skeleton = Color(0xFFE2E8F0),
    textStrong = Color(0xFF1E293B),
    textMuted = Color(0xFF475569),
    textSoft = Color(0xFF64748B),
    textFaint = Color(0xFF94A3B8),
    border = Color(0xFFE2E8F0),
    borderSoft = Color(0xFFCBD5E1),
    success = Color(0xFF059669),
    successSoft = Color(0x1A059669),
    danger = Color(0xFFEF4444),
    dangerSoft = Color(0x1AEF4444),
    info = Color(0xFF0EA5E9),
    infoSoft = Color(0x1A0EA5E9),
    cyan = Color(0xFF00E5FF),
)

/** Koyu palet — iOS `AppColor` koyu değerleriyle birebir. */
val DarkPalette = StajyeriPalette(
    primary = Color(0xFF2AC5D2),
    primaryDark = Color(0xFF00A8B5),
    primarySoft = Color(0x242AC5D2), // rgba(42,197,210,0.14)
    primarySoft20 = Color(0x3D2AC5D2), // rgba(42,197,210,0.24)
    navy = Color(0xFFF2F2F7),
    navyDeep = Color(0xFF0A1931),
    onBrand = Color(0xFF0A1931),
    onDark = Color(0xFFFFFFFF),
    accent = Color(0xFFFF8F3F),
    accentSoft = Color(0x24FF8F3F), // rgba(255,143,63,0.14)
    accentLight = Color(0xFFFFA45C),
    bg = Color(0xFF000000),
    surface = Color(0xFF1C1C1E),
    surfaceElevated = Color(0xFF2C2C2E),
    inputBg = Color(0xFF2C2C2E),
    skeleton = Color(0xFF2C2C2E),
    textStrong = Color(0xFFF2F2F7),
    textMuted = Color(0xFFEBEBF5),
    textSoft = Color(0xFF8E8E93),
    textFaint = Color(0xFF6B6B70),
    border = Color(0x1F545458), // rgba(84,84,88,0.12)
    borderSoft = Color(0x33545458), // rgba(84,84,88,0.20)
    success = Color(0xFF30D158),
    successSoft = Color(0x2430D158),
    danger = Color(0xFFFF6961),
    dangerSoft = Color(0x24FF6961),
    info = Color(0xFF409CFF),
    infoSoft = Color(0x24409CFF),
    cyan = Color(0xFF00E5FF),
)

/**
 * Aktif palet.
 *
 * Token'lar (aşağıdaki `val`ler) düz değer olarak tanımlanır ve 700+ kullanım
 * noktasından **composable olmayan** yardımcılar (logo rengi çözümleyici,
 * rozet paleti vb.) tarafından da okunur. Bu yüzden token'lar bir
 * `CompositionLocal` üzerinden değil, bu taşıyıcı üzerinden çözülür.
 *
 * `StajyeriTheme` paleti günceller ve `key(palette)` ile alt ağacı yeniden
 * kurar — böylece tüm token'lar yeni paleti okur.
 */
object StajyeriColors {
    var palette: StajyeriPalette = LightPalette
        internal set
}

// ---------------------------------------------------------------------------
// Token'lar — DESIGN_TOKENS.md ile birebir (renk adı ↔ değer).
// ---------------------------------------------------------------------------

val Primary: Color get() = StajyeriColors.palette.primary
val PrimaryDark: Color get() = StajyeriColors.palette.primaryDark
val PrimarySoft: Color get() = StajyeriColors.palette.primarySoft
val PrimarySoft20: Color get() = StajyeriColors.palette.primarySoft20

/** Başlık metni — koyu modda aydınlıklar. */
val Navy: Color get() = StajyeriColors.palette.navy

/** Kalıcı koyu lacivert — hero zemini ve marka yüzeyi üstü mürekkep. */
val NavyDeep: Color get() = StajyeriColors.palette.navyDeep

/** Marka renkli (teal/turuncu) yüzeylerdeki metin ve ikon. */
val OnBrand: Color get() = StajyeriColors.palette.onBrand

/** Koyu zeminlerdeki metin (hero, splash, marka butonları). */
val OnDark: Color get() = StajyeriColors.palette.onDark

val Accent: Color get() = StajyeriColors.palette.accent
val AccentSoft: Color get() = StajyeriColors.palette.accentSoft
val AccentLight: Color get() = StajyeriColors.palette.accentLight

val Bg: Color get() = StajyeriColors.palette.bg
val Surface: Color get() = StajyeriColors.palette.surface
val SurfaceElevated: Color get() = StajyeriColors.palette.surfaceElevated
val InputBg: Color get() = StajyeriColors.palette.inputBg
val Skeleton: Color get() = StajyeriColors.palette.skeleton

val TextStrong: Color get() = StajyeriColors.palette.textStrong
val TextMuted: Color get() = StajyeriColors.palette.textMuted
val TextSoft: Color get() = StajyeriColors.palette.textSoft
val TextFaint: Color get() = StajyeriColors.palette.textFaint

val Border: Color get() = StajyeriColors.palette.border
val BorderSoft: Color get() = StajyeriColors.palette.borderSoft

val Success: Color get() = StajyeriColors.palette.success
val SuccessSoft: Color get() = StajyeriColors.palette.successSoft
val Danger: Color get() = StajyeriColors.palette.danger
val DangerSoft: Color get() = StajyeriColors.palette.dangerSoft
val Info: Color get() = StajyeriColors.palette.info
val InfoSoft: Color get() = StajyeriColors.palette.infoSoft

val Cyan: Color get() = StajyeriColors.palette.cyan

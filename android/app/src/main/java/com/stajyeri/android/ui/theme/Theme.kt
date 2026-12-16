package com.stajyeri.android.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.key
import androidx.compose.runtime.staticCompositionLocalOf

/**
 * Aktif palet — `StajyeriTheme` tarafından sağlanır.
 *
 * Token'lar düz `val` olduğu için (composable olmayan yardımcılar da okur)
 * asıl kaynak `StajyeriColors.palette`'tir; bu `CompositionLocal` ise
 * palete duyarlı yeni bileşenler için erişim noktasıdır.
 */
val LocalStajyeriPalette = staticCompositionLocalOf { StajyeriColors.palette }

private fun lightScheme(p: StajyeriPalette) = lightColorScheme(
    primary = p.primary,
    onPrimary = p.onBrand,
    primaryContainer = p.primarySoft,
    onPrimaryContainer = p.primaryDark,
    secondary = p.accent,
    onSecondary = p.onBrand,
    secondaryContainer = p.accentSoft,
    onSecondaryContainer = p.accent,
    background = p.bg,
    onBackground = p.textStrong,
    surface = p.surface,
    onSurface = p.textStrong,
    surfaceVariant = p.surfaceElevated,
    onSurfaceVariant = p.textMuted,
    outline = p.border,
    outlineVariant = p.borderSoft,
    error = p.danger,
    onError = p.onDark,
    errorContainer = p.dangerSoft,
    onErrorContainer = p.danger,
)

private fun darkScheme(p: StajyeriPalette) = darkColorScheme(
    primary = p.primary,
    onPrimary = p.onBrand,
    primaryContainer = p.primarySoft,
    onPrimaryContainer = p.primary,
    secondary = p.accent,
    onSecondary = p.onBrand,
    secondaryContainer = p.accentSoft,
    onSecondaryContainer = p.accent,
    background = p.bg,
    onBackground = p.textStrong,
    surface = p.surface,
    onSurface = p.textStrong,
    surfaceVariant = p.surfaceElevated,
    onSurfaceVariant = p.textMuted,
    outline = p.border,
    outlineVariant = p.borderSoft,
    error = p.danger,
    onError = p.onDark,
    errorContainer = p.dangerSoft,
    onErrorContainer = p.danger,
)

/**
 * DESIGN_TOKENS.md — uygulama teması.
 *
 * Karanlık mod **sistem ayarını izler** (iOS ile aynı davranış) ve iki
 * platformun koyu paleti birebir aynıdır.
 *
 * Palet değiştiğinde alt ağaç `key(palette)` ile yeniden kurulur; böylece
 * token'ların okuduğu düz değerler de anında güncellenir.
 */
@Composable
fun StajyeriTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit,
) {
    val palette = if (darkTheme) DarkPalette else LightPalette
    StajyeriColors.palette = palette
    CompositionLocalProvider(LocalStajyeriPalette provides palette) {
        key(palette) {
            MaterialTheme(
                colorScheme = if (darkTheme) darkScheme(palette) else lightScheme(palette),
                typography = AppTypography,
                content = content,
            )
        }
    }
}

package com.stajyeri.android.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable

private val StajyeriColorScheme = lightColorScheme(
    primary = Primary,
    onPrimary = Surface,
    primaryContainer = PrimarySoft,
    onPrimaryContainer = PrimaryDark,
    secondary = Accent,
    onSecondary = Surface,
    secondaryContainer = AccentSoft,
    onSecondaryContainer = Accent,
    background = Bg,
    onBackground = TextStrong,
    surface = Surface,
    onSurface = TextStrong,
    surfaceVariant = Bg,
    onSurfaceVariant = TextMuted,
    outline = Border,
    outlineVariant = BorderSoft,
    error = Danger,
    onError = Surface,
    errorContainer = DangerSoft,
    onErrorContainer = Danger,
)

/**
 * DESIGN_TOKENS.md — uygulama teması (aydınlık).
 * Marka dili web ile aynı; renkler ui/theme/Color.kt içinde tanımlıdır.
 */
@Composable
fun StajyeriTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = StajyeriColorScheme,
        typography = AppTypography,
        content = content,
    )
}
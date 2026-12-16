package com.stajyeri.android

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.runtime.SideEffect
import androidx.core.view.WindowCompat
import com.stajyeri.android.ui.theme.StajyeriTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            val darkTheme = isSystemInDarkTheme()

            // Sistem çubuğu ikonları koyu temada açık renkte olmalı.
            // enableEdgeToEdge() yalnızca aktivite oluşturulurken uygular;
            // burada tema ile birlikte güncelleniyor.
            SideEffect {
                WindowCompat.getInsetsController(window, window.decorView).apply {
                    isAppearanceLightStatusBars = !darkTheme
                    isAppearanceLightNavigationBars = !darkTheme
                }
            }

            StajyeriTheme(darkTheme = darkTheme) {
                StajyeriApp()
            }
        }
    }
}

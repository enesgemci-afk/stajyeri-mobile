package com.stajyeri.android.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ArrowBack
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.Favorite
import androidx.compose.material.icons.rounded.FavoriteBorder
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.TopAppBarDefaults
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.OnBrand
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextFaint

/**
 * Ekran üst barı. Kenar boşlukları dış Scaffold tarafından sağlandığı için
 * `windowInsets = 0` kullanılır (çift statusBar dolgusu önlenir).
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun StajyeriTopBar(
    title: String,
    onBack: (() -> Unit)? = null,
    actions: @Composable () -> Unit = {},
) {
    TopAppBar(
        title = {
            Text(
                text = title,
                style = MaterialTheme.typography.titleMedium,
                color = Navy,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
        },
        navigationIcon = {
            if (onBack != null) {
                IconButton(onClick = onBack, modifier = Modifier.size(48.dp)) {
                    Icon(
                        Icons.Rounded.ArrowBack,
                        contentDescription = "Geri dön",
                        tint = Navy,
                    )
                }
            }
        },
        actions = { actions() },
        colors = TopAppBarDefaults.topAppBarColors(
            containerColor = Surface,
            titleContentColor = Navy,
            navigationIconContentColor = Navy,
            actionIconContentColor = Navy,
        ),
        windowInsets = WindowInsets(0, 0, 0, 0),
    )
}

data class BottomTab(
    val route: String,
    val label: String,
    val icon: ImageVector,
    val selectedIcon: ImageVector,
)

val bottomTabs: List<BottomTab> = listOf(
    BottomTab("home", "Anasayfa", Icons.Rounded.Home, Icons.Rounded.Home),
    BottomTab("jobs", "Keşfet", Icons.Rounded.Search, Icons.Rounded.Search),
    BottomTab("favorites", "Favorilerim", Icons.Rounded.FavoriteBorder, Icons.Rounded.Favorite),
    BottomTab("applications", "Başvurularım", Icons.Rounded.Description, Icons.Rounded.Description),
    BottomTab("profile", "Profil", Icons.Rounded.Person, Icons.Rounded.Person),
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun StajyeriBottomBar(
    currentRoute: String?,
    onTabSelected: (String) -> Unit,
) {
    Column {
        // İnce üst ayraç — iOS tab bar gölgesiyle aynı ayrım (yer sabitliği)
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(1.dp)
                .background(Border),
        )
        NavigationBar(
            containerColor = Surface,
            tonalElevation = 0.dp,
        ) {
            bottomTabs.forEach { tab ->
                val selected = currentRoute == tab.route
                NavigationBarItem(
                    selected = selected,
                    onClick = { onTabSelected(tab.route) },
                    icon = {
                        Icon(
                            imageVector = if (selected) tab.selectedIcon else tab.icon,
                            contentDescription = tab.label,
                            modifier = Modifier.size(24.dp),
                        )
                    },
                    label = {
                        Text(
                            text = tab.label,
                            style = MaterialTheme.typography.labelMedium,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                        )
                    },
                    colors = NavigationBarItemDefaults.colors(
                        selectedIconColor = Primary,
                        selectedTextColor = Primary,
                        unselectedIconColor = TextFaint,
                        unselectedTextColor = TextFaint,
                        indicatorColor = PrimarySoft,
                    ),
                )
            }
        }
    }
}

/** Bildirim rozeti (okunmamış sayısı). */
@Composable
fun CountBadge(count: Int, modifier: Modifier = Modifier) {
    if (count <= 0) return
    Box(
        modifier = modifier
            .size(18.dp)
            .background(Accent, CircleShape),
        contentAlignment = Alignment.Center,
    ) {
        Text(
            text = if (count > 9) "9+" else count.toString(),
            color = OnBrand,
            style = MaterialTheme.typography.labelSmall,
        )
    }
}
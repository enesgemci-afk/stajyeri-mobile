package com.stajyeri.android.ui.home

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ArrowForward
import androidx.compose.material.icons.rounded.CalendarMonth
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.Flag
import androidx.compose.material.icons.rounded.GridView
import androidx.compose.material.icons.rounded.ListAlt
import androidx.compose.material.icons.rounded.Map
import androidx.compose.material.icons.rounded.Notifications
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.Wallet
import androidx.compose.material.icons.rounded.Work
import androidx.compose.material.icons.rounded.WorkspacePremium
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.R
import com.stajyeri.android.core.Brand
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.CompanyLogo
import com.stajyeri.android.ui.components.CountBadge
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.MarketplaceEmptyState
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.SkeletonBox
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.OnBrand
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.Surface as SurfaceColor
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

// ============================================================
//  Ana Sayfa — görsel vitrin (iOS HomeView.swift ile birebir)
//
//  GÖRSEL YAPI (App Store referanslarından süzülen kalıplar):
//    a) Üst alan: marka + Giriş (misafir) / avatar + zil (üye)
//    b) HERO — gradient vitrin kartı + tek birincil eylem + güven rozetleri
//    c) Arama — TEK alan; dokununca İlanlar sekmesine gider
//    d) İstatistik şeridi (misafir) / CV gücü (üye)
//    e) MESLEK ALANLARI karuseli — yatay sürüklenen görsel kartlar
//    f) Öne Çıkan İlanlar (üye: "Sana Özel")
//    g) NASIL ÇALIŞIR? — 4+1 görsel adım akışı
//    h) KARIYER ARAÇLARI — renkli ikonlu 2 sütunlu ızgara
//    i) MESEM rehberi — açılır içerik kartı
//
//  AKSIYON KURALI: Ayrı eylem TÜRLERİ 4 tanedir —
//    1) Keşfet (hero + arama + karusel → İlanlar)
//    2) İlan aç (featured satır → detay)
//    3) Hızlı Başvur (satır içi buton)
//    4) Araç seç (kareler)
//  Karusel kartları "keşfet" eyleminin filtre varyantıdır — ayrı eylem sayılmaz.
// ============================================================

/** Sosyal kanıt metinleri (sabit, deterministik — iOS ile aynı). */
private val socialProofPool = listOf(
    "Son 2 saatte 8 başvuru",
    "Son 5 saatte 12 başvuru",
    "Bugün 6 başvuru",
    "Son 24 saatte 15 başvuru",
)

private fun socialProofAt(index: Int): String =
    socialProofPool[Math.abs(index) % socialProofPool.size]

@Composable
fun HomeScreen(
    onOpenJob: (String) -> Unit,
    onOpenJobs: (String) -> Unit,
    onOpenNotifications: () -> Unit,
    onOpenWageCalculator: () -> Unit,
    onOpenFieldTest: () -> Unit,
    onOpenCv: () -> Unit,
    onOpenPatika: () -> Unit,
    onOpenToolsHub: () -> Unit,
    onOpenInterview: () -> Unit = {},
    onOpenProfile: () -> Unit,
    onRequireLogin: () -> Unit,
    onQuickApply: (String) -> Unit,
) {
    val container = rememberAppContainer()
    val viewModel: HomeViewModel = viewModel(
        factory = viewModelFactory { initializer { HomeViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()
    val insights by viewModel.insights.collectAsState()

    // Okunmamış bildirim sayısı CANLI: repository singleton'ı üzerindeki ortak
    // akıştan okunur. Bildirimler ekranında okunan bildirim anında rozeti günceller
    // → ana sayfaya geri dönüldüğünde bayat sayı kalmaz (iOS session.unreadNotificationCount).
    val unreadNotifications by container.notificationRepository.unreadCount.collectAsState()

    var showProfessionGuide by remember { mutableStateOf(false) }

    // Oturum senkron okunur: ağ hatasında da doğru mod gösterilir.
    val isGuest = !container.sessionManager.isLoggedIn

    // Alan adı → aktif ilan sayısı (istemci tarafında hesaplanır).
    val fieldCounts: Map<String, Int> = remember(state) {
        val jobs = (state as? HomeUiState.Success)?.jobs ?: emptyList()
        jobs.mapNotNull { it.fieldName?.takeIf { f -> f.isNotBlank() } }
            .groupingBy { it }
            .eachCount()
    }

    // "Sana Özel" listesi — üye ise yalnızca kendi alanının ilanları.
    val personalJobs = remember(state, insights) {
        val jobs = (state as? HomeUiState.Success)?.jobs ?: emptyList()
        val field = insights.studentField
        if (isGuest || field == null) jobs else jobs.filter { it.fieldName == field }
    }

    // LazyColumn anahtarı çakışması (crash) riskine karşı: id'si boş olan
    // ilanlar atlanır (detay sayfasına zaten gidilemez), kalanlar tekillestirilir.
    val visibleJobs = remember(personalJobs) {
        personalJobs.filter { it.id.isNotBlank() }.distinctBy { it.id }
    }

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            HomeTopBar(
                isGuest = isGuest,
                fullName = insights.fullName,
                unreadCount = unreadNotifications,
                onLogin = onRequireLogin,
                onOpenProfile = onOpenProfile,
                onOpenNotifications = onOpenNotifications,
            )
        },
    ) { padding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding),
            contentPadding = PaddingValues(
                start = 16.dp,
                end = 16.dp,
                top = 12.dp,
                bottom = 28.dp,
            ),
            verticalArrangement = Arrangement.spacedBy(20.dp),
        ) {
            // ---------- b) HERO ----------
            item {
                if (isGuest) {
                    HomeHeroBanner(
                        eyebrow = Brand.TAGLINE,
                        title = "Geleceğin mesleğini\nsahada öğren",
                        subtitle = "Onaylı işletmelerde staj yap, mesleğini öğren, ücretini al. " +
                            "3308 sayılı Kanun güvencesiyle.",
                        primaryTitle = "İlanları Keşfet",
                        primaryIcon = Icons.Rounded.Work,
                        onPrimary = { onOpenJobs("") },
                        highlights = listOf(
                            "41 meslek alanı",
                            "Onaylı işletmeler",
                            "Ücretsiz araçlar",
                        ),
                    )
                } else {
                    MemberHero(
                        greeting = greeting(insights.fullName),
                        headline = memberHeadline(insights.studentField),
                        newJobsLine = newJobsLine(insights.studentField, insights.matchingNewCount),
                    )
                }
            }

            // ---------- c) Arama (tek alan → İlanlar sekmesi) ----------
            item {
                SearchEntry(onClick = { onOpenJobs("") })
            }

            // ---------- d) İstatistik şeridi (misafir) / CV gücü (üye) ----------
            item {
                if (isGuest) {
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        HomeStatCard(
                            symbol = Icons.Rounded.GridView,
                            value = "41",
                            label = "Meslek\nalanı",
                            tint = Primary,
                            modifier = Modifier.weight(1f),
                        )
                        HomeStatCard(
                            symbol = Icons.Rounded.Wallet,
                            value = "%30–50",
                            label = "Garantili\nöğrenci ücreti",
                            tint = Color(0xFF34C759),
                            modifier = Modifier.weight(1f),
                        )
                        HomeStatCard(
                            symbol = Icons.Rounded.CalendarMonth,
                            value = "4+1",
                            label = "İşletme +\nokul modeli",
                            tint = Accent,
                            modifier = Modifier.weight(1f),
                        )
                    }
                } else {
                    CvPowerCard(
                        progress = insights.cvProgress,
                        hint = insights.cvHint,
                        // iOS ile aynı: CV gücü kartı Profil sekmesini açar
                        // (Profil ekranında "CV Oluştur" kartı bulunur).
                        onClick = onOpenProfile,
                    )
                }
            }

            // ---------- e) MESLEK ALANLARI karuseli ----------
            item {
                ProfessionCarousel(
                    title = "Meslek Alanları",
                    subtitle = if (isGuest) {
                        "İlgini çeken alana dokun, o alandaki ilanları gör"
                    } else {
                        "Senin alanın vurgulu — diğerlerini de keşfet"
                    },
                    categories = featuredProfessionCategories,
                    counts = fieldCounts,
                    selectedField = insights.studentField,
                    actionTitle = "Tümü",
                    onShowAll = { showProfessionGuide = true },
                    onSelect = { category -> onOpenJobs(category.query) },
                )
            }

            // ---------- f) Öne Çıkan İlanlar (üye: Sana Özel) ----------
            item {
                SectionTitleRow(
                    title = if (isGuest) "Öne Çıkan İlanlar" else "Sana Özel",
                    actionTitle = "Tümü",
                    onAction = { onOpenJobs("") },
                )
            }

            when (val current = state) {
                is HomeUiState.Loading -> {
                    items(2) { SkeletonBox() }
                }

                is HomeUiState.Error -> {
                    item {
                        ErrorState(
                            message = current.message,
                            onRetry = { viewModel.load() },
                        )
                    }
                }

                is HomeUiState.Success -> {
                    if (current.jobs.isEmpty()) {
                        // Pazaryeri tamamen boş — on-boarding boş durumu.
                        item {
                            MarketplaceEmptyState(
                                onOpenFieldTest = onOpenFieldTest,
                                onOpenCv = onOpenCv,
                                onOpenToolsHub = onOpenToolsHub,
                                onOpenPatika = onOpenPatika,
                                onOpenInterview = onOpenInterview,
                            )
                        }
                    } else if (visibleJobs.isEmpty()) {
                        // Üyenin alanında henüz ilan yok — dürüst boş durum + çıkış yolu.
                        item {
                            EmptyState(
                                icon = Icons.Rounded.Search,
                                title = "${insights.studentField ?: "Senin alanında"} ilanı yok",
                                description = "Şu an senin alanında açık staj ilanı bulunmuyor. " +
                                    "Tüm ilanlara göz atabilirsin.",
                                actionText = "Tüm İlanları Gör",
                                onAction = { onOpenJobs("") },
                            )
                        }
                    } else {
                        itemsIndexed(
                            items = visibleJobs.take(3),
                            key = { _, job -> job.id },
                        ) { index, job ->
                            FeaturedJobCard(
                                job = job,
                                socialProof = socialProofAt(index),
                                onClick = { onOpenJob(job.id) },
                                onQuickApply = {
                                    if (isGuest) onRequireLogin() else onQuickApply(job.id)
                                },
                            )
                        }
                    }
                }
            }

            // ---------- g) NASIL ÇALIŞIR? (4+1 adım akışı) ----------
            item { HowItWorksCard() }

            // ---------- h) KARIYER ARAÇLARI ----------
            item {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Text(
                            text = "Kariyer Araçları",
                            style = MaterialTheme.typography.titleMedium,
                            color = Navy,
                        )
                        Text(
                            text = "Giriş yapmana gerek yok — hemen dene.",
                            style = MaterialTheme.typography.bodySmall,
                            color = TextSoft,
                        )
                    }

                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        ToolTileCard(
                            symbol = Icons.Rounded.Wallet,
                            title = "Staj Ücretleri",
                            subtitle = "3308 haklarını hesapla",
                            tint = Color(0xFF34C759),
                            onClick = onOpenWageCalculator,
                            modifier = Modifier.weight(1f),
                        )
                        ToolTileCard(
                            symbol = Icons.Rounded.ListAlt,
                            title = "Alan Seçim Testi",
                            subtitle = "6 soruda sana uygun alanı keşfet",
                            tint = Color(0xFFAF52DE),
                            onClick = onOpenFieldTest,
                            modifier = Modifier.weight(1f),
                        )
                    }

                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        ToolTileCard(
                            symbol = Icons.Rounded.Description,
                            title = "CV Oluştur",
                            subtitle = "Dakikalar içinde stajyer CV'si",
                            tint = Primary,
                            isLocked = isGuest,
                            onClick = { if (isGuest) onRequireLogin() else onOpenCv() },
                            modifier = Modifier.weight(1f),
                        )
                        ToolTileCard(
                            symbol = Icons.Rounded.Map,
                            title = "Meslek Rehberi",
                            subtitle = "41 meslek alanını keşfet",
                            tint = Accent,
                            onClick = { showProfessionGuide = true },
                            modifier = Modifier.weight(1f),
                        )
                    }

                    // Mobil–web eşitliği: web'deki 4 yeni araç artık mobilde de.
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        ToolTileCard(
                            symbol = Icons.Rounded.Flag,
                            title = "Staj Patikası",
                            subtitle = "Çıraktan ustaya yol haritan",
                            tint = Color(0xFF007AFF),
                            onClick = onOpenPatika,
                            modifier = Modifier.weight(1f),
                        )
                        ToolTileCard(
                            symbol = Icons.Rounded.WorkspacePremium,
                            title = "Kariyer Araçları",
                            subtitle = "Patika, mülakat, ön yazı, blog",
                            tint = Color(0xFF5856D6),
                            onClick = onOpenToolsHub,
                            modifier = Modifier.weight(1f),
                        )
                    }

                    Text(
                        text = "4904 sayılı kanun gereğince öğrencilerden iş bulma karşılığında ücret " +
                            "alınmaz — tüm araçlar ücretsizdir.",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextFaint,
                        modifier = Modifier.fillMaxWidth(),
                    )
                }
            }

            // ---------- i) MESEM rehberi ----------
            item {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text(
                        text = "MESEM NEDİR?",
                        style = MaterialTheme.typography.labelSmall.copy(letterSpacing = 1.sp),
                        color = TextSoft,
                    )
                    MesemGuideCard()
                }
            }
        }
    }

    // Meslek rehberi sheet'i (iOS'taki sheet'in Android karşılığı).
    if (showProfessionGuide) {
        ProfessionGuideSheet(
            counts = fieldCounts,
            onDismiss = { showProfessionGuide = false },
            onSelect = { field ->
                showProfessionGuide = false
                onOpenJobs(field)
            },
        )
    }
}

// ============================================================
//  Üst alan
// ============================================================

/**
 * Misafir: gerçek marka logosu + giriş daveti.
 * Üye: avatar (profil) + bildirim zili (rozetli).
 */
@Composable
private fun HomeTopBar(
    isGuest: Boolean,
    fullName: String?,
    unreadCount: Int,
    onLogin: () -> Unit,
    onOpenProfile: () -> Unit,
    onOpenNotifications: () -> Unit,
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .background(Bg)
            .padding(horizontal = 16.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (isGuest) {
            Image(
                painter = painterResource(R.drawable.brand_logo),
                contentDescription = "Stajyeri.net",
                modifier = Modifier.height(20.dp),
            )
            Spacer(Modifier.weight(1f))
            Text(
                text = "Giriş Yap",
                style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.SemiBold),
                color = OnBrand,
                modifier = Modifier
                    .clip(RoundedCornerShape(50))
                    .background(Primary)
                    .clickable { onLogin() }
                    .padding(horizontal = 18.dp, vertical = 9.dp),
            )
        } else {
            Box(
                modifier = Modifier
                    .size(42.dp)
                    .clip(RoundedCornerShape(12.dp))
                    .clickable { onOpenProfile() },
            ) {
                CompanyLogo(
                    logoUrl = null,
                    logoColor = null,
                    companyName = fullName,
                    size = 42,
                )
            }
            Spacer(Modifier.weight(1f))
            Box {
                IconButton(
                    onClick = onOpenNotifications,
                    modifier = Modifier.size(48.dp),
                ) {
                    Icon(
                        Icons.Rounded.Notifications,
                        contentDescription = "Bildirimler",
                        tint = TextStrong,
                        modifier = Modifier.size(20.dp),
                    )
                }
                if (unreadCount > 0) {
                    CountBadge(
                        count = unreadCount,
                        modifier = Modifier
                            .align(Alignment.TopEnd)
                            .padding(top = 6.dp, end = 6.dp),
                    )
                }
            }
        }
    }
}

// ============================================================
//  Üye hero'su
// ============================================================

@Composable
private fun MemberHero(
    greeting: String,
    headline: String,
    newJobsLine: String,
) {
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(
            text = greeting.uppercase(),
            style = MaterialTheme.typography.labelSmall.copy(letterSpacing = 1.sp),
            color = TextSoft,
        )
        Text(
            text = headline,
            style = MaterialTheme.typography.headlineSmall.copy(
                fontWeight = FontWeight.Bold,
                lineHeight = 26.sp,
            ),
            color = TextStrong,
        )
        Text(
            text = newJobsLine,
            style = MaterialTheme.typography.bodyMedium,
            color = TextSoft,
        )
    }
}

private fun greeting(fullName: String?): String {
    val first = fullName?.trim()?.split(" ")?.firstOrNull()
    return if (first.isNullOrBlank()) "Merhaba, Öğrenci" else "Merhaba, $first"
}

private fun memberHeadline(field: String?): String =
    if (field.isNullOrBlank()) "Staj ilanlarını\nkeşfet" else "$field\nilanlarını keşfet"

private fun newJobsLine(field: String?, matchingNewCount: Int): String =
    if (field.isNullOrBlank()) {
        "Son 30 günde $matchingNewCount yeni ilan var."
    } else {
        "Alanına uygun $matchingNewCount yeni ilan var."
    }

// ============================================================
//  Arama girişi (tek alan → İlanlar sekmesi)
// ============================================================

@Composable
private fun SearchEntry(onClick: () -> Unit) {
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() },
        shape = RoundedCornerShape(Dimens.radiusMd),
        color = SurfaceColor,
        border = BorderStroke(1.dp, Border),
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 14.dp, vertical = 14.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Icon(
                Icons.Rounded.Search,
                contentDescription = null,
                tint = TextSoft,
                modifier = Modifier.size(18.dp),
            )
            Spacer(Modifier.width(10.dp))
            Text(
                text = "İlan, işletme veya alan ara...",
                style = MaterialTheme.typography.bodyMedium,
                color = TextFaint,
            )
        }
    }
}

// ============================================================
//  CV gücü kartı (yalnızca üye)
// ============================================================

@Composable
private fun CvPowerCard(
    progress: Float,
    hint: String,
    onClick: () -> Unit,
) {
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() },
        shape = RoundedCornerShape(Dimens.radiusLg),
        color = SurfaceColor,
        border = BorderStroke(1.dp, Border),
    ) {
        Row(
            modifier = Modifier.padding(Dimens.cardPadding),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            ProgressRing(progress = progress)
            Spacer(Modifier.width(14.dp))
            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(2.dp),
            ) {
                Text(
                    text = "Özgeçmişin %${(progress.coerceIn(0f, 1f) * 100).toInt()} dolu",
                    style = MaterialTheme.typography.titleSmall.copy(
                        fontWeight = FontWeight.SemiBold
                    ),
                    color = TextStrong,
                )
                Text(
                    text = hint,
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
            }
            Spacer(Modifier.width(8.dp))
            Icon(
                Icons.Rounded.ChevronRight,
                contentDescription = null,
                tint = TextFaint,
                modifier = Modifier.size(18.dp),
            )
        }
    }
}

// ============================================================
//  Bölüm başlığı + "Tümü" aksiyonu
// ============================================================

@Composable
private fun SectionTitleRow(
    title: String,
    actionTitle: String,
    onAction: () -> Unit,
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = title,
            style = MaterialTheme.typography.titleMedium,
            color = Navy,
            modifier = Modifier.weight(1f),
        )
        Row(
            modifier = Modifier
                .heightIn(min = 44.dp)
                .clip(RoundedCornerShape(Dimens.radiusSm))
                .clickable { onAction() }
                .padding(horizontal = 8.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = actionTitle,
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.Bold),
                color = Primary,
            )
            Icon(
                Icons.Rounded.ArrowForward,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(14.dp),
            )
        }
    }
}

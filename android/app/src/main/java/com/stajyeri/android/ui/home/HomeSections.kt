package com.stajyeri.android.ui.home

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ArrowForward
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.Bolt
import androidx.compose.material.icons.rounded.Build
import androidx.compose.material.icons.rounded.Business
import androidx.compose.material.icons.rounded.Calculate
import androidx.compose.material.icons.rounded.Checkroom
import androidx.compose.material.icons.rounded.Construction
import androidx.compose.material.icons.rounded.DirectionsBus
import androidx.compose.material.icons.rounded.Eco
import androidx.compose.material.icons.rounded.ExpandLess
import androidx.compose.material.icons.rounded.ExpandMore
import androidx.compose.material.icons.rounded.Flight
import androidx.compose.material.icons.rounded.Gavel
import androidx.compose.material.icons.rounded.Group
import androidx.compose.material.icons.rounded.Language
import androidx.compose.material.icons.rounded.MedicalServices
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Palette
import androidx.compose.material.icons.rounded.Restaurant
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.Send
import androidx.compose.material.icons.rounded.Verified
import androidx.compose.material.icons.rounded.Work
import androidx.compose.material.icons.rounded.WorkspacePremium
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.stajyeri.android.R
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.core.containsTr
import com.stajyeri.android.core.formatRelativeDate
import com.stajyeri.android.data.remote.dto.JobPostDto
import com.stajyeri.android.ui.components.CompanyLogo
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.SearchField
import com.stajyeri.android.ui.components.SelectChip
import com.stajyeri.android.ui.components.SoftBadge
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.OnBrand
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Success
import com.stajyeri.android.ui.theme.Surface as SurfaceColor
import com.stajyeri.android.ui.theme.TextFaint
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

// ============================================================
//  Ana Sayfa — görsel bileşenler (iOS HomeSections.swift ile birebir)
// ============================================================
//  UYGULANAN KALIPLAR (App Store referanslarından süzülen):
//    1) Gradient hero + dekoratif geometri (vitrin hissi)
//    2) Yatay meslek alanları karuseli
//    3) Adımlı görsel akış (4+1 MESEM modeli)
//    4) Renk kodlu ikon tile'ları
//    5) Tek arama alanı (sözleşme §4)
// ============================================================

// ---------- Meslek kategorisi ----------

/**
 * Ana sayfada gösterilen meslek alanı kategorisi.
 * [query] alanı `job_posts.field_name` ile eşleşir (API_CONTRACT.md §2).
 */
data class ProfessionCategory(
    val id: String,
    val displayName: String,
    val query: String,
    val icon: ImageVector,
    val colorA: Color,
    val colorB: Color,
    val tagline: String,
)

/** Karüselde gösterilen 10 öne çıkan alan (en çok ilan bulunanlar önce). */
val featuredProfessionCategories: List<ProfessionCategory> = listOf(
    ProfessionCategory(
        id = "bilisim",
        displayName = "Bilişim",
        query = "Bilişim Teknolojileri",
        icon = Icons.Rounded.Language,
        colorA = Color(0xFF00A8B5),
        colorB = Color(0xFF00566B),
        tagline = "Yazılım · Sistem · Teknik",
    ),
    ProfessionCategory(
        id = "elektrik",
        displayName = "Elektrik",
        query = "Elektrik-Elektronik Teknolojisi",
        icon = Icons.Rounded.Bolt,
        colorA = Color(0xFFFF8F3F),
        colorB = Color(0xFFC2410C),
        tagline = "Tesisat · Bakım · Enerji",
    ),
    ProfessionCategory(
        id = "gida",
        displayName = "Gıda",
        query = "Gıda Teknolojisi",
        icon = Icons.Rounded.Restaurant,
        colorA = Color(0xFF34C759),
        colorB = Color(0xFF166534),
        tagline = "Üretim · Mutfak · Kalite",
    ),
    ProfessionCategory(
        id = "saglik",
        displayName = "Sağlık",
        query = "Hasta ve Yaşlı Hizmetleri",
        icon = Icons.Rounded.MedicalServices,
        colorA = Color(0xFFFF5A7A),
        colorB = Color(0xFF9F1239),
        tagline = "Bakım · Destek · Uzmanlık",
    ),
    ProfessionCategory(
        id = "tasarim",
        displayName = "Tasarım",
        query = "Grafik ve Fotoğraf",
        icon = Icons.Rounded.Palette,
        colorA = Color(0xFFAF52DE),
        colorB = Color(0xFF6B21A8),
        tagline = "Görsel · Yazı · Yaratıcılık",
    ),
    ProfessionCategory(
        id = "makine",
        displayName = "Makine",
        query = "Makine ve Tasarım Teknolojisi",
        icon = Icons.Rounded.Build,
        colorA = Color(0xFF5E5CE6),
        colorB = Color(0xFF312E81),
        tagline = "CAD · Üretim · CNC",
    ),
    ProfessionCategory(
        id = "insaat",
        displayName = "İnşaat",
        query = "İnşaat Teknolojisi",
        icon = Icons.Rounded.Construction,
        colorA = Color(0xFFA2845E),
        colorB = Color(0xFF5C4326),
        tagline = "Şantiye · Teknik · Proje",
    ),
    ProfessionCategory(
        id = "moda",
        displayName = "Moda",
        query = "Moda Tasarım Teknolojileri",
        icon = Icons.Rounded.Checkroom,
        colorA = Color(0xFFFF375F),
        colorB = Color(0xFF9E0B35),
        tagline = "Dikim · Kalıp · Üretim",
    ),
    ProfessionCategory(
        id = "turizm",
        displayName = "Turizm",
        query = "Konaklama ve Seyahat Hizmetleri",
        icon = Icons.Rounded.Flight,
        colorA = Color(0xFF0AA5C9),
        colorB = Color(0xFF075985),
        tagline = "Resepsiyon · İkram · Hizmet",
    ),
    ProfessionCategory(
        id = "muhasebe",
        displayName = "Muhasebe",
        query = "Muhasebe ve Finansman",
        icon = Icons.Rounded.Calculate,
        colorA = Color(0xFF0A1931),
        colorB = Color(0xFF1E3A8A),
        tagline = "Kayıt · Analiz · Rapor",
    ),
)

// ---------- Hero banner (gradient + dekoratif geometri) ----------

/**
 * Ana sayfanın görsel vitrini. Gradient zemin + yumuşak dekoratif daireler
 * + beyaz kelime logosu + tek birincil eylem.
 */
@OptIn(ExperimentalLayoutApi::class)
@Composable
fun HomeHeroBanner(
    eyebrow: String,
    title: String,
    subtitle: String,
    primaryTitle: String,
    primaryIcon: ImageVector,
    onPrimary: () -> Unit,
    highlights: List<String> = emptyList(),
    modifier: Modifier = Modifier,
) {
    Box(
        modifier = modifier
            .fillMaxWidth()
            .shadow(
                elevation = Dimens.elevationHero,
                shape = RoundedCornerShape(Dimens.radiusXl),
                clip = false,
                ambientColor = Primary,
                spotColor = Primary,
            )
            .clip(RoundedCornerShape(Dimens.radiusXl))
            .background(
                Brush.linearGradient(
                    colors = listOf(Primary, Color(0xFF075985), Color(0xFF0A1931)),
                    start = Offset.Zero,
                    end = Offset(1000f, 600f),
                )
            )
            .padding(Dimens.space20),
    ) {
        // Dekoratif geometri (arka plan, dokunmaya kapalı)
        Box(modifier = Modifier.fillMaxSize()) {
            Box(
                modifier = Modifier
                    .size(190.dp)
                    .offset(x = 62.dp, y = (-74).dp)
                    .background(Color.White.copy(alpha = 0.10f), CircleShape)
            )
            Box(
                modifier = Modifier
                    .size(130.dp)
                    .offset(x = 108.dp, y = 92.dp)
                    .background(Color.White.copy(alpha = 0.07f), CircleShape)
            )
            Box(
                modifier = Modifier
                    .align(Alignment.BottomStart)
                    .size(74.dp)
                    .offset(x = (-26).dp, y = 18.dp)
                    .background(Color(0xFF00E5FF).copy(alpha = 0.16f), CircleShape)
            )
        }

        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            // Beyaz kelime logosu (koyu gradient üzerinde)
            androidx.compose.foundation.Image(
                painter = painterResource(R.drawable.brand_logo_white),
                contentDescription = null,
                modifier = Modifier.height(22.dp),
            )

            // Eyebrow rozeti
            Box(
                modifier = Modifier
                    .background(Color.White.copy(alpha = 0.18f), RoundedCornerShape(Dimens.radiusFull))
                    .padding(horizontal = Dimens.space12, vertical = 5.dp),
            ) {
                Text(
                    text = eyebrow.uppercase(),
                    style = MaterialTheme.typography.labelSmall.copy(letterSpacing = 0.5.sp),
                    color = Color.White.copy(alpha = 0.86f),
                )
            }

            Text(
                text = title,
                style = MaterialTheme.typography.headlineMedium.copy(
                    fontSize = 27.sp,
                    lineHeight = 32.sp,
                    fontWeight = FontWeight.Bold,
                ),
                color = Color.White,
            )

            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodyMedium.copy(lineHeight = 21.sp),
                color = Color.White.copy(alpha = 0.88f),
            )

            // Tek birincil eylem — beyaz hap buton + yumuşak gölge (iOS ile birebir)
            Row(
                modifier = Modifier
                    .shadow(
                        elevation = Dimens.elevationRaised,
                        shape = RoundedCornerShape(Dimens.radiusFull),
                        clip = false,
                    )
                    .clip(RoundedCornerShape(Dimens.radiusFull))
                    .background(Color.White)
                    .clickable { onPrimary() }
                    .padding(horizontal = Dimens.space20, vertical = 13.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Icon(
                    primaryIcon,
                    contentDescription = null,
                    tint = Color(0xFF0A1931),
                    modifier = Modifier.size(16.dp),
                )
                Spacer(Modifier.width(8.dp))
                Text(
                    text = primaryTitle,
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                    color = Color(0xFF0A1931),
                )
            }

            // Güven rozetleri — dar ekranda alt satıra sarar
            if (highlights.isNotEmpty()) {
                FlowRow(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                    verticalArrangement = Arrangement.spacedBy(4.dp),
                ) {
                    highlights.forEach { item ->
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                Icons.Rounded.Verified,
                                contentDescription = null,
                                tint = Color.White.copy(alpha = 0.92f),
                                modifier = Modifier.size(12.dp),
                            )
                            Spacer(Modifier.width(5.dp))
                            Text(
                                text = item,
                                style = MaterialTheme.typography.labelMedium.copy(
                                    fontWeight = FontWeight.SemiBold
                                ),
                                color = Color.White.copy(alpha = 0.92f),
                            )
                        }
                    }
                }
            }
        }
    }
}

// ---------- İstatistik kartı ----------

/** Tek bir istatistik kartı — renkli ikon + büyük değer + etiket. */
@Composable
fun HomeStatCard(
    symbol: ImageVector,
    value: String,
    label: String,
    tint: Color,
    modifier: Modifier = Modifier,
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(Dimens.radiusMd),
        color = SurfaceColor,
        border = BorderStroke(1.dp, Border),
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 12.dp, horizontal = 6.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            Box(
                modifier = Modifier
                    .size(34.dp)
                    .background(tint.copy(alpha = 0.16f), RoundedCornerShape(Dimens.radiusSm)),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    symbol,
                    contentDescription = null,
                    tint = tint,
                    modifier = Modifier.size(16.dp),
                )
            }
            Text(
                text = value,
                style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
            Text(
                text = label,
                style = MaterialTheme.typography.labelSmall,
                color = TextSoft,
                textAlign = androidx.compose.ui.text.style.TextAlign.Center,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
}

// ---------- Meslek karuseli ----------

/** Yatay kayan meslek kartı — dokununca alana göre ilanlar filtrelenir. */
@Composable
fun ProfessionCard(
    category: ProfessionCategory,
    jobCount: Int?,
    isSelected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Surface(
        modifier = modifier.width(148.dp),
        shape = RoundedCornerShape(Dimens.radiusLg),
        color = SurfaceColor,
        border = BorderStroke(if (isSelected) 2.dp else 1.dp, if (isSelected) Primary else Border),
        shadowElevation = Dimens.elevationCard,
    ) {
        Column(
            modifier = Modifier
                .clickable { onClick() }
                .padding(Dimens.space12),
            verticalArrangement = Arrangement.spacedBy(Dimens.space8),
        ) {
            // Renkli ikon tile — marka renginde yumuşak gölge (iOS ile birebir)
            Box(
                modifier = Modifier
                    .size(50.dp)
                    .shadow(
                        elevation = 8.dp,
                        shape = RoundedCornerShape(Dimens.radiusMd),
                        clip = false,
                        ambientColor = category.colorA,
                        spotColor = category.colorA,
                    )
                    .background(
                        Brush.linearGradient(listOf(category.colorA, category.colorB)),
                        RoundedCornerShape(Dimens.radiusMd),
                    ),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    category.icon,
                    contentDescription = null,
                    tint = Color.White,
                    modifier = Modifier.size(24.dp),
                )
            }

            Text(
                text = category.displayName,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.SemiBold),
                color = TextStrong,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Text(
                text = category.tagline,
                style = MaterialTheme.typography.labelSmall,
                color = TextSoft,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )

            val countText = when {
                jobCount == null -> "İlanları gör"
                jobCount == 0 -> "Yeni ilan yolda"
                else -> "$jobCount ilan"
            }
            Box(
                modifier = Modifier
                    .background(
                        if (jobCount == 0) Border else PrimarySoft,
                        RoundedCornerShape(Dimens.radiusXl),
                    )
                    .padding(horizontal = 8.dp, vertical = 4.dp),
            ) {
                Text(
                    text = countText,
                    style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                    color = if (jobCount == 0) TextSoft else Primary,
                )
            }
        }
    }
}

/** Yatay meslek karuseli (bölüm başlığı + kartlar). */
@Composable
fun ProfessionCarousel(
    title: String,
    subtitle: String?,
    categories: List<ProfessionCategory>,
    counts: Map<String, Int>,
    selectedField: String?,
    actionTitle: String?,
    onShowAll: (() -> Unit)?,
    onSelect: (ProfessionCategory) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(modifier = modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.Bottom,
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleMedium,
                    color = Navy,
                )
                if (!subtitle.isNullOrBlank()) {
                    Text(
                        text = subtitle,
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                    )
                }
            }
            if (actionTitle != null && onShowAll != null) {
                Row(
                    modifier = Modifier
                        .heightIn(min = 44.dp)
                        .clickable { onShowAll() }
                        .padding(start = 8.dp),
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

        Spacer(Modifier.height(4.dp))

        LazyRow(
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            contentPadding = PaddingValues(vertical = 4.dp),
        ) {
            items(categories, key = { it.id }) { category ->
                ProfessionCard(
                    category = category,
                    jobCount = counts[category.query],
                    isSelected = selectedField == category.query,
                    onClick = { onSelect(category) },
                )
            }
        }
    }
}

// ---------- NASIL ÇALIŞIR? (4+1 adım akışı) ----------

private data class HowStep(
    val title: String,
    val description: String,
    val icon: ImageVector,
    val color: Color,
    val highlight: Boolean = false,
)

private val howItWorksSteps = listOf(
    HowStep(
        title = "İlanı seç",
        description = "Onaylı işletmelerden sana uygun stajı bul",
        icon = Icons.Rounded.Search,
        color = Primary,
    ),
    HowStep(
        title = "Başvur",
        description = "Tek ekrandan hızlı başvuru, veli onayı dahil",
        icon = Icons.Rounded.Send,
        color = Color(0xFF5E5CE6),
    ),
    HowStep(
        title = "4 gün işletme",
        description = "Haftada 4 gün sahada çalış, mesleğini öğren",
        icon = Icons.Rounded.Business,
        color = Accent,
        highlight = true,
    ),
    HowStep(
        title = "1 gün okul",
        description = "1 gün okulda ders, kalan 12 ay kesintisiz eğitim",
        icon = Icons.Rounded.MenuBook,
        color = Color(0xFF34C759),
    ),
    HowStep(
        title = "Kalfalık",
        description = "Usta öğretici gözetiminde kalfalık belgesi",
        icon = Icons.Rounded.WorkspacePremium,
        color = Color(0xFFAF52DE),
    ),
)

/** MESEM'in 4+1 modelini görsel bir akış olarak anlatır. */
@Composable
fun HowItWorksCard(modifier: Modifier = Modifier) {
    // iOS ile aynı yapı: eyebrow + başlık + açıklama kartın DIŞINDA,
    // adım akışı kendi kartında (HomeSections.swift:508-523).
    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(
                text = "NASIL ÇALIŞIR?",
                style = MaterialTheme.typography.labelSmall.copy(letterSpacing = 1.sp),
                color = TextSoft,
            )
            Text(
                text = "4 gün işletme + 1 gün okul",
                style = MaterialTheme.typography.titleMedium,
                color = Navy,
            )
            Text(
                text = "Stajyer olmanın adım adım yolu — hepsi uygulamada.",
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
            )
        }

        Surface(
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(Dimens.radiusLg),
            color = SurfaceColor,
            border = BorderStroke(1.dp, Border),
        ) {
            Column(
                modifier = Modifier.padding(Dimens.cardPadding),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                howItWorksSteps.forEachIndexed { index, step ->
                    Row(modifier = Modifier.fillMaxWidth()) {
                        // Sol kolon: daire + bağlayıcı çizgi
                        Column(
                            horizontalAlignment = Alignment.CenterHorizontally,
                            modifier = Modifier.width(44.dp),
                        ) {
                            // Vurgulu adımda iOS'taki gibi %30 opaklıkta ince halka
                            // (HomeSections.swift:534-542 → 44pt çerçeve, 5pt stroke).
                            Box(
                                modifier = Modifier.size(44.dp),
                                contentAlignment = Alignment.Center,
                            ) {
                                if (step.highlight) {
                                    Box(
                                        modifier = Modifier
                                            .size(44.dp)
                                            .border(
                                                width = 5.dp,
                                                color = step.color.copy(alpha = 0.30f),
                                                shape = CircleShape,
                                            ),
                                    )
                                }
                                Box(
                                    modifier = Modifier
                                        .size(34.dp)
                                        .background(step.color, CircleShape),
                                    contentAlignment = Alignment.Center,
                                ) {
                                    Icon(
                                        step.icon,
                                        contentDescription = null,
                                        tint = Color.White,
                                        modifier = Modifier.size(15.dp),
                                    )
                                }
                            }
                            if (index < howItWorksSteps.lastIndex) {
                                Box(
                                    modifier = Modifier
                                        .width(2.dp)
                                        .height(30.dp)
                                        .background(Border)
                                )
                            }
                        }

                        Spacer(Modifier.width(12.dp))

                        // Sağ kolon: başlık + açıklama
                        Column(
                            modifier = Modifier.padding(bottom = 8.dp),
                            verticalArrangement = Arrangement.spacedBy(2.dp),
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(
                                    text = step.title,
                                    style = MaterialTheme.typography.titleSmall.copy(
                                        fontWeight = FontWeight.SemiBold
                                    ),
                                    color = TextStrong,
                                )
                                if (step.highlight) {
                                    Spacer(Modifier.width(8.dp))
                                    Box(
                                        modifier = Modifier
                                            .background(AccentSoft, RoundedCornerShape(Dimens.radiusXl))
                                            .padding(horizontal = 8.dp, vertical = 3.dp),
                                    ) {
                                        Text(
                                            text = "En çok kazandıran",
                                            style = MaterialTheme.typography.labelSmall.copy(
                                                fontWeight = FontWeight.Bold
                                            ),
                                            color = Accent,
                                        )
                                    }
                                }
                            }
                            Text(
                                text = step.description,
                                style = MaterialTheme.typography.bodySmall,
                                color = TextSoft,
                            )
                        }
                    }
                }
            }
        }
    }
}

// ---------- Araç kartı (renkli gradyan ikon) ----------

/** Kariyer aracı kartı — her araç kendi renginde ikon tile ile. */
@Composable
fun ToolTileCard(
    symbol: ImageVector,
    title: String,
    subtitle: String,
    tint: Color,
    isLocked: Boolean = false,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(Dimens.radiusLg),
        color = SurfaceColor,
        border = BorderStroke(1.dp, Border),
        shadowElevation = Dimens.elevationCard,
    ) {
        Column(
            modifier = Modifier
                .clickable { onClick() }
                .padding(Dimens.cardPadding),
            verticalArrangement = Arrangement.spacedBy(Dimens.space8),
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Box(
                    modifier = Modifier
                        .size(42.dp)
                        .shadow(
                            elevation = 8.dp,
                            shape = RoundedCornerShape(Dimens.radiusMd),
                            clip = false,
                            ambientColor = tint,
                            spotColor = tint,
                        )
                        .background(
                            Brush.linearGradient(
                                listOf(tint, tint.copy(alpha = 0.72f))
                            ),
                            RoundedCornerShape(Dimens.radiusMd),
                        ),
                    contentAlignment = Alignment.Center,
                ) {
                    Icon(
                        symbol,
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(19.dp),
                    )
                }
                Spacer(Modifier.weight(1f))
                if (isLocked) {
                    Icon(
                        Icons.Rounded.Work,
                        contentDescription = null,
                        tint = TextFaint,
                        modifier = Modifier.size(13.dp),
                    )
                }
            }

            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.SemiBold),
                color = TextStrong,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = TextSoft,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
            )
        }
    }
}

// ---------- Öne çıkan ilan kartı (zengin görünüm) ----------

/**
 * Ana sayfadaki öne çıkan ilan kartı — logo, başlık, meta, etiketler ve
 * sosyal kanıt tek kartta birleşir.
 */
@Composable
fun FeaturedJobCard(
    job: JobPostDto,
    socialProof: String,
    onClick: () -> Unit,
    onQuickApply: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(Dimens.radiusLg),
        color = SurfaceColor,
        border = BorderStroke(1.dp, Border),
        shadowElevation = Dimens.elevationCard,
    ) {
        Column(
            modifier = Modifier
                .clickable { onClick() }
                .padding(Dimens.cardPadding),
            verticalArrangement = Arrangement.spacedBy(Dimens.space8),
        ) {
            Row(verticalAlignment = Alignment.Top) {
                CompanyLogo(
                    logoUrl = job.company?.resolvedLogoUrl,
                    logoColor = job.company?.logoColor,
                    companyName = job.company?.companyName,
                    size = 48,
                )
                Spacer(Modifier.width(12.dp))
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = job.title.ifBlank { "İlan" },
                        style = MaterialTheme.typography.titleSmall.copy(
                            fontWeight = FontWeight.SemiBold
                        ),
                        color = TextStrong,
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis,
                    )
                    Spacer(Modifier.height(2.dp))
                    Text(
                        text = listOfNotNull(
                            job.company?.companyName?.takeIf { it.isNotBlank() } ?: "İşletme",
                            listOfNotNull(job.city, job.district)
                                .filter { it.isNotBlank() }
                                .joinToString(" / ")
                                .ifBlank { null },
                        ).joinToString(" · "),
                        style = MaterialTheme.typography.bodySmall,
                        color = TextSoft,
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis,
                    )
                }
            }

            // Etiketler
            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                if (job.company?.hasMasterTrainer == true) {
                    TrustPill(text = "Onaylı işletme")
                }
                SoftBadge(
                    text = job.fieldName?.takeIf { it.isNotBlank() } ?: "Alan belirtilmemiş"
                )
                amenityText(job)?.let { amenity ->
                    SoftBadge(
                        text = amenity,
                        containerColor = Border.copy(alpha = 0.55f),
                        contentColor = TextSoft,
                        borderColor = Border,
                    )
                }
            }

            // Sosyal kanıt + ücret
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    Icons.Rounded.Group,
                    contentDescription = null,
                    tint = TextFaint,
                    modifier = Modifier.size(13.dp),
                )
                Spacer(Modifier.width(4.dp))
                Text(
                    text = socialProof,
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                )
                Spacer(Modifier.weight(1f))
                if (!job.wageInfo.isNullOrBlank()) {
                    Box(
                        modifier = Modifier
                            .background(Success.copy(alpha = 0.14f), RoundedCornerShape(Dimens.radiusXl))
                            .padding(horizontal = 8.dp, vertical = 4.dp),
                    ) {
                        Text(
                            text = job.wageInfo,
                            style = MaterialTheme.typography.labelSmall.copy(
                                fontWeight = FontWeight.Bold
                            ),
                            color = Success,
                            maxLines = 1,
                        )
                    }
                }
            }

            // Alt satır: hızlı başvuru + tarih
            Row(
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(
                    modifier = Modifier
                        .clip(RoundedCornerShape(Dimens.radiusXl))
                        .background(Primary)
                        .clickable { onQuickApply() }
                        .padding(horizontal = 14.dp, vertical = 9.dp),
                ) {
                    Text(
                        text = "Hızlı Başvur",
                        style = MaterialTheme.typography.labelMedium.copy(
                            fontWeight = FontWeight.Bold
                        ),
                        color = OnBrand,
                    )
                }
                Spacer(Modifier.weight(1f))
                Text(
                    text = formatRelativeDate(job.createdAt),
                    style = MaterialTheme.typography.labelSmall,
                    color = TextFaint,
                )
            }
        }
    }
}

/** Servis / yemek etiketlerinden tek bir rozet metni üretir. */
private fun amenityText(job: JobPostDto): String? {
    val shuttle = job.hasShuttle == true
    val lunch = job.hasLunch == true
    return when {
        shuttle && lunch -> "Servis + Yemek"
        shuttle -> "Servis"
        lunch -> "Yemek"
        else -> null
    }
}

@Composable
private fun TrustPill(text: String, modifier: Modifier = Modifier) {
    Box(
        modifier = modifier
            .background(Success.copy(alpha = 0.16f), RoundedCornerShape(Dimens.radiusXl))
            .padding(horizontal = 10.dp, vertical = 5.dp),
    ) {
        Text(
            text = text,
            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
            color = Success,
        )
    }
}

@Composable
private fun MiniIconLabel(icon: ImageVector, label: String) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Icon(icon, contentDescription = null, tint = TextSoft, modifier = Modifier.size(14.dp))
        Spacer(Modifier.width(4.dp))
        Text(
            text = label,
            style = MaterialTheme.typography.labelSmall,
            color = TextSoft,
            maxLines = 1,
        )
    }
}

// ---------- İlerleme halkası (CV doluluk oranı) ----------

/** CV tamamlanma oranını gösteren yuvarlak ilerleme halkası. */
@Composable
fun ProgressRing(
    progress: Float,
    modifier: Modifier = Modifier,
    size: Int = 58,
    strokeWidth: Float = 7f,
    color: Color = Primary,
) {
    val ratio = progress.coerceIn(0f, 1f)
    Box(
        modifier = modifier.size(size.dp),
        contentAlignment = Alignment.Center,
    ) {
        androidx.compose.foundation.Canvas(modifier = Modifier.size(size.dp)) {
            val stroke = strokeWidth.dp.toPx()
            val inset = stroke / 2f
            val arcSize = androidx.compose.ui.geometry.Size(
                this.size.width - stroke,
                this.size.height - stroke,
            )
            drawArc(
                color = Border,
                startAngle = -90f,
                sweepAngle = 360f,
                useCenter = false,
                topLeft = Offset(inset, inset),
                size = arcSize,
                style = androidx.compose.ui.graphics.drawscope.Stroke(
                    width = stroke,
                    cap = androidx.compose.ui.graphics.StrokeCap.Round,
                ),
            )
            drawArc(
                color = color,
                startAngle = -90f,
                sweepAngle = 360f * ratio,
                useCenter = false,
                topLeft = Offset(inset, inset),
                size = arcSize,
                style = androidx.compose.ui.graphics.drawscope.Stroke(
                    width = stroke,
                    cap = androidx.compose.ui.graphics.StrokeCap.Round,
                ),
            )
        }
        Text(
            text = "%${(ratio * 100).toInt()}",
            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
            color = TextStrong,
        )
    }
}

// ---------- MESEM rehberi kartı (açılır içerik) ----------

/**
 * "MESEM NEDİR?" bölümü — 4 kritik sayı + tek dokunuşla açılan rehber metni.
 */
@Composable
fun MesemGuideCard(modifier: Modifier = Modifier) {
    var expanded by remember { mutableStateOf(false) }

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(Dimens.radiusLg),
        color = SurfaceColor,
        border = BorderStroke(1.dp, Border),
    ) {
        Column(
            modifier = Modifier.padding(Dimens.cardPadding),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
            ) {
                MesemStatCard(value = "41", label = "Meslek alanı", modifier = Modifier.weight(1f))
                MesemStatCard(value = "4+1", label = "İşletme + okul", modifier = Modifier.weight(1f))
                MesemStatCard(value = "%30–50", label = "Ücret tabanı", modifier = Modifier.weight(1f))
                MesemStatCard(value = "12 ay", label = "Kesintisiz eğitim", modifier = Modifier.weight(1f))
            }

            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(1.dp)
                    .background(Border)
            )

            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(Dimens.radiusSm))
                    .clickable { expanded = !expanded }
                    .padding(vertical = 8.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Icon(
                    Icons.Rounded.MenuBook,
                    contentDescription = null,
                    tint = Primary,
                    modifier = Modifier.size(16.dp),
                )
                Spacer(Modifier.width(8.dp))
                Text(
                    text = "MESEM nedir, nasıl başvurulur?",
                    style = MaterialTheme.typography.titleSmall.copy(
                        fontWeight = FontWeight.SemiBold
                    ),
                    color = TextStrong,
                    modifier = Modifier.weight(1f),
                )
                Icon(
                    if (expanded) Icons.Rounded.ExpandLess else Icons.Rounded.ExpandMore,
                    contentDescription = if (expanded) "Kapat" else "Aç",
                    tint = TextFaint,
                    modifier = Modifier.size(20.dp),
                )
            }

            if (expanded) {
                Text(
                    text = "MESEM (Mesleki Eğitim Merkezi), haftada 4 gün işletmede çalışıp 1 gün okula " +
                        "giderek mesleği sahada öğrendiğin, çırak olarak ücret aldığın resmî eğitim modelidir. " +
                        "Kimler başvurabilir, kayıt şartları neler, kalfalık ve ustalık belgesi nasıl alınır — " +
                        "hepsi tek rehberde.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextMuted,
                )
            }
        }
    }
}

// ---------- MESEM rehberi istatistiği ----------

@Composable
fun MesemStatCard(value: String, label: String, modifier: Modifier = Modifier) {
    Column(
        modifier = modifier,
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(2.dp),
    ) {
        Text(
            text = value,
            style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
            color = TextStrong,
        )
        Text(
            text = label,
            style = MaterialTheme.typography.labelSmall,
            color = TextSoft,
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        )
    }
}

// ---------- Meslek rehberi sheet (tam liste + arama) ----------

/** Alan adından renkli ikon üretir (iOS `symbol(for:)` ile aynı dallar). */
private fun iconForField(field: String): ImageVector {
    val f = field.lowercase()
    return when {
        f.contains("bilişim") || f.contains("yazılım") || f.contains("veri") -> Icons.Rounded.Language
        f.contains("elektrik") || f.contains("enerji") || f.contains("tesisat") -> Icons.Rounded.Bolt
        f.contains("gıda") || f.contains("yiyecek") || f.contains("gastronomi") -> Icons.Rounded.Restaurant
        f.contains("sağlık") || f.contains("hemşire") || f.contains("hasta") ||
            f.contains("fizyoterapi") -> Icons.Rounded.MedicalServices
        f.contains("grafik") || f.contains("fotoğraf") || f.contains("tasarım") ||
            f.contains("iç mimar") -> Icons.Rounded.Palette
        f.contains("makine") || f.contains("metal") || f.contains("plastik") ||
            f.contains("seramik") -> Icons.Rounded.Build
        f.contains("inşaat") || f.contains("mimarlık") -> Icons.Rounded.Construction
        f.contains("moda") || f.contains("tekstil") || f.contains("hazır giyim") -> Icons.Rounded.Checkroom
        f.contains("muhasebe") || f.contains("finans") || f.contains("banka") ||
            f.contains("iktisat") -> Icons.Rounded.Calculate
        f.contains("turizm") || f.contains("konaklama") || f.contains("seyahat") -> Icons.Rounded.Flight
        f.contains("çocuk") || f.contains("eğitim") || f.contains("psikoloji") ||
            f.contains("sosyal") -> Icons.Rounded.MenuBook
        f.contains("hukuk") || f.contains("adalet") || f.contains("güvenlik") -> Icons.Rounded.Gavel
        f.contains("uçak") || f.contains("denizcilik") || f.contains("gemi") -> Icons.Rounded.Flight
        f.contains("ulaştırma") -> Icons.Rounded.DirectionsBus
        f.contains("tarım") || f.contains("hayvan") -> Icons.Rounded.Eco
        f.contains("güzellik") || f.contains("kuaför") -> Icons.Rounded.AutoAwesome
        f.contains("büro") || f.contains("yönetici") -> Icons.Rounded.Assignment
        else -> Icons.Rounded.Work
    }
}

/** Alan adından gradyan rengi üretir (iOS `tint(for:)` ile aynı dallar). */
private fun tintForField(field: String): Color {
    val f = field.lowercase()
    return when {
        f.contains("bilişim") -> Color(0xFF00A8B5)
        f.contains("elektrik") -> Color(0xFFFF6B00)
        f.contains("gıda") || f.contains("yiyecek") -> Color(0xFF34C759)
        f.contains("sağlık") || f.contains("hemşire") -> Color(0xFFFF5A7A)
        f.contains("grafik") || f.contains("tasarım") -> Color(0xFFAF52DE)
        f.contains("makine") || f.contains("metal") -> Color(0xFF5E5CE6)
        f.contains("inşaat") || f.contains("mimarlık") -> Color(0xFFA2845E)
        f.contains("moda") || f.contains("tekstil") -> Color(0xFFFF375F)
        f.contains("muhasebe") || f.contains("finans") -> Color(0xFF0A1931)
        f.contains("turizm") || f.contains("konaklama") -> Color(0xFF0AA5C9)
        f.contains("eğitim") || f.contains("çocuk") -> Color(0xFF8B5CF6)
        else -> Color(0xFF64748B)
    }
}

/**
 * Tüm meslek alanlarının listelendiği rehber sheet'i.
 * Arama ile filtrelenir, dokununca ilanlar alana göre açılır.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ProfessionGuideSheet(
    counts: Map<String, Int>,
    onDismiss: () -> Unit,
    onSelect: (String) -> Unit,
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    var query by remember { mutableStateOf("") }
    var selectedTabKey by remember { mutableStateOf(AppConstants.fieldTabs.first().key) }

    val selectedTab = AppConstants.fieldTabs.firstOrNull { it.key == selectedTabKey }
        ?: AppConstants.fieldTabs.first()

    val filteredFields = remember(query, selectedTabKey) {
        val trimmed = query.trim()
        if (trimmed.isEmpty()) {
            selectedTab.fields
        } else {
            selectedTab.fields.filter { it.containsTr(trimmed) }
        }
    }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = Bg,
        dragHandle = null,
    ) {
        Column(modifier = Modifier.fillMaxWidth()) {
            // Başlık
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(SurfaceColor)
                    .padding(horizontal = 16.dp, vertical = 16.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                Text(
                    text = "Meslek Seçimi Rehberi",
                    style = MaterialTheme.typography.headlineSmall.copy(
                        fontWeight = FontWeight.Bold
                    ),
                    color = TextStrong,
                )
                Text(
                    text = "Hangi alanda staj yapmak istiyorsun? Seç, o alandaki ilanları gösterelim.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextSoft,
                )

                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    AppConstants.fieldTabs.forEach { tab ->
                        val tabLabel = when (tab.key) {
                            "mesem" -> "MESEM (${tab.fields.size})"
                            "univ" -> "Üniversite (${tab.fields.size})"
                            else -> tab.label
                        }
                        SelectChip(
                            text = tabLabel,
                            selected = selectedTabKey == tab.key,
                            onClick = { selectedTabKey = tab.key },
                        )
                    }
                }

                SearchField(
                    value = query,
                    onValueChange = { query = it },
                    placeholder = "Meslek ara...",
                )
            }

            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(1.dp)
                    .background(Border)
            )

            // Liste
            if (filteredFields.isEmpty()) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(32.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                    Text(
                        text = "Eşleşen meslek alanı yok.",
                        style = MaterialTheme.typography.bodyMedium,
                        color = TextSoft,
                    )
                    Text(
                        text = "Başka bir harf dene.",
                        style = MaterialTheme.typography.bodySmall,
                        color = TextFaint,
                    )
                }
            } else {
                LazyColumn(
                    modifier = Modifier.fillMaxWidth(),
                    contentPadding = PaddingValues(start = 16.dp, end = 16.dp, top = 12.dp, bottom = 24.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    // Anahtar: sekme + alan → her zaman tekil (veri listelerinde
                    // ileride aynı isim tekrar ederse Compose crash etmez).
                    items(filteredFields, key = { "$selectedTabKey:$it" }) { field ->
                        val tint = tintForField(field)
                        val count = counts[field]
                        Surface(
                            modifier = Modifier.fillMaxWidth(),
                            shape = RoundedCornerShape(Dimens.radiusMd),
                            color = SurfaceColor,
                            border = BorderStroke(1.dp, Border),
                        ) {
                            Row(
                                modifier = Modifier
                                    .clickable {
                                        onSelect(field)
                                        onDismiss()
                                    }
                                    .padding(12.dp),
                                verticalAlignment = Alignment.CenterVertically,
                            ) {
                                Box(
                                    modifier = Modifier
                                        .size(44.dp)
                                        .background(
                                            Brush.linearGradient(
                                                listOf(tint, tint.copy(alpha = 0.8f))
                                            ),
                                            RoundedCornerShape(Dimens.radiusMd),
                                        ),
                                    contentAlignment = Alignment.Center,
                                ) {
                                    Icon(
                                        iconForField(field),
                                        contentDescription = null,
                                        tint = Color.White,
                                        modifier = Modifier.size(18.dp),
                                    )
                                }
                                Spacer(Modifier.width(12.dp))
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(
                                        text = field,
                                        style = MaterialTheme.typography.titleSmall,
                                        color = TextStrong,
                                    )
                                    // iOS ile aynı: sayı bilinmiyorsa satır hiç gösterilmez.
                                    if (count != null) {
                                        Text(
                                            text = if (count == 0) "Şu an ilan yok" else "$count aktif ilan",
                                            style = MaterialTheme.typography.labelSmall,
                                            color = if (count == 0) TextFaint else Primary,
                                        )
                                    }
                                }
                                Icon(
                                    Icons.Rounded.ArrowForward,
                                    contentDescription = null,
                                    tint = TextFaint,
                                    modifier = Modifier.size(16.dp),
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

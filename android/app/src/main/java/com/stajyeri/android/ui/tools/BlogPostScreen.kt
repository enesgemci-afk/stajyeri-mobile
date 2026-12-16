package com.stajyeri.android.ui.tools

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ArrowForward
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material.icons.rounded.LocationOn
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.WorkspacePremium
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.SectionHeader
import com.stajyeri.android.ui.components.SoftBadge
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.AccentSoft
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.NavyDeep
import com.stajyeri.android.ui.theme.OnDark
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.PrimarySoft
import com.stajyeri.android.ui.theme.Surface
import com.stajyeri.android.ui.theme.TextMuted
import com.stajyeri.android.ui.theme.TextSoft
import com.stajyeri.android.ui.theme.TextStrong

@Composable
fun BlogPostScreen(
    slug: String,
    onBack: () -> Unit,
    onOpenPatika: () -> Unit,
    onOpenMeslekRehberi: () -> Unit,
    onOpenJobs: () -> Unit,
    onOpenPost: (String) -> Unit,
) {
    val post = BlogData.getPostBySlug(slug)

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Kariyer Blogu", onBack = onBack) },
    ) { padding ->
        if (post == null) {
            EmptyState(
                icon = Icons.Rounded.MenuBook,
                title = "Yazı bulunamadı",
                description = "Bu blog yazısı artık kullanılamıyor.",
                modifier = Modifier.padding(padding),
            )
            return@Scaffold
        }

        val related = BlogData.posts.filter { it.slug != post.slug }.take(2)

        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = Dimens.screenPadding, vertical = 12.dp),
        ) {
            Column(
                modifier = Modifier.fillMaxWidth(),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(text = post.emoji, style = MaterialTheme.typography.displaySmall)
                Spacer(Modifier.height(10.dp))
                SoftBadge(text = post.category)
                Spacer(Modifier.height(10.dp))
                Text(
                    text = post.title,
                    style = MaterialTheme.typography.headlineSmall.copy(fontWeight = FontWeight.Bold),
                    color = TextStrong,
                    textAlign = TextAlign.Center,
                )
                Spacer(Modifier.height(6.dp))
                Text(
                    text = "${BlogData.formatBlogDate(post.date)} · ${post.readMin} dk okuma",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                )
            }

            Spacer(Modifier.height(20.dp))

            StajyeriCard {
                post.blocks.forEach { block ->
                    BlogBlockContent(block)
                }
            }

            Spacer(Modifier.height(16.dp))

            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(NavyDeep, RoundedCornerShape(Dimens.radiusXl))
                    .padding(Dimens.cardPadding),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(
                    text = "Sıradaki adımını at",
                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
                    color = OnDark,
                )
                Spacer(Modifier.height(4.dp))
                Text(
                    text = "Bu yazıdaki bilgileri kendi durumuna uyarlamak için araçlarımızı kullan.",
                    style = MaterialTheme.typography.bodySmall,
                    color = TextSoft,
                    textAlign = TextAlign.Center,
                )
                Spacer(Modifier.height(16.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                ) {
                    BlogCtaAction(
                        text = "Staj Patikamı Oluştur",
                        icon = Icons.Rounded.WorkspacePremium,
                        primary = true,
                        onClick = onOpenPatika,
                        modifier = Modifier.weight(1f),
                    )
                    BlogCtaAction(
                        text = "Alan Rehberleri",
                        icon = Icons.Rounded.MenuBook,
                        // Web'deki /meslek rehberi (iOS ile birebir aynı).
                        onClick = onOpenMeslekRehberi,
                        modifier = Modifier.weight(1f),
                    )
                    BlogCtaAction(
                        text = "İlanlara Göz At",
                        icon = Icons.Rounded.LocationOn,
                        onClick = onOpenJobs,
                        modifier = Modifier.weight(1f),
                    )
                }
            }

            Spacer(Modifier.height(24.dp))
            SectionHeader(title = "İlgili yazılar")
            Spacer(Modifier.height(10.dp))

            related.forEach { relatedPost ->
                StajyeriCard(onClick = { onOpenPost(relatedPost.slug) }) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(text = relatedPost.emoji, style = MaterialTheme.typography.titleLarge)
                        Spacer(Modifier.width(8.dp))
                        Text(
                            text = relatedPost.category,
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                            color = Primary,
                        )
                    }
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = relatedPost.title,
                        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                        color = TextStrong,
                    )
                    Spacer(Modifier.height(8.dp))
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(
                            text = "Oku",
                            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                            color = Primary,
                        )
                        Spacer(Modifier.width(4.dp))
                        Icon(
                            Icons.Rounded.ArrowForward,
                            contentDescription = null,
                            tint = Primary,
                            modifier = Modifier.size(16.dp),
                        )
                    }
                }
                Spacer(Modifier.height(10.dp))
            }

            Spacer(Modifier.height(16.dp))
        }
    }
}

@Composable
private fun BlogBlockContent(block: BlogBlock) {
    when (block.type) {
        BlogBlockType.HEADING -> {
            Text(
                text = block.text,
                style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold),
                color = TextStrong,
            )
            Spacer(Modifier.height(8.dp))
        }

        BlogBlockType.LIST -> {
            Row(
                modifier = Modifier.padding(vertical = 4.dp),
                verticalAlignment = Alignment.Top,
            ) {
                Icon(
                    Icons.Rounded.Check,
                    contentDescription = null,
                    tint = Primary,
                    modifier = Modifier.size(18.dp),
                )
                Spacer(Modifier.width(8.dp))
                Text(
                    text = block.text,
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextMuted,
                )
            }
        }

        BlogBlockType.NOTE -> {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(AccentSoft, RoundedCornerShape(Dimens.radiusLg))
                    .padding(12.dp),
                verticalAlignment = Alignment.Top,
            ) {
                Icon(
                    Icons.Rounded.AutoAwesome,
                    contentDescription = null,
                    tint = Accent,
                    modifier = Modifier.size(18.dp),
                )
                Spacer(Modifier.width(8.dp))
                Text(
                    text = block.text,
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextMuted,
                )
            }
            Spacer(Modifier.height(8.dp))
        }

        BlogBlockType.PARAGRAPH -> {
            Text(
                text = block.text,
                style = MaterialTheme.typography.bodyMedium,
                color = TextMuted,
            )
            Spacer(Modifier.height(10.dp))
        }
    }
}

@Composable
private fun BlogCtaAction(
    text: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    primary: Boolean = false,
) {
    val background = if (primary) Primary else PrimarySoft
    val content = if (primary) Surface else Primary
    Box(
        modifier = modifier
            .background(background, RoundedCornerShape(Dimens.radiusMd))
            .clickable { onClick() }
            .padding(horizontal = 8.dp, vertical = 12.dp),
        contentAlignment = Alignment.Center,
    ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = content,
                modifier = Modifier.size(18.dp),
            )
            Spacer(Modifier.height(4.dp))
            Text(
                text = text,
                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                color = content,
                textAlign = TextAlign.Center,
            )
        }
    }
}

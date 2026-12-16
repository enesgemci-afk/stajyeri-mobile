package com.stajyeri.android.ui.tools

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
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
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ArrowForward
import androidx.compose.material.icons.rounded.CalendarMonth
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.FilterList
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.ui.components.Dimens
import com.stajyeri.android.ui.components.PrimaryButton
import com.stajyeri.android.ui.components.SectionHeader
import com.stajyeri.android.ui.components.SoftBadge
import com.stajyeri.android.ui.components.StajyeriCard
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Accent
import com.stajyeri.android.ui.theme.Bg
import com.stajyeri.android.ui.theme.Border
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
fun BlogListScreen(
    onBack: () -> Unit,
    onOpenPost: (String) -> Unit,
) {
    val viewModel: BlogViewModel = viewModel(
        factory = viewModelFactory { initializer { BlogViewModel() } },
    )
    val state by viewModel.state.collectAsState()
    val filteredPosts = state.selectedCategory?.let { category ->
        BlogData.posts.filter { it.category == category }
    } ?: BlogData.posts
    val featured = filteredPosts.firstOrNull() ?: BlogData.posts.first()

    Scaffold(
        containerColor = Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = { StajyeriTopBar(title = "Kariyer Blogu", onBack = onBack) },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
                .verticalScroll(rememberScrollState()),
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(NavyDeep, RoundedCornerShape(bottomStart = 24.dp, bottomEnd = 24.dp))
                    .padding(horizontal = Dimens.screenPadding, vertical = 24.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Row(
                    modifier = Modifier
                        .background(PrimarySoft, RoundedCornerShape(Dimens.radiusXl))
                        .padding(horizontal = 12.dp, vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Icon(
                        Icons.Rounded.MenuBook,
                        contentDescription = null,
                        tint = Primary,
                        modifier = Modifier.size(18.dp),
                    )
                    Spacer(Modifier.width(6.dp))
                    Text(
                        text = "${BlogData.posts.size} rehber yazı · ${BlogData.totalReadMinutes} dk okuma",
                        style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
                        color = OnDark,
                    )
                }
                Spacer(Modifier.height(12.dp))
                Text(
                    text = "Kariyer Blogu",
                    style = MaterialTheme.typography.headlineMedium.copy(fontWeight = FontWeight.Bold),
                    color = OnDark,
                    textAlign = TextAlign.Center,
                )
                Spacer(Modifier.height(6.dp))
                Text(
                    text = "Ücret hakları, belgeler, sınavlar ve başvuru taktikleri — sade dille.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextSoft,
                    textAlign = TextAlign.Center,
                )
            }

            Column(
                modifier = Modifier.padding(
                    start = Dimens.screenPadding,
                    end = Dimens.screenPadding,
                    top = 16.dp,
                    bottom = 24.dp,
                ),
            ) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    BlogCategoryChip(
                        text = "Tümü",
                        count = BlogData.posts.size,
                        selected = state.selectedCategory == null,
                        onClick = { viewModel.clearCategory() },
                    )
                    BlogData.categories.forEach { category ->
                        BlogCategoryChip(
                            text = category.name,
                            count = BlogData.posts.count { it.category == category.name },
                            selected = state.selectedCategory == category.name,
                            onClick = { viewModel.toggleCategory(category.name) },
                        )
                    }
                }

                Spacer(Modifier.height(16.dp))

                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .background(NavyDeep, RoundedCornerShape(Dimens.radiusXl))
                        .clickable { onOpenPost(featured.slug) }
                        .padding(Dimens.cardPadding),
                ) {
                    SoftBadge(
                        text = "⭐ ÖNE ÇIKAN · ${featured.category}",
                        containerColor = PrimarySoft,
                        contentColor = Primary,
                    )
                    Spacer(Modifier.height(12.dp))
                    Text(
                        text = "${featured.emoji} ${featured.title}",
                        style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold),
                        color = OnDark,
                    )
                    Spacer(Modifier.height(8.dp))
                    Text(
                        text = featured.description,
                        style = MaterialTheme.typography.bodyMedium,
                        color = TextSoft,
                    )
                    Spacer(Modifier.height(16.dp))
                    PrimaryButton(
                        text = "Yazıyı Oku",
                        onClick = { onOpenPost(featured.slug) },
                        leadingIcon = Icons.Rounded.ArrowForward,
                    )
                    Spacer(Modifier.height(12.dp))
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                    ) {
                        BlogStat(value = BlogData.posts.size.toString(), label = "rehber yazı")
                        BlogStat(value = BlogData.totalReadMinutes.toString(), label = "dk toplam okuma")
                        BlogStat(value = BlogData.categories.size.toString(), label = "kategori")
                    }
                }

                Spacer(Modifier.height(20.dp))
                SectionHeader(
                    title = if (state.selectedCategory == null) {
                        "Tüm Yazılar"
                    } else {
                        state.selectedCategory.orEmpty()
                    },
                    actionText = if (state.selectedCategory != null) "Filtreyi temizle" else null,
                    onAction = if (state.selectedCategory != null) {
                        { viewModel.clearCategory() }
                    } else {
                        null
                    },
                )
                Spacer(Modifier.height(10.dp))

                filteredPosts.forEach { post ->
                    BlogPostCard(
                        post = post,
                        onClick = { onOpenPost(post.slug) },
                    )
                    Spacer(Modifier.height(10.dp))
                }
            }
        }
    }
}

@Composable
private fun BlogCategoryChip(
    text: String,
    count: Int,
    selected: Boolean,
    onClick: () -> Unit,
) {
    Row(
        modifier = Modifier
            .background(
                color = if (selected) PrimarySoft else Surface,
                shape = RoundedCornerShape(Dimens.radiusXl),
            )
            .clickable { onClick() }
            .padding(horizontal = 12.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Icon(
            Icons.Rounded.FilterList,
            contentDescription = null,
            tint = if (selected) Primary else TextSoft,
            modifier = Modifier.size(16.dp),
        )
        Spacer(Modifier.width(6.dp))
        Text(
            text = text,
            style = MaterialTheme.typography.labelMedium.copy(fontWeight = FontWeight.Bold),
            color = if (selected) Primary else TextStrong,
            maxLines = 1,
        )
        Spacer(Modifier.width(6.dp))
        Box(
            modifier = Modifier
                .background(
                    color = if (selected) Primary else Bg,
                    shape = CircleShape,
                )
                .padding(horizontal = 7.dp, vertical = 2.dp),
        ) {
            Text(
                text = count.toString(),
                style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                color = if (selected) Surface else TextSoft,
            )
        }
    }
}

@Composable
private fun BlogStat(value: String, label: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text(
            text = value,
            style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold),
            color = Primary,
        )
        Text(
            text = label,
            style = MaterialTheme.typography.labelSmall,
            color = TextSoft,
        )
    }
}

@Composable
private fun BlogPostCard(
    post: BlogPost,
    onClick: () -> Unit,
) {
    StajyeriCard(onClick = onClick) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(text = post.emoji, style = MaterialTheme.typography.headlineSmall)
            Spacer(Modifier.width(10.dp))
            SoftBadge(text = post.category)
            Spacer(Modifier.weight(1f))
            Icon(
                Icons.Rounded.ChevronRight,
                contentDescription = null,
                tint = Primary,
                modifier = Modifier.size(20.dp),
            )
        }
        Spacer(Modifier.height(8.dp))
        Text(
            text = post.title,
            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold),
            color = TextStrong,
        )
        Spacer(Modifier.height(6.dp))
        Text(
            text = post.description,
            style = MaterialTheme.typography.bodySmall,
            color = TextSoft,
            maxLines = 3,
            overflow = TextOverflow.Ellipsis,
        )
        Spacer(Modifier.height(10.dp))
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                Icons.Rounded.CalendarMonth,
                contentDescription = null,
                tint = TextSoft,
                modifier = Modifier.size(14.dp),
            )
            Spacer(Modifier.width(4.dp))
            Text(
                text = BlogData.formatBlogDate(post.date),
                style = MaterialTheme.typography.labelSmall,
                color = TextSoft,
            )
            Spacer(Modifier.width(12.dp))
            Icon(
                Icons.Rounded.Schedule,
                contentDescription = null,
                tint = TextSoft,
                modifier = Modifier.size(14.dp),
            )
            Spacer(Modifier.width(4.dp))
            Text(
                text = "${post.readMin} dk okuma",
                style = MaterialTheme.typography.labelSmall,
                color = TextSoft,
            )
        }
    }
}

package com.stajyeri.android.ui.jobs

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ClearAll
import androidx.compose.material.icons.rounded.FilterList
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.stajyeri.android.core.AppConstants
import com.stajyeri.android.rememberAppContainer
import com.stajyeri.android.ui.components.ChipFlow
import com.stajyeri.android.ui.components.EmptyState
import com.stajyeri.android.ui.components.ErrorState
import com.stajyeri.android.ui.components.FieldSelectDialog
import com.stajyeri.android.ui.components.JobCard
import com.stajyeri.android.ui.components.MarketplaceEmptyState
import com.stajyeri.android.ui.components.PickerField
import com.stajyeri.android.ui.components.SearchField
import com.stajyeri.android.ui.components.SecondaryButton
import com.stajyeri.android.ui.components.SkeletonBox
import com.stajyeri.android.ui.components.StajyeriTopBar
import com.stajyeri.android.ui.theme.Border
import com.stajyeri.android.ui.theme.Navy
import com.stajyeri.android.ui.theme.Primary
import com.stajyeri.android.ui.theme.TextSoft

@Composable
fun JobsScreen(
    initialQuery: String,
    onOpenJob: (String) -> Unit,
    onOpenFieldTest: () -> Unit = {},
    onOpenCv: () -> Unit = {},
    onOpenToolsHub: () -> Unit = {},
    onOpenPatika: () -> Unit = {},
    onOpenInterview: () -> Unit = {},
    onRequireLogin: () -> Unit = {},
    onQuickApply: (String) -> Unit = {},
) {
    val container = rememberAppContainer()
    val viewModel: JobsViewModel = viewModel(
        factory = viewModelFactory { initializer { JobsViewModel(container) } }
    )
    val state by viewModel.uiState.collectAsState()
    val filter by viewModel.filter.collectAsState()
    val districts by viewModel.districts.collectAsState()

    // Gerçek başvuru sayıları (§4.1.1) — kartlardaki sosyal kanıt.
    val applicantCounts by viewModel.applicantCounts.collectAsState()

    var filtersOpen by remember { mutableStateOf(false) }
    var fieldDialogOpen by remember { mutableStateOf(false) }

    LaunchedEffect(initialQuery) {
        if (initialQuery.isNotBlank()) {
            viewModel.updateFilter { it.copy(query = initialQuery) }
        }
    }

    Scaffold(
        containerColor = com.stajyeri.android.ui.theme.Bg,
        contentWindowInsets = WindowInsets(0, 0, 0, 0),
        topBar = {
            StajyeriTopBar(
                title = "Keşfet",
                actions = {
                    IconButton(
                        onClick = { filtersOpen = !filtersOpen },
                        modifier = Modifier.size(48.dp),
                    ) {
                        Icon(
                            Icons.Rounded.FilterList,
                            contentDescription = "Filtreleri göster/gizle",
                            tint = if (filter.hasActiveFilters) Primary else Navy,
                        )
                    }
                },
            )
        },
    ) { padding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding),
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp, vertical = 8.dp),
            ) {
                SearchField(
                    value = filter.query,
                    onValueChange = { query -> viewModel.updateFilter { it.copy(query = query) } },
                    placeholder = "İlan, işletme veya şehir ara",
                )
            }

            if (filtersOpen) {
                FilterPanel(
                    filter = filter,
                    districts = districts,
                    onFieldPicker = { fieldDialogOpen = true },
                    onFilterChange = { transform -> viewModel.updateFilter(transform) },
                    onClear = { viewModel.clearFilters() },
                )
            }

            when (val current = state) {
                is JobsUiState.Loading -> {
                    Column(
                        modifier = Modifier.padding(16.dp),
                        verticalArrangement = Arrangement.spacedBy(12.dp),
                    ) {
                        repeat(5) { SkeletonBox() }
                    }
                }

                is JobsUiState.Error -> {
                    ErrorState(message = current.message, onRetry = { viewModel.load() })
                }

                is JobsUiState.Success -> {
                    if (current.totalCount == 0) {
                        // Pazaryeri tamamen boş — on-boarding boş durumu.
                        MarketplaceEmptyState(
                            onOpenFieldTest = onOpenFieldTest,
                            onOpenCv = onOpenCv,
                            onOpenToolsHub = onOpenToolsHub,
                            onOpenPatika = onOpenPatika,
                            onOpenInterview = onOpenInterview,
                        )
                    } else if (current.jobs.isEmpty()) {
                        EmptyState(
                            icon = Icons.Rounded.Search,
                            title = "Sonuç bulunamadı",
                            description = "Aramanı veya filtrelerini değiştirerek tekrar deneyebilirsin.",
                            actionText = "Filtreleri Temizle",
                            onAction = { viewModel.clearFilters() },
                        )
                    } else {
                        LazyColumn(
                            modifier = Modifier.fillMaxSize(),
                            contentPadding = androidx.compose.foundation.layout.PaddingValues(
                                start = 16.dp,
                                end = 16.dp,
                                top = 8.dp,
                                bottom = 24.dp,
                            ),
                            verticalArrangement = Arrangement.spacedBy(12.dp),
                        ) {
                            item {
                                Text(
                                    text = "${current.jobs.size} ilan listeleniyor",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = TextSoft,
                                )
                            }
                            items(items = current.jobs, key = { it.id }) { job ->
                                JobCard(
                                    job = job,
                                    onClick = { onOpenJob(job.id) },
                                    onQuickApply = {
                                        // Misafir hızlı başvuruya basamaz → giriş daveti.
                                        if (container.sessionManager.isLoggedIn) {
                                            onQuickApply(job.id)
                                        } else {
                                            onRequireLogin()
                                        }
                                    },
                                    applicantCount = applicantCounts[job.id],
                                )
                            }
                        }
                    }
                }
            }
        }
    }

    if (fieldDialogOpen) {
        FieldSelectDialog(
            selected = filter.fields,
            multiSelect = true,
            onResult = { selected -> viewModel.updateFilter { it.copy(fields = selected) } },
            onDismiss = { fieldDialogOpen = false },
            title = "Meslek Alanı Seçimi",
        )
    }
}

@Composable
private fun FilterPanel(
    filter: JobFilter,
    districts: List<String>,
    onFieldPicker: () -> Unit,
    onFilterChange: ((JobFilter) -> JobFilter) -> Unit,
    onClear: () -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp)
            .height(360.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        // Meslek alanı — iki sekmeli seçim (MESEM / Üniversite)
        FilterSectionTitle("Meslek Alanı")
        SecondaryButton(
            text = if (filter.fields.isEmpty()) "Alan Seç (MESEM / Üniversite)" else "${filter.fields.size} alan seçildi",
            onClick = onFieldPicker,
        )
        if (filter.fields.isNotEmpty()) {
            ChipFlow(
                chips = filter.fields.toList(),
                selected = filter.fields,
                onToggle = { field ->
                    onFilterChange { it.copy(fields = it.fields - field) }
                },
            )
        }

        // Staj modeli (program_type — 5 değer)
        FilterSectionTitle("Staj Modeli")
        ChipFlow(
            chips = AppConstants.programTypes.map { it.shortLabel },
            selected = filter.programTypes.map { value ->
                AppConstants.programLabel(value)
            }.toSet(),
            onToggle = { label ->
                val value = AppConstants.programTypes.first { it.shortLabel == label }.value
                onFilterChange { current ->
                    val next = current.programTypes.toMutableSet()
                    if (!next.add(value)) next.remove(value)
                    current.copy(programTypes = next, district = null)
                }
            },
        )

        // Şehir + İlçe
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            PickerField(
                label = "Şehir",
                value = filter.city,
                options = AppConstants.turkeyCities,
                onValueChange = { city ->
                    onFilterChange { it.copy(city = city, district = null) }
                },
                modifier = Modifier.weight(1f),
            )
            PickerField(
                label = "İlçe",
                value = filter.district,
                options = districts,
                onValueChange = { district -> onFilterChange { it.copy(district = district) } },
                modifier = Modifier.weight(1f),
                placeholder = if (filter.city == null) "Önce şehir seç" else "Seçiniz",
            )
        }

        // Yayın tarihi
        FilterSectionTitle("Yayın Tarihi")
        ChipFlow(
            chips = DateRange.entries.map { it.label },
            selected = setOf(filter.dateRange.label),
            onToggle = { label ->
                val range = DateRange.entries.first { it.label == label }
                onFilterChange { it.copy(dateRange = range) }
            },
        )

        // Sıralama
        FilterSectionTitle("Sıralama")
        ChipFlow(
            chips = SortOrder.entries.map { it.label },
            selected = setOf(filter.sort.label),
            onToggle = { label ->
                val order = SortOrder.entries.first { it.label == label }
                onFilterChange { it.copy(sort = order) }
            },
        )

        SecondaryButton(
            text = "Filtreleri Temizle",
            onClick = onClear,
            leadingIcon = Icons.Rounded.ClearAll,
        )

        Spacer(Modifier.height(8.dp))
    }
}

@Composable
private fun FilterSectionTitle(text: String) {
    Text(
        text = text,
        style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
        color = Navy,
    )
}
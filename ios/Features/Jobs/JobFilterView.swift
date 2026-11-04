//
//  JobFilterView.swift
//  Stajyeri
//
//  Filtre sheet'i: serbest metin, meslek alanı (çoklu chip), staj modeli,
//  şehir, ilçe (şehir seçimine göre dinamik), yayın tarihi, sıralama.
//  Filtreleme istemci tarafında yapılır (API_CONTRACT.md §4.1).
//

import SwiftUI

struct JobFilterView: View {

    @Binding var filter: JobFilter
    let jobs: [JobPost]

    @Environment(\.dismiss) private var dismiss

    private let chipColumns = [
        GridItem(.adaptive(minimum: 110), spacing: AppSpacing.sm, alignment: .leading)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                    searchSection
                    fieldSection
                    programSection
                    citySection
                    dateSection
                    sortSection
                }
                .padding(AppSpacing.screen)
                .padding(.bottom, AppSpacing.xxxl)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) { footer }
            .navigationTitle("Filtrele")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(AppColor.textMuted)
                    }
                    .accessibilityLabel("Kapat")
                }
            }
        }
    }

    // MARK: - Serbest metin

    private var searchSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            sectionTitle("Ara")
            SearchField(placeholder: "İlan, meslek, işletme ara...",
                        text: Binding(
                            get: { filter.searchText },
                            set: { filter.searchText = $0 }
                        ))
        }
    }

    // MARK: - Meslek alanı (çoklu seçim, iki sekme: MESEM / Üniversite)

    private var fieldSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack {
                sectionTitle("Meslek Alanı")
                Spacer()
                if !filter.selectedFields.isEmpty {
                    Button("Temizle") { filter.selectedFields.removeAll() }
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                        .frame(minHeight: 44)
                }
            }

            FieldTabChips(selection: Binding(
                get: { filter.selectedFields },
                set: { filter.selectedFields = $0 }
            ))

            if !filter.selectedFields.isEmpty {
                Text("\(filter.selectedFields.count) alan seçildi")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
            }
        }
    }

    // MARK: - Staj modeli

    private var programSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            sectionTitle("Staj Modeli")
            LazyVGrid(columns: chipColumns, spacing: AppSpacing.sm) {
                ChipView(title: "Tümü", isSelected: filter.programType == nil) {
                    filter.programType = nil
                }
                ForEach(AppConstants.programTypes) { program in
                    ChipView(title: program.shortLabel,
                             isSelected: filter.programType == program.value) {
                        filter.programType = (filter.programType == program.value) ? nil : program.value
                    }
                }
            }
        }
    }

    // MARK: - Şehir + İlçe

    private var citySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            sectionTitle("Şehir")

            HStack(spacing: AppSpacing.md) {
                Menu {
                    Button("Tümü") { selectCity(nil) }
                    ForEach(AppConstants.turkeyCities, id: \.self) { city in
                        Button(city) { selectCity(city) }
                    }
                } label: {
                    menuLabel(text: filter.city ?? "Tüm şehirler")
                }
                .accessibilityLabel("Şehir seçin")

                Menu {
                    Button("Tümü") { filter.district = nil }
                    ForEach(districtOptions, id: \.self) { district in
                        Button(district) { filter.district = district }
                    }
                } label: {
                    menuLabel(text: filter.district ?? "Tüm ilçeler")
                }
                .disabled(filter.city == nil)
                .accessibilityLabel("İlçe seçin")
            }

            if filter.city == nil {
                Text("İlçe listesi şehir seçtikten sonra görünür.")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
            }
        }
    }

    // MARK: - Yayın tarihi

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            sectionTitle("Yayın Tarihi")
            LazyVGrid(columns: chipColumns, spacing: AppSpacing.sm) {
                ForEach(JobFilter.DateRange.allCases) { range in
                    ChipView(title: range.rawValue, isSelected: filter.dateRange == range) {
                        filter.dateRange = range
                    }
                }
            }
        }
    }

    // MARK: - Sıralama

    private var sortSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            sectionTitle("Sıralama")
            LazyVGrid(columns: chipColumns, spacing: AppSpacing.sm) {
                ForEach(JobFilter.SortOrder.allCases) { order in
                    ChipView(title: order.rawValue, isSelected: filter.sortOrder == order) {
                        filter.sortOrder = order
                    }
                }
            }
        }
    }

    // MARK: - Alt butonlar

    private var footer: some View {
        HStack(spacing: AppSpacing.md) {
            SecondaryButton(title: "Temizle") {
                filter.reset()
            }
            .frame(maxWidth: 130)

            PrimaryButton(title: "Sonuçları Göster (\(resultCount))") {
                dismiss()
            }
        }
        .padding(AppSpacing.screen)
        .background(AppColor.surface)
        .overlay(
            Rectangle()
                .fill(AppColor.border)
                .frame(height: 1),
            alignment: .top
        )
    }

    // MARK: - Yardımcılar

    private var resultCount: Int {
        filter.apply(to: jobs).count
    }

    private var districtOptions: [String] {
        JobFilter.districts(for: filter.city, in: jobs)
    }

    private func selectCity(_ city: String?) {
        filter.city = city
        filter.district = nil
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .fontSectionTitle()
            .foregroundColor(AppColor.navy)
    }

    private func menuLabel(text: String) -> some View {
        HStack {
            Text(text)
                .fontBody()
                .foregroundColor(AppColor.textStrong)
                .lineLimit(1)
            Spacer()
            Image(systemName: "chevron.down")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(AppColor.textFaint)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .background(AppColor.surface)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .cornerRadius(AppRadius.md)
    }
}

struct JobFilterView_Previews: PreviewProvider {
    static var previews: some View {
        JobFilterView(filter: .constant(JobFilter()), jobs: [])
    }
}
//
//  FieldPicker.swift
//  Stajyeri
//
//  Alan seçimi bileşenleri — constants.json'daki `fieldTabs` yapısına göre
//  "Meslek Alanı (MESEM)" ve "Üniversite Stajı" ayrı gruplar/sekmeler halinde
//  gösterilir.
//

import SwiftUI

// MARK: - Tekli seçim (Profil / CV formları)

/// İki sekmeli alan seçici — seçilen değer tek bir string döndürür.
struct FieldPickerField: View {
    let label: String
    @Binding var selection: String
    var placeholder: String = "Alanınızı seçin"

    @State private var showSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textMuted)

            Button {
                showSheet = true
            } label: {
                HStack {
                    Text(selection.isEmpty ? placeholder : selection)
                        .fontBody()
                        .foregroundColor(selection.isEmpty ? AppColor.textFaint : AppColor.textStrong)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppColor.textFaint)
                }
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .background(AppColor.bg)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(AppColor.border, lineWidth: 1)
                )
                .cornerRadius(AppRadius.md)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .accessibilityValue(selection.isEmpty ? placeholder : selection)
        }
        .sheet(isPresented: $showSheet) {
            FieldPickerSheet(selection: $selection, allowsClear: true)
        }
    }
}

/// Alan seçim sayfası — iki sekme (MESEM / Üniversite) + arama.
struct FieldPickerSheet: View {
    @Binding var selection: String
    var allowsClear: Bool = true

    @Environment(\.dismiss) private var dismiss
    @State private var selectedTabKey = AppConstants.fieldTabs.first?.key ?? "mesem"
    @State private var searchText = ""

    private let columns = [
        GridItem(.adaptive(minimum: 150), spacing: AppSpacing.sm, alignment: .leading)
    ]

    private var currentTab: AppConstants.FieldTab {
        AppConstants.fieldTabs.first { $0.key == selectedTabKey } ?? AppConstants.fieldTabs[0]
    }

    private var visibleFields: [String] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return currentTab.fields }
        return currentTab.fields.filter { $0.matches(searchQuery: query) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: AppSpacing.md) {
                Picker("Grup", selection: $selectedTabKey) {
                    ForEach(AppConstants.fieldTabs) { tab in
                        Text(shortLabel(for: tab)).tag(tab.key)
                    }
                }
                .pickerStyle(.segmented)

                SearchField(placeholder: "Alan ara...", text: $searchText)

                if visibleFields.isEmpty {
                    EmptyStateView(icon: "magnifyingglass",
                                   title: "Alan bulunamadı",
                                   message: "Farklı bir arama deneyin.")
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: AppSpacing.sm) {
                            ForEach(visibleFields, id: \.self) { field in
                                ChipView(title: field, isSelected: selection == field) {
                                    selection = field
                                    dismiss()
                                }
                            }
                        }
                        .padding(.vertical, AppSpacing.sm)
                    }
                }
            }
            .padding(AppSpacing.screen)
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle("Alan Seç")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if allowsClear {
                        Button("Temizle") {
                            selection = ""
                            dismiss()
                        }
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                        .frame(minHeight: 44)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") { dismiss() }
                        .fontMeta()
                        .foregroundColor(AppColor.textMuted)
                        .frame(minHeight: 44)
                }
            }
        }
    }

    private func shortLabel(for tab: AppConstants.FieldTab) -> String {
        tab.key == "mesem" ? "MESEM" : "Üniversite"
    }
}

// MARK: - Çoklu seçim (İlan filtreleri)

/// İki sekmeli çoklu alan seçimi — chip seçimi `selection` içinde tutulur.
struct FieldTabChips: View {
    @Binding var selection: Set<String>

    @State private var selectedTabKey = AppConstants.fieldTabs.first?.key ?? "mesem"

    private let columns = [
        GridItem(.adaptive(minimum: 110), spacing: AppSpacing.sm, alignment: .leading)
    ]

    private var currentTab: AppConstants.FieldTab {
        AppConstants.fieldTabs.first { $0.key == selectedTabKey } ?? AppConstants.fieldTabs[0]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Picker("Grup", selection: $selectedTabKey) {
                ForEach(AppConstants.fieldTabs) { tab in
                    Text(tab.key == "mesem" ? "MESEM" : "Üniversite").tag(tab.key)
                }
            }
            .pickerStyle(.segmented)

            LazyVGrid(columns: columns, spacing: AppSpacing.sm) {
                ForEach(currentTab.fields, id: \.self) { field in
                    ChipView(title: field, isSelected: selection.contains(field)) {
                        if selection.contains(field) {
                            selection.remove(field)
                        } else {
                            selection.insert(field)
                        }
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Meslek alanı seçimi, iki grup")
    }
}
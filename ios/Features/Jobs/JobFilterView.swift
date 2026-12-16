//
//  JobFilterView.swift
//  Stajyeri
//
//  Filtreler — YER SABİTLİĞİ SÖZLEŞMESİ §5: filtre sayısı AZ (4) →
//  hata payı düşük. Yalnızca: meslek alanı, staj modeli, şehir, ilçe.
//  Her satır ListRow düzeninde: solda ikon, ortada etiket,
//  sağda seçili değer + ok. Alt sabit çubuk: Temizle · Uygula.
//  Filtreleme istemci tarafında yapılır (API_CONTRACT.md §4.1).
//
//  Tasarım sözleşmesi:
//    • Teal = eylem/seçili, gri = pasif.
//    • Kutu/çizgi yerine ListGroup + boşluk.
//    • İkincil aksiyon (iş uyarısı) CollapsibleSection ile gizlenir.
//

import SwiftUI

struct JobFilterView: View {

    @Binding var filter: JobFilter
    let jobs: [JobPost]

    @Environment(\.dismiss) private var dismiss

    @State private var showFieldSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    introSection
                    filtersSection
                    alertSection
                }
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.bottomBar)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                bottomBar
            }
            .navigationTitle("Filtreler")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(AppColor.textMuted)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel("Kapat")
                }
            }
            .sheet(isPresented: $showFieldSheet) {
                fieldSheet
            }
        }
    }

    // MARK: - Kısa açıklama

    private var introSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            Text("4 filtre")
                .fontTag()
                .foregroundColor(AppColor.textSoft)

            Text("Meslek alanı, staj modeli, şehir ve ilçe ile listeyi daralt. Şu an \(resultCount) ilan listeleniyor.")
                .fontBody()
                .foregroundColor(AppColor.textMuted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Filtre satırları

    private var filtersSection: some View {
        ListGroup(header: "Filtreler",
                  footer: filter.city == nil
                    ? "İlçe listesi şehir seçtikten sonra görünür."
                    : nil) {
            // 1) Meslek alanı — MESEM / Üniversite sekmeleri (çoklu seçim)
            Button {
                showFieldSheet = true
            } label: {
                ListRow(icon: "square.grid.2x2",
                        iconColor: AppColor.primary,
                        iconBackground: AppColor.primarySoft,
                        title: "Meslek Alanı",
                        subtitle: "MESEM / Üniversite",
                        value: fieldValueText)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Meslek alanı seç")
            .accessibilityValue(fieldValueText)

            ListDivider()

            // 2) Staj modeli — 5 program tipi
            Menu {
                Button("Tümü") { filter.programType = nil }
                ForEach(AppConstants.programTypes) { program in
                    Button(program.shortLabel) { filter.programType = program.value }
                }
            } label: {
                ListRow(icon: "calendar.badge.clock",
                        iconColor: AppColor.info,
                        iconBackground: AppColor.info.opacity(0.12),
                        title: "Staj Modeli",
                        subtitle: "5 program tipi",
                        value: programValueText)
            }
            .accessibilityLabel("Staj modeli seç")
            .accessibilityValue(programValueText)

            ListDivider()

            // 3) Şehir — 81 il
            Menu {
                Button("Tümü") { selectCity(nil) }
                ForEach(AppConstants.turkeyCities, id: \.self) { city in
                    Button(city) { selectCity(city) }
                }
            } label: {
                ListRow(icon: "mappin.and.ellipse",
                        iconColor: AppColor.accent,
                        iconBackground: AppColor.accentSoft,
                        title: "Şehir",
                        subtitle: "81 il",
                        value: filter.city ?? "Tümü")
            }
            .accessibilityLabel("Şehir seç")
            .accessibilityValue(filter.city ?? "Tümü")

            ListDivider()

            // 4) İlçe — şehir seçimine göre dinamik
            Menu {
                Button("Tümü") { filter.district = nil }
                ForEach(districtOptions, id: \.self) { district in
                    Button(district) { filter.district = district }
                }
            } label: {
                ListRow(icon: "map",
                        iconColor: filter.city == nil ? AppColor.textSoft : AppColor.primary,
                        iconBackground: filter.city == nil ? AppColor.fill : AppColor.primarySoft,
                        title: "İlçe",
                        subtitle: filter.city == nil ? "Önce şehir seç" : "\(districtOptions.count) ilçe",
                        value: filter.district ?? "Tümü",
                        titleColor: filter.city == nil ? AppColor.textSoft : AppColor.textStrong)
            }
            .disabled(filter.city == nil)
            .accessibilityLabel("İlçe seç")
            .accessibilityValue(filter.district ?? "Tümü")
        }
    }

    // MARK: - Meslek alanı seçim sheet'i (MESEM / Üniversite sekmeleri)

    private var fieldSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("İlgilendiğin alanları seç. Birden fazla alan seçebilirsin.")
                        .fontBody()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, AppSpacing.xxs)

                    FieldTabChips(selection: Binding(
                        get: { filter.selectedFields },
                        set: { filter.selectedFields = $0 }
                    ))

                    if !filter.selectedFields.isEmpty {
                        Text("\(filter.selectedFields.count) alan seçildi")
                            .fontMeta()
                            .foregroundColor(AppColor.primary)
                            .padding(.horizontal, AppSpacing.xxs)
                    }
                }
                .padding(AppSpacing.screen)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle("Meslek Alanı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Temizle") { filter.selectedFields.removeAll() }
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                        .frame(minHeight: 44)
                        .accessibilityLabel("Meslek alanı seçimini temizle")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") { showFieldSheet = false }
                        .fontMeta()
                        .foregroundColor(AppColor.textMuted)
                        .frame(minHeight: 44)
                }
            }
        }
    }

    // MARK: - İş uyarısı (kademeli açılım — 3-4 aksiyon kuralı)

    private var alertSection: some View {
        CollapsibleSection(title: "İş uyarısı — bu aramayı kaydet",
                           systemImage: "bell.badge") {
            JobAlertToggle(fieldName: filter.selectedFields.sorted().first,
                           city: filter.city)
        }
    }

    // MARK: - Alt sabit çubuk: Temizle · Uygula

    private var bottomBar: some View {
        BottomActionBar {
            Button {
                filter.reset()
            } label: {
                Text("Temizle")
                    .fontAppButton()
                    .foregroundColor(AppColor.textMuted)
                    .frame(minWidth: 96, minHeight: 48)
                    .background(AppColor.fill2)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Filtreleri temizle")

            BarPrimaryButton(title: "Uygula") {
                dismiss()
            }
        }
    }

    // MARK: - Yardımcılar

    private var resultCount: Int {
        filter.apply(to: jobs).count
    }

    private var fieldValueText: String {
        filter.selectedFields.isEmpty ? "Tümü" : "\(filter.selectedFields.count) alan"
    }

    private var programValueText: String {
        guard let programType = filter.programType else { return "Tümü" }
        return AppConstants.programType(for: programType)?.shortLabel ?? "Tümü"
    }

    private var districtOptions: [String] {
        JobFilter.districts(for: filter.city, in: jobs)
    }

    private func selectCity(_ city: String?) {
        filter.city = city
        filter.district = nil
    }
}

// MARK: - "Bu aramayı kaydet" anahtarı

/// Filtre ekranındaki iş uyarısı anahtarı.
/// Açınca `job_alerts` tablosuna yazar: POST /rest/v1/job_alerts
/// { student_id, field_name, city } — student_id = SessionManager.shared.studentProfileId.
/// 23505 (duplicate) gelirse PATCH /rest/v1/job_alerts?student_id=eq.<id> ile güncellenir.
struct JobAlertToggle: View {

    let fieldName: String?
    let city: String?

    @State private var isOn = false
    @State private var isSaving = false
    @State private var statusText: String?

    private let favoriteService = FavoriteService()

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Toggle(isOn: Binding(
                get: { isOn },
                set: { newValue in
                    isOn = newValue
                    Task { await persist(enabled: newValue) }
                }
            )) {
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text("Bu aramayı kaydet")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                    Text("Kriterlerine uygun yeni ilan geldiğinde haber verelim.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(AppColor.primary)
            .disabled(isSaving)
            .accessibilityLabel("Bu aramayı kaydet")

            if let statusText {
                Text(statusText)
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        .task {
            await loadCurrent()
        }
    }

    // MARK: - Kayıt durumu

    @MainActor
    private func loadCurrent() async {
        guard SessionManager.shared.userId != nil else {
            statusText = "Uyarı kaydetmek için giriş yapmalısın."
            return
        }
        let scope = SessionManager.shared.favoritesScope
        if let alert = try? await favoriteService.fetchAlert(scope: scope) {
            isOn = (alert.fieldName != nil || alert.city != nil)
        }
    }

    @MainActor
    private func persist(enabled: Bool) async {
        guard SessionManager.shared.userId != nil else {
            statusText = enabled
                ? "Uyarı kaydetmek için giriş yapmalısın."
                : "Uyarı kapatmak için giriş yapmalısın."
            isOn = !enabled
            return
        }

        isSaving = true
        defer { isSaving = false }

        let scope = SessionManager.shared.favoritesScope
        do {
            if enabled {
                _ = try await favoriteService.saveAlert(scope: scope, fieldName: fieldName, city: city)
                statusText = "Uyarı kaydedildi. Yeni ilanlarda haber vereceğiz."
            } else {
                try await favoriteService.deleteAlert(scope: scope)
                statusText = "Uyarı kapatıldı."
            }
        } catch {
            statusText = JobListViewModel.message(for: error)
            isOn = !enabled
        }
    }
}

struct JobFilterView_Previews: PreviewProvider {
    static var previews: some View {
        JobFilterView(filter: .constant(JobFilter()), jobs: [])
    }
}
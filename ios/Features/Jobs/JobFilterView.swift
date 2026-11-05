//
//  JobFilterView.swift
//  Stajyeri
//
//  Filtre sayfası — YER SABİTLİĞİ SÖZLEŞMESİ §5: filtre sayısı AZ (4) →
//  hata payı düşük. Yalnızca: meslek alanı, staj modeli, şehir, ilçe.
//  Dibinde "Bu aramayı kaydet" anahtarı (JobAlertToggle → job_alerts).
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
                    fieldSection
                    programSection
                    citySection
                    districtSection
                    alertSection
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
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel("Kapat")
                }
            }
        }
    }

    // MARK: - 1) Meslek alanı (çoklu seçim, iki sekme: MESEM / Üniversite)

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
                        .accessibilityLabel("Meslek alanı seçimini temizle")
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

    // MARK: - 2) Staj modeli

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

    // MARK: - 3) Şehir

    private var citySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            sectionTitle("Şehir")

            Menu {
                Button("Tümü") { selectCity(nil) }
                ForEach(AppConstants.turkeyCities, id: \.self) { city in
                    Button(city) { selectCity(city) }
                }
            } label: {
                menuLabel(text: filter.city ?? "Tüm şehirler")
            }
            .accessibilityLabel("Şehir seçin")
            .accessibilityValue(filter.city ?? "Tüm şehirler")
        }
    }

    // MARK: - 4) İlçe (şehir seçimine göre dinamik)

    private var districtSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            sectionTitle("İlçe")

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
            .accessibilityValue(filter.district ?? "Tüm ilçeler")

            if filter.city == nil {
                Text("İlçe listesi şehir seçtikten sonra görünür.")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
            }
        }
    }

    // MARK: - İş uyarısı (dip)

    private var alertSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            sectionTitle("İş Uyarısı")
            JobAlertToggle(fieldName: filter.selectedFields.sorted().first,
                           city: filter.city)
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
            .foregroundColor(AppColor.textStrong)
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

// MARK: - "Bu aramayı kaydet" anahtarı

/// Filtre ekranının dibindeki iş uyarısı anahtarı.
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
        guard let studentId = SessionManager.shared.studentProfileId else {
            statusText = "Uyarı kaydetmek için giriş yapmalısın."
            return
        }
        if let alert = try? await favoriteService.fetchAlert(studentId: studentId) {
            isOn = (alert.fieldName != nil || alert.city != nil)
        }
    }

    @MainActor
    private func persist(enabled: Bool) async {
        isSaving = true
        defer { isSaving = false }

        do {
            if enabled {
                _ = try await favoriteService.saveAlert(fieldName: fieldName, city: city)
                statusText = "Uyarı kaydedildi. Yeni ilanlarda haber vereceğiz."
            } else {
                guard let studentId = SessionManager.shared.studentProfileId else {
                    statusText = "Uyarı kapatmak için giriş yapmalısın."
                    return
                }
                try await favoriteService.deleteAlert(studentId: studentId)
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
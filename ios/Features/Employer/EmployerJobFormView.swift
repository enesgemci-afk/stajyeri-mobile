//
//  EmployerJobFormView.swift
//  Stajyeri
//
//  İlan ekleme / düzenleme formu.
//
//  Alanlar web `app/ilan-ver/page.tsx` ile aynı kümede:
//  başlık, alan, program tipi, il, ilçe, kontenjan, servis, yemek, ücret, açıklama.
//

import SwiftUI

struct EmployerJobFormView: View {

    let jobId: String?

    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = EmployerJobFormViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                if let error = viewModel.errorMessage {
                    NoticeBanner(text: error, style: .danger, icon: "exclamationmark.triangle.fill")
                }

                if viewModel.isLoading {
                    VStack(spacing: AppSpacing.sm) {
                        SkeletonBlock(height: 40)
                        SkeletonBlock(height: 40)
                        SkeletonBlock(height: 120)
                    }
                } else {
                    formCard
                    benefitsCard
                    publishCard
                }
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle(viewModel.isEdit ? "İlanı Düzenle" : "Yeni İlan")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load(jobId: jobId) }
        .onChange(of: viewModel.didSave) { saved in
            if saved { dismiss() }
        }
    }

    // MARK: - İlan bilgileri

    private var formCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text("İlan bilgileri")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)

                AppTextField(label: "İlan başlığı *",
                             placeholder: "Örn: Bilişim Teknolojileri Çırak Stajı",
                             text: $viewModel.title)

                AppPickerField(label: "Meslek alanı",
                               options: AppConstants.allFields,
                               selection: $viewModel.fieldName,
                               placeholder: "Seçiniz")

                AppPickerField(label: "Program tipi",
                               options: AppConstants.programTypes.map { $0.shortLabel },
                               selection: Binding(
                                get: { AppConstants.programTypeLabel(viewModel.programType) },
                                set: { selected in
                                    if let type = AppConstants.programTypes.first(where: { $0.shortLabel == selected }) {
                                        viewModel.programType = type.value
                                    }
                                }
                               ),
                               placeholder: "Seçiniz")

                HStack(spacing: AppSpacing.sm) {
                    AppTextField(label: "İl *",
                                 placeholder: "İstanbul",
                                 text: $viewModel.city)
                    AppTextField(label: "İlçe *",
                                 placeholder: "Kadıköy",
                                 text: $viewModel.district)
                }

                AppTextField(label: "Kontenjan *",
                             placeholder: "1",
                             text: $viewModel.quota,
                             keyboardType: .numberPad)

                AppTextField(label: "Ücret bilgisi (opsiyonel)",
                             placeholder: "Örn: Asgari ücretin %30'u + yol/prim",
                             text: $viewModel.wageInfo)

                AppTextField(label: "İlan açıklaması",
                             placeholder: "İşletmenizde stajyerin yapacağı işler, çalışma saatleri ve beklentiler…",
                             text: $viewModel.description)
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - İmkânlar

    private var benefitsCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Toggle(isOn: $viewModel.hasShuttle) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Servis")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(AppColor.textStrong)
                        Text("Stajyerlere servis hizmeti sunuyorsunuz")
                            .font(.system(size: 12))
                            .foregroundColor(AppColor.textSoft)
                    }
                }
                .tint(AppColor.primary)

                Toggle(isOn: $viewModel.hasLunch) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Öğle yemeği")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(AppColor.textStrong)
                        Text("Stajyerlere öğle yemeği sağlanıyor")
                            .font(.system(size: 12))
                            .foregroundColor(AppColor.textSoft)
                    }
                }
                .tint(AppColor.primary)

                Toggle(isOn: $viewModel.isActive) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("İlanı yayında tut")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(AppColor.textStrong)
                        Text("Kapalıyken ilan öğrencilere gösterilmez")
                            .font(.system(size: 12))
                            .foregroundColor(AppColor.textSoft)
                    }
                }
                .tint(AppColor.primary)
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Yayınla

    private var publishCard: some View {
        VStack(spacing: AppSpacing.md) {
            PrimaryButton(title: viewModel.isEdit ? "Değişiklikleri kaydet" : "İlanı yayınla",
                         isLoading: viewModel.isSaving,
                         isEnabled: !viewModel.isSaving) {
                viewModel.save()
            }

            NoticeBanner(text: "İlanınız yayınlandığında uygun alan ve şehirdeki öğrenciler anında görür. İlan bilgilerini 3308 sayılı Kanun'a uygun şekilde giriniz.",
                         style: .primary,
                         icon: "info.circle")
        }
        .padding(.horizontal, AppSpacing.md)
    }
}

struct EmployerJobFormView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            EmployerJobFormView(jobId: nil)
        }
    }
}

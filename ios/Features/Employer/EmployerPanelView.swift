//
//  EmployerPanelView.swift
//  Stajyeri
//
//  İşveren Paneli — iki taraflı pazaryerinin işveren tarafı.
//
//  Sekmeler: İlanlar · Başvurular · Şirket.
//  Ekran aksiyon kuralı (3-4) korunur: her sekmede tek birincil eylem vardır.
//

import SwiftUI

struct EmployerPanelView: View {

    @Environment(\.openURL) private var openURL
    @StateObject private var viewModel = EmployerPanelViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                if let notice = viewModel.notice {
                    NoticeBanner(text: notice,
                                style: notice.contains("güncellenemiyor") ? .warning : .primary,
                                icon: notice.contains("güncellenemiyor") ? "exclamationmark.triangle.fill" : "info.circle")
                }

                if let warning = viewModel.roleWarning {
                    NoticeBanner(text: warning, style: .warning, icon: "exclamationmark.triangle.fill")
                }

                tabPicker

                if viewModel.isLoading {
                    VStack(spacing: AppSpacing.sm) {
                        SkeletonBlock(height: 90)
                        SkeletonBlock(height: 90)
                    }
                } else if let error = viewModel.errorMessage {
                    ErrorStateView(message: error) {
                        Task { await viewModel.load() }
                    }
                } else {
                    switch viewModel.tab {
                    case .jobs: jobsSection
                    case .applications: applicationsSection
                    case .company: companySection
                    }
                }
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("İşveren Paneli")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
    }

    // MARK: - Sekmeler

    private var tabPicker: some View {
        HStack(spacing: 4) {
            ForEach(EmployerPanelViewModel.Tab.allCases) { entry in
                let selected = viewModel.tab == entry
                Button {
                    viewModel.tab = entry
                } label: {
                    HStack(spacing: 4) {
                        Text(entry.title)
                            .font(.system(size: 13, weight: selected ? .black : .medium))
                        if entry == .applications, viewModel.pendingCount > 0 {
                            Text("\(viewModel.pendingCount)")
                                .font(.system(size: 11, weight: .black))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(AppColor.accent)
                                .foregroundColor(AppColor.onBrand)
                                .clipShape(Capsule())
                        }
                    }
                    .foregroundColor(selected ? AppColor.primary : AppColor.textSoft)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selected ? AppColor.primarySoft : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
            }
        }
        .padding(4)
        .background(AppColor.surface)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(AppColor.border, lineWidth: 1)
        )
        .cornerRadius(AppRadius.md)
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - İlanlar

    @ViewBuilder
    private var jobsSection: some View {
        if viewModel.company == nil {
            CardView {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Önce şirket bilgilerini kaydedin")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                    Text("İlan yayınlamak için şirket adı, il ve ilçe bilgisi gerekir.")
                        .fontMeta()
                        .foregroundColor(AppColor.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, AppSpacing.md)
        } else if viewModel.jobs.isEmpty {
            VStack(spacing: AppSpacing.md) {
                EmptyStateView(icon: "briefcase.fill",
                               title: "Henüz ilanınız yok",
                               message: "İlk staj ilanınızı yayınlayın — öğrenciler sizi görsün.")

                NavigationLink {
                    EmployerJobFormView(jobId: nil)
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("İlan ver")
                            .fontAppButton()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(AppColor.primary)
                    .foregroundColor(AppColor.onBrand)
                    .cornerRadius(AppRadius.md)
                }
                .buttonStyle(PressableStyle())
            }
            .padding(.horizontal, AppSpacing.md)
        } else {
            VStack(spacing: AppSpacing.sm) {
                ForEach(viewModel.jobs) { job in
                    jobCard(job)
                }

                NavigationLink {
                    EmployerJobFormView(jobId: nil)
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Yeni ilan ver")
                            .fontAppButton()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 48)
                    .background(AppColor.primary)
                    .foregroundColor(AppColor.onBrand)
                    .cornerRadius(AppRadius.md)
                }
                .buttonStyle(PressableStyle())
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }

    private func jobCard(_ job: EmployerJob) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(job.title)
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("\(job.city ?? "") / \(job.district ?? "") · \(AppConstants.programTypeLabel(job.programType))")
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                            .lineLimit(1)
                    }
                    Spacer(minLength: AppSpacing.xs)
                    BadgeView(text: job.isActive == false ? "Pasif" : "Yayında",
                             style: job.isActive == false ? .neutral : .success)
                }

                HStack(spacing: AppSpacing.lg) {
                    miniInfo("Kontenjan", "\(job.quota ?? 1)")
                    miniInfo("Servis", job.hasShuttle == true ? "Var" : "Yok")
                    miniInfo("Yemek", job.hasLunch == true ? "Var" : "Yok")
                }

                if let wage = job.wageInfo, !wage.isEmpty {
                    Text("Ücret: \(wage)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppColor.primary)
                }

                HStack(spacing: AppSpacing.xs) {
                    NavigationLink {
                        EmployerJobFormView(jobId: job.id)
                    } label: {
                        smallAction(icon: "pencil", title: "Düzenle",
                                    color: AppColor.primary, background: AppColor.primarySoft)
                    }
                    .buttonStyle(PressableStyle())

                    Button {
                        viewModel.deleteJob(job)
                    } label: {
                        smallAction(icon: "trash", title: "Sil",
                                    color: AppColor.danger, background: AppColor.danger.opacity(0.14))
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
    }

    // MARK: - Başvurular

    @ViewBuilder
    private var applicationsSection: some View {
        if viewModel.company == nil {
            NoticeBanner(text: "Başvuruları görmek için önce şirket bilgilerini kaydedin.",
                         style: .primary,
                         icon: "info.circle")
                .padding(.horizontal, AppSpacing.md)
        } else if viewModel.applications.isEmpty {
            EmptyStateView(icon: "tray.fill",
                           title: "Henüz başvuru yok",
                           message: "İlanınız yayınlandığında başvurular burada görünecek.")
                .padding(.horizontal, AppSpacing.md)
        } else {
            VStack(spacing: AppSpacing.sm) {
                NoticeBanner(text: "Başvuru durumunu güncellemek için işveren paneli web üzerinden kullanılır; bu cihazda durum değişikliği veritabanı yetkisi olmadığı için uygulanamaz.",
                             style: .warning,
                             icon: "exclamationmark.triangle.fill")

                ForEach(viewModel.applications) { application in
                    applicationCard(application)
                }
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }

    private func applicationCard(_ application: EmployerApplication) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(application.studentName)
                            .fontCardTitle()
                            .foregroundColor(AppColor.textStrong)
                        Text(application.jobPosts?.title ?? "")
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                            .lineLimit(1)
                    }
                    Spacer(minLength: AppSpacing.xs)
                    StatusBadge(text: application.statusText,
                                color: statusColor(application.status))
                }

                Text("\(application.studentProfiles?.fieldName ?? "") · \(application.studentProfiles?.educationLevel ?? "")")
                    .fontMeta()
                    .foregroundColor(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true)

                if let phone = application.phone, !phone.isEmpty {
                    HStack(spacing: 6) {
                        Image(systemName: "phone.fill")
                            .font(.system(size: 11))
                            .foregroundColor(AppColor.primary)
                        Text(phone)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AppColor.primary)
                    }
                }

                if let message = application.message, !message.isEmpty {
                    Text(message)
                        .fontMeta()
                        .foregroundColor(AppColor.textMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Text(application.createdText)
                    .font(.system(size: 11))
                    .foregroundColor(AppColor.textSoft)

                HStack(spacing: AppSpacing.xs) {
                    Button {
                        viewModel.setStatus(application, status: "approved")
                    } label: {
                        smallAction(icon: "checkmark.circle.fill", title: "Olumlu",
                                    color: AppColor.success, background: AppColor.success.opacity(0.14))
                    }
                    .buttonStyle(PressableStyle())

                    Button {
                        viewModel.setStatus(application, status: "rejected")
                    } label: {
                        smallAction(icon: "xmark.circle.fill", title: "Olumsuz",
                                    color: AppColor.danger, background: AppColor.danger.opacity(0.14))
                    }
                    .buttonStyle(PressableStyle())
                }

                Button {
                    if let url = AppConstants.publicURL(path: "/isveren/basvurular") {
                        openURL(url)
                    }
                } label: {
                    Text("Web işveren panelinde aç")
                        .font(.system(size: 13, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 44)
                        .background(AppColor.surface)
                        .foregroundColor(AppColor.textStrong)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                .stroke(AppColor.border, lineWidth: 1)
                        )
                        .cornerRadius(AppRadius.md)
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    // MARK: - Şirket

    private var companySection: some View {
        CompanyProfileForm(viewModel: viewModel)
            .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Yardımcılar

    private func miniInfo(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(AppColor.textSoft)
            Text(value)
                .font(.system(size: 12, weight: .black))
                .foregroundColor(AppColor.textStrong)
        }
    }

    private func smallAction(icon: String, title: String, color: Color, background: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
            Text(title)
                .font(.system(size: 13, weight: .bold))
        }
        .foregroundColor(color)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(background)
        .cornerRadius(AppRadius.md)
    }

    private func statusColor(_ status: String?) -> Color {
        switch status {
        case "approved": return AppColor.success
        case "rejected": return AppColor.danger
        default: return AppColor.amber
        }
    }
}

// MARK: - Şirket profili formu

struct CompanyProfileForm: View {

    @ObservedObject var viewModel: EmployerPanelViewModel

    @State private var companyName = ""
    @State private var city = ""
    @State private var district = ""
    @State private var taxNumber = ""
    @State private var industrialZone = ""
    @State private var website = ""
    @State private var hasMasterTrainer = false
    @State private var loadedId: String?

    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "building.2.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                    Text(viewModel.company == nil ? "Şirket profili oluştur" : "Şirket profili")
                        .fontCardTitle()
                        .foregroundColor(AppColor.textStrong)
                }

                AppTextField(label: "Şirket adı *",
                             placeholder: "Örn: Eren Otomotiv Ltd. Şti.",
                             text: $companyName)

                AppTextField(label: "İl *",
                             placeholder: "İstanbul",
                             text: $city)

                AppTextField(label: "İlçe *",
                             placeholder: "Kadıköy",
                             text: $district)

                AppTextField(label: "Vergi numarası (opsiyonel)",
                             placeholder: "1234567890",
                             text: $taxNumber)

                AppTextField(label: "Sanayi bölgesi (opsiyonel)",
                             placeholder: "Örn: Gebze OSB",
                             text: $industrialZone)

                AppTextField(label: "Web sitesi (opsiyonel)",
                             placeholder: "örn: www.sirketiniz.com",
                             text: $website,
                             keyboardType: .URL)

                Toggle(isOn: $hasMasterTrainer) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Usta öğretici")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(AppColor.textStrong)
                        Text("İşletmede eğitim verecek usta öğretici mevcut")
                            .font(.system(size: 12))
                            .foregroundColor(AppColor.textSoft)
                    }
                }
                .tint(AppColor.primary)

                PrimaryButton(title: viewModel.company == nil
                              ? "Şirket bilgilerini kaydet"
                              : "Şirket bilgilerini güncelle") {
                    viewModel.saveCompany(companyName: companyName,
                                          city: city,
                                          district: district,
                                          taxNumber: taxNumber,
                                          industrialZone: industrialZone,
                                          hasMasterTrainer: hasMasterTrainer,
                                          website: website)
                }
            }
        }
        .onAppear(perform: loadIfNeeded)
        .onChange(of: viewModel.company?.id) { _ in loadIfNeeded() }
    }

    private func loadIfNeeded() {
        guard let company = viewModel.company, loadedId != company.id else { return }
        loadedId = company.id
        companyName = company.companyName ?? ""
        city = company.city ?? ""
        district = company.district ?? ""
        taxNumber = company.taxNumber ?? ""
        industrialZone = company.industrialZone ?? ""
        website = company.website ?? ""
        hasMasterTrainer = company.hasMasterTrainer == true
    }
}

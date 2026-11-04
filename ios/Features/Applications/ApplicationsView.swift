//
//  ApplicationsView.swift
//  Stajyeri
//
//  Başvurularım — durum rozetleri (API_CONTRACT.md §2):
//  pending → "İncelemede" (amber), approved → "Olumlu" (emerald),
//  rejected → "Olumsuz" (kırmızı). "fulfilled" YOKTUR.
//  Onaylı başvurulardan Staj Defteri'ne erişilir.
//

import SwiftUI

struct ApplicationsView: View {

    @StateObject private var viewModel = ApplicationsViewModel()

    var body: some View {
        NavigationStack {
            content
                .background(AppColor.bg.ignoresSafeArea())
                .navigationTitle("Başvurularım")
                .jobDetailDestination()
                .task {
                    await viewModel.loadIfNeeded()
                }
        }
    }

    // MARK: - İçerik (loading / empty / error)

    @ViewBuilder
    private var content: some View {
        switch viewModel.loadState {
        case .idle, .loading:
            ScrollView {
                LazyVStack(spacing: AppSpacing.md) {
                    ForEach(0..<4, id: \.self) { _ in
                        SkeletonBlock(height: 130, cornerRadius: AppRadius.lg)
                    }
                }
                .padding(AppSpacing.screen)
            }

        case .failed(let message):
            ScrollView {
                ErrorStateView(message: message) {
                    Task { await viewModel.load() }
                }
                .padding(.top, AppSpacing.xxxl)
            }

        case .loaded(let applications):
            if applications.isEmpty {
                ScrollView {
                    EmptyStateView(
                        icon: "doc.text",
                        title: "Henüz başvurun yok",
                        message: "İlanlara göz at ve sana uygun staja hemen başvur."
                    )
                    .padding(.top, AppSpacing.xxxl)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: AppSpacing.md) {
                        ForEach(applications) { application in
                            applicationCard(application)
                        }
                    }
                    .padding(AppSpacing.screen)
                    .padding(.bottom, AppSpacing.xxxl)
                }
                .refreshable {
                    await viewModel.load()
                }
            }
        }
    }

    // MARK: - Başvuru kartı

    private func applicationCard(_ application: Application) -> some View {
        let job = application.jobPosts

        return CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(alignment: .top, spacing: AppSpacing.md) {
                    CompanyLogoView(logoUrl: job?.companyDetails?.logoUrl,
                                    logoColor: job?.companyDetails?.logoColor,
                                    initial: job?.companyDetails?.initial ?? "S",
                                    size: 44)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(job?.title ?? "İlan")
                            .fontCardTitle()
                            .foregroundColor(AppColor.navy)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(job?.companyName ?? "")
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                    }

                    Spacer(minLength: 0)
                }

                HStack(spacing: AppSpacing.sm) {
                    BadgeView(text: application.statusText,
                              style: statusStyle(application.status),
                              systemImage: statusIcon(application.status))

                    if application.guardianStatus == "pending" {
                        BadgeView(text: "Veli onayı bekleniyor", style: .warning, systemImage: "person.2")
                    }
                    if application.isResponded {
                        BadgeView(text: "İşveren yanıt verdi", style: .success, systemImage: "checkmark.bubble")
                    }
                }

                HStack {
                    IconLabel(systemName: "calendar", text: "Başvuru: \(application.createdText)")
                    Spacer()
                    if let job {
                        IconLabel(systemName: "mappin.and.ellipse", text: job.locationText)
                    }
                }

                // Aksiyonlar
                HStack(spacing: AppSpacing.md) {
                    if let job {
                        NavigationLink(value: job) {
                            actionLabel(icon: "briefcase", text: "İlanı Gör")
                        }
                        .buttonStyle(.plain)
                    }

                    if application.isApproved {
                        NavigationLink {
                            StajDefterView(application: application)
                        } label: {
                            actionLabel(icon: "book.closed", text: "Defteri Aç", highlighted: true)
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer(minLength: 0)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(job?.title ?? "İlan") başvurusu, durum: \(application.statusText)")
    }

    private func actionLabel(icon: String, text: String, highlighted: Bool = false) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
            Text(text)
                .fontMeta()
        }
        .padding(.horizontal, AppSpacing.md)
        .frame(minHeight: 44)
        .background(highlighted ? AppColor.primarySoft : AppColor.bg)
        .foregroundColor(highlighted ? AppColor.primary : AppColor.textMuted)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(highlighted ? AppColor.primarySoft20 : AppColor.border, lineWidth: 1)
        )
        .cornerRadius(AppRadius.md)
    }

    // MARK: - Durum stilleri (web → lib/appStatus.ts)

    private func statusStyle(_ status: String?) -> BadgeView.Style {
        switch status {
        case "approved": return .success
        case "rejected": return .danger
        default: return .warning
        }
    }

    private func statusIcon(_ status: String?) -> String {
        switch status {
        case "approved": return "checkmark.circle"
        case "rejected": return "xmark.circle"
        default: return "clock"
        }
    }
}

struct ApplicationsView_Previews: PreviewProvider {
    static var previews: some View {
        ApplicationsView()
            .environmentObject(SessionManager.shared)
    }
}
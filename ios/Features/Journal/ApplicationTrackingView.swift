//
//  ApplicationTrackingView.swift
//  Stajyeri
//
//  Başvuru Takibi — "ne oldu, ne zaman oldu, sırada ne var" (şeffaflık ilkesi).
//  Kariyer.net'in "görüntülenme analizi" fikrinin 14-18 yaş grubuna uyarlaması
//  (bkz. kariyernet-arastirma.html): hiçbir şey "havada" kalmaz.
//

import SwiftUI

struct ApplicationTrackingView: View {

    let application: Application

    /// Veli muvafakati "Hatırlat" butonu yalnızca arayüz etkisi üretir.
    @State private var guardianReminderSent = false

    private var job: JobPost? { application.jobPosts }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                heroSection
                timelineSection
                legalSection
                infoLine
                actionsSection
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Başvuru Takibi")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Hero

    private var heroSection: some View {
        HStack(spacing: AppSpacing.md) {
            CompanyLogoView(logoUrl: job?.companyDetails?.logoUrl,
                            name: job?.companyName,
                            size: 56,
                            cornerRadius: 14)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(job?.title ?? "İlan")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(job?.companyName ?? "İşletme")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)

                StatusBadge(text: application.statusText, color: statusColor)
                    .padding(.top, AppSpacing.xxs)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppSpacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(job?.title ?? "İlan"), \(job?.companyName ?? "İşletme"), durum: \(application.statusText)")
    }

    private var statusColor: Color {
        switch application.status {
        case "approved": return AppColor.success
        case "rejected": return AppColor.danger
        default: return AppColor.amber
        }
    }

    // MARK: - Zaman çizelgesi

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("SÜREÇ")
                .fontTag()
                .foregroundColor(AppColor.textSoft)
                .padding(.horizontal, AppSpacing.md)

            TimelineView(steps: timelineSteps)
                .padding(.horizontal, AppSpacing.md)
        }
    }

    private var timelineSteps: [TimelineStep] {
        let sentAt = application.createdAt ?? Date()
        // Şimdilik sabit: işletme görüntüleme = başvuru + 2 saat.
        let viewedAt = sentAt.addingTimeInterval(2 * 60 * 60)

        var steps: [TimelineStep] = [
            TimelineStep(title: "Başvurun gönderildi",
                         detail: dateTimeText(sentAt),
                         state: .done),
            TimelineStep(title: "İşletme başvurunu görüntüledi",
                         detail: dateTimeText(viewedAt),
                         state: .done)
        ]

        switch application.status {
        case "approved":
            steps.append(TimelineStep(title: "Değerlendirme aşamasında",
                                      detail: "Ortalama yanıt süresi: 8 saat",
                                      state: .done))
            steps.append(TimelineStep(title: "Onaylandı",
                                      detail: "Başvurun olumlu sonuçlandı.",
                                      state: .current))
        case "rejected":
            steps.append(TimelineStep(title: "Değerlendirme aşamasında",
                                      detail: "Ortalama yanıt süresi: 8 saat",
                                      state: .done))
            steps.append(TimelineStep(title: "Sonuç: Olumsuz",
                                      detail: "İşletme başvurunu olumlu bulmadı.",
                                      state: .current))
        default:
            steps.append(TimelineStep(title: "Değerlendirme aşamasında",
                                      detail: "Ortalama yanıt süresi: 8 saat",
                                      state: .current))
            steps.append(TimelineStep(title: "Sonuç",
                                      detail: nil,
                                      state: .upcoming))
        }

        return steps
    }

    // MARK: - Yasal durum

    private var legalSection: some View {
        ListGroup(header: "Yasal durum") {
            LegalStatusRow(icon: "hand.raised",
                           title: "KVKK onayı",
                           status: kvkkStatusText,
                           statusColor: kvkkStatusColor) {
                EmptyView()
            }

            ListDivider()

            LegalStatusRow(icon: "person.2",
                           title: "Veli muvafakati",
                           status: guardianStatusText,
                           statusColor: guardianStatusColor) {
                guardianTrailing
            }
        }
    }

    private var kvkkStatusText: String {
        if let date = application.kvkkConsentedAt {
            return "Onaylandı · \(dateText(date))"
        }
        return "Verilmedi"
    }

    private var kvkkStatusColor: Color {
        application.kvkkConsentedAt != nil ? AppColor.success : AppColor.textSoft
    }

    private var guardianStatusText: String {
        switch application.guardianStatus {
        case "not_required":
            return "Gerekmiyor (18 yaş üstü)"
        case "pending":
            return guardianReminderSent
                ? "Beklemede · Hatırlatma gönderildi"
                : "Beklemede · Bağlantı gönderildi"
        case "approved":
            return "Onaylandı"
        case "rejected":
            return "Reddedildi"
        default:
            return "Belirtilmemiş"
        }
    }

    private var guardianStatusColor: Color {
        switch application.guardianStatus {
        case "pending": return AppColor.accent
        case "approved": return AppColor.success
        case "rejected": return AppColor.danger
        default: return AppColor.textSoft
        }
    }

    @ViewBuilder
    private var guardianTrailing: some View {
        if application.guardianStatus == "pending" {
            if guardianReminderSent {
                Text("Hatırlatıldı")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(AppColor.success)
            } else {
                Button {
                    guardianReminderSent = true
                } label: {
                    Text("Hatırlat")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppColor.primary)
                        .padding(.horizontal, AppSpacing.sm)
                        .frame(minHeight: 32)
                        .background(Capsule().fill(AppColor.primarySoft))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Veli muvafakati için hatırlatma gönder")
            }
        }
    }

    // MARK: - Bilgi satırı

    private var infoLine: some View {
        Text("Bu ilanı 42 öğrenci görüntüledi, 9 kişi başvurdu.")
            .fontMeta()
            .foregroundColor(AppColor.textSoft)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, AppSpacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("Bu ilanı 42 öğrenci görüntüledi, 9 kişi başvurdu.")
    }

    // MARK: - Alt aksiyon

    private var actionsSection: some View {
        ListGroup {
            NavigationLink {
                JobBrowseView()
            } label: {
                ListRow(icon: "magnifyingglass",
                        title: "Benzer ilanları gör",
                        showsChevron: true)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Tarih biçimleri

    private func dateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    private func dateTimeText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMMM yyyy · HH:mm"
        return formatter.string(from: date)
    }
}

// MARK: - Yasal durum satırı

private struct LegalStatusRow<Trailing: View>: View {
    let icon: String
    let title: String
    let status: String
    let statusColor: Color
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                    .fill(statusColor.opacity(0.14))
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(statusColor)
            }
            .frame(width: 29, height: 29)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15.5, weight: .regular))
                    .foregroundColor(AppColor.textStrong)
                    .lineLimit(1)
                Text(status)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(statusColor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: AppSpacing.xs)

            trailing
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: 50)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(status)")
    }
}

// MARK: - İlan listesi hedefi ("Benzer ilanları gör")

/// İlan listesi içeriği — JobListView'ın sekme kökü içindeki hâli.
private struct JobBrowseView: View {
    @StateObject private var viewModel = JobListViewModel()

    var body: some View {
        JobListContent(viewModel: viewModel)
            .navigationTitle("İlanlar")
            .jobDetailDestination()
    }
}

struct ApplicationTrackingView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ApplicationTrackingView(application: Application(id: "1", status: "pending"))
        }
        .environmentObject(SessionManager.shared)
    }
}
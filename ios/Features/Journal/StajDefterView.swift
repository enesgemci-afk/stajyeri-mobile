//
//  StajDefterView.swift
//  Stajyeri
//
//  Staj Defteri — **Kontrol Merkezi**.
//  Hero (şirket + durum), kontrol kartı (eksik gün · ilerleme · hedef saat),
//  günlük listesi ve alt sabit "Yeni Gün Ekle" eylem çubuğu.
//
//  Android `ui/staj/StajEntriesScreen.kt` ile **birebir** aynı sıra ve
//  metinler. Sözleşme: `shared/JOURNAL_RULES.md`, API_CONTRACT.md §4.9.
//

import SwiftUI
import UIKit

struct StajDefterView: View {

    let application: Application

    @StateObject private var viewModel: StajDefterViewModel

    @State private var duplicateWarning: String?
    @State private var showShareSheet = false
    @State private var shareReport = ""
    @State private var targetSaveTask: Task<Void, Never>?

    init(application: Application) {
        self.application = application
        _viewModel = StateObject(wrappedValue: StajDefterViewModel(application: application))
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    heroSection
                    controlSection
                    noticeSection
                    entriesSection
                }
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.bottomBar)
            }

            toastOverlay
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Staj Defteri")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .task {
            await viewModel.loadIfNeeded()
        }
        .sheet(isPresented: $viewModel.showEditor) {
            editorSheet
        }
        .sheet(isPresented: $showShareSheet) {
            ActivityView(activityItems: [shareReport])
        }
        .onChange(of: viewModel.targetInput) { newValue in
            handleTargetInputChange(newValue)
        }
        .onChange(of: viewModel.toastMessage) { newValue in
            guard let newValue else { return }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 2_600_000_000)
                if viewModel.toastMessage == newValue {
                    viewModel.toastMessage = nil
                }
            }
        }
        .alert("Bilgi", isPresented: Binding(
            get: { viewModel.message != nil },
            set: { if !$0 { viewModel.message = nil } }
        )) {
            Button("Tamam", role: .cancel) { viewModel.message = nil }
        } message: {
            Text(viewModel.message ?? "")
        }
    }

    // MARK: - Hero (şirket + durum)

    private var heroSection: some View {
        HStack(spacing: AppSpacing.md) {
            CompanyLogoView(logoUrl: application.jobPosts?.companyDetails?.logoUrl,
                            name: application.jobPosts?.companyName,
                            size: 56,
                            cornerRadius: 14)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(application.jobPosts?.title ?? "Staj")
                    .fontCardTitle()
                    .foregroundColor(AppColor.textStrong)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(application.jobPosts?.companyName ?? "İşletme")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)

                StatusBadge(text: application.statusText, color: statusColor)
                    .padding(.top, AppSpacing.xxs)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppSpacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(application.jobPosts?.title ?? "Staj"), \(application.jobPosts?.companyName ?? "İşletme"), durum: \(application.statusText)")
    }

    private var statusColor: Color {
        switch application.status {
        case "approved": return AppColor.success
        case "rejected": return AppColor.danger
        default: return AppColor.amber
        }
    }

    // MARK: - Kontrol merkezi

    private var controlSection: some View {
        JournalControlCard(
            analysis: viewModel.analysis,
            targetInput: $viewModel.targetInput,
            onWriteDay: { day in
                viewModel.openNew(on: day)
            },
            onWriteToday: {
                viewModel.openNew(on: Date())
            },
            onToggleExcused: { day in
                viewModel.toggleExcused(day)
            },
            onCopyWeek: {
                copyWeeklyReport()
            },
            onShareAll: {
                shareFullReport()
            }
        )
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Bilgi notu

    private var noticeSection: some View {
        VStack(spacing: AppSpacing.xs) {
            NoticeBanner(
                text: ErrorTexts.stajEntryDailyNotice,
                style: .primary,
                icon: "book.closed"
            )

            if !viewModel.canAddEntry {
                NoticeBanner(
                    text: ErrorTexts.stajEntryOnlyApproved,
                    style: .warning,
                    icon: "exclamationmark.triangle.fill"
                )
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }

    // MARK: - Günlükler (ListGroup satırları)

    @ViewBuilder
    private var entriesSection: some View {
        switch viewModel.loadState {
        case .idle, .loading:
            VStack(spacing: AppSpacing.md) {
                ForEach(0..<3, id: \.self) { _ in
                    SkeletonBlock(height: 76, cornerRadius: AppRadius.lg)
                }
            }
            .padding(.horizontal, AppSpacing.md)

        case .failed(let message):
            ErrorStateView(message: message) {
                Task { await viewModel.load() }
            }

        case .loaded(let items):
            if items.isEmpty {
                EmptyStateView(
                    icon: "book.closed",
                    title: "Defterin henüz boş",
                    message: viewModel.canAddEntry
                        ? ErrorTexts.stajEntryEmptyHint
                        : ErrorTexts.stajEntryEmptyHintBlocked
                )
            } else {
                ListGroup(header: "Günlükler",
                          footer: "\(items.count) gün kayıtlı · Toplam \(viewModel.totalHours) saat") {
                    ForEach(items) { entry in
                        JournalRow(entry: entry,
                                   isEditable: viewModel.canAddEntry,
                                   onEdit: { viewModel.openEdit(entry) },
                                   onDelete: { Task { await viewModel.delete(entry) } })
                        if entry.id != items.last?.id {
                            ListDivider()
                        }
                    }
                }
            }
        }
    }

    // MARK: - Alt sabit eylem çubuğu

    private var bottomBar: some View {
        BottomActionBar {
            BarPrimaryButton(title: "Yeni Gün Ekle",
                             isEnabled: viewModel.canAddEntry) {
                duplicateWarning = nil
                viewModel.openNew()
            }
        }
    }

    // MARK: - Yeni gün / düzenle formu (sheet)

    private var editorSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    if let duplicateWarning {
                        NoticeBanner(text: duplicateWarning,
                                     style: .warning,
                                     icon: "exclamationmark.triangle.fill")
                            .padding(.horizontal, AppSpacing.md)
                    }

                    ListGroup(header: "Gün bilgileri",
                              footer: "Aynı güne ikinci kayıt eklenemez.") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Tarih")
                                .fontMeta()
                                .foregroundColor(AppColor.textMuted)

                            DatePicker("Tarih",
                                       selection: $viewModel.entryDate,
                                       displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .frame(minHeight: 44)
                                .accessibilityLabel("Tarih seçin")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(AppSpacing.md)

                        ListDivider()

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Yapılan İş *")
                                .fontMeta()
                                .foregroundColor(AppColor.textMuted)

                            TextEditor(text: $viewModel.workDone)
                                .fontBody()
                                .foregroundColor(AppColor.textStrong)
                                .frame(minHeight: 140)
                                .padding(AppSpacing.xs)
                                .background(AppColor.bg)
                                .cornerRadius(AppRadius.md)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                        .stroke(AppColor.border, lineWidth: 1)
                                )
                                .accessibilityLabel("Yapılan iş")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(AppSpacing.md)

                        ListDivider()

                        AppTextField(label: "Saat (isteğe bağlı)",
                                     placeholder: "Örn. 8",
                                     text: $viewModel.hoursText,
                                     keyboardType: .numberPad)
                            .padding(AppSpacing.md)
                    }
                }
                .padding(.vertical, AppSpacing.lg)
                .padding(.bottom, AppSpacing.bottomBar)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle(viewModel.editingEntry == nil ? "Yeni Gün" : "Kaydı Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                BottomActionBar {
                    BarPrimaryButton(title: viewModel.editingEntry == nil ? "Günü Kaydet" : "Kaydı Güncelle",
                                     isLoading: viewModel.isSaving) {
                        saveTapped()
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") { viewModel.showEditor = false }
                        .fontMeta()
                        .foregroundColor(AppColor.textMuted)
                        .frame(minHeight: 44)
                }
            }
        }
    }

    // MARK: - Kaydet

    /// Kaydet — aynı güne ikinci kayıt isteğini sunucuya ulaşmadan önce yakalar.
    private func saveTapped() {
        if viewModel.editingEntry == nil {
            let key = StajEntry.dateFormatter.string(from: viewModel.entryDate)
            if viewModel.entries.contains(where: { $0.entryDate == key }) {
                duplicateWarning = "Bu gün için zaten kayıt var. Mevcut kaydı düzenleyebilirsin."
                return
            }
        }
        duplicateWarning = nil
        Task { await viewModel.save() }
    }

    // MARK: - Rapor eylemleri

    private func copyWeeklyReport() {
        let report = viewModel.buildWeeklyReport()
        guard !report.isEmpty else {
            viewModel.toastMessage = "Bu haftanın özeti için kayıt yok."
            return
        }
        UIPasteboard.general.string = report
        viewModel.toastMessage = "Haftalık özet panoya kopyalandı."
    }

    private func shareFullReport() {
        let report = viewModel.buildFullReport()
        guard !report.isEmpty else {
            viewModel.toastMessage = "Paylaşılacak defter kaydı yok."
            return
        }
        shareReport = report
        showShareSheet = true
    }

    // MARK: - Hedef saat (local-first)

    private func handleTargetInputChange(_ newValue: String) {
        let digits = newValue.filter { $0.isNumber }
        if digits != newValue {
            viewModel.targetInput = digits
        }
        targetSaveTask?.cancel()
        targetSaveTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            viewModel.setTargetHours(Int(digits))
        }
    }

    // MARK: - Toast

    @ViewBuilder
    private var toastOverlay: some View {
        if let message = viewModel.toastMessage {
            Text(message)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AppColor.onBrand)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, 10)
                .background(AppColor.primary)
                .clipShape(Capsule())
                .padding(.horizontal, AppSpacing.md)
                .padding(.bottom, AppSpacing.bottomBar)
                .shadow(color: AppColor.navyDeep.opacity(0.18), radius: 10, y: 4)
                .transition(.opacity)
                .accessibilityAddTraits(.isStaticText)
        }
    }
}

// MARK: - Günlük satırı

private struct JournalRow: View {
    let entry: StajEntry
    let isEditable: Bool
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            // Sol: gün + ay
            VStack(spacing: 2) {
                Text(dayMonthText)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppColor.primary)
                    .lineLimit(1)
                Text(weekdayText)
                    .fontTag()
                    .foregroundColor(AppColor.textSoft)
                    .lineLimit(1)
            }
            .frame(width: 52, alignment: .leading)
            .accessibilityHidden(true)

            // Orta: "Ne yaptın" özeti
            Text(entry.workDone ?? "")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(AppColor.textStrong)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: AppSpacing.xs)

            // Sağ: saat
            Text(hoursText)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .lineLimit(1)

            if isEditable {
                Menu {
                    Button {
                        onEdit()
                    } label: {
                        Label("Düzenle", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        onDelete()
                    } label: {
                        Label("Sil", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(AppColor.textMuted)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("\(dayMonthText) kaydı işlemleri")
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: 50)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.dateText): \(entry.workDone ?? ""), \(hoursText)")
    }

    /// "4 Kas"
    private var dayMonthText: String {
        guard let date = entry.date else { return entry.entryDate ?? "—" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }

    /// "Çarşamba"
    private var weekdayText: String {
        guard let date = entry.date else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }

    private var hoursText: String {
        guard let hours = entry.hours else { return "—" }
        return "\(hours) sa"
    }
}

// MARK: - Paylaşım sheet'i

/// iOS aktivite denetleyicisi (Defteri Paylaş → paylaşım sheet'i).
private struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct StajDefterView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            StajDefterView(application: Application(id: "1"))
        }
        .environmentObject(SessionManager.shared)
    }
}

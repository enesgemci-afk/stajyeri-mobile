//
//  StajDefterView.swift
//  Stajyeri
//
//  Staj Defteri: hero (şirket + durum), günlük ListGroup satırları ve
//  alt sabit "Yeni Gün Ekle" eylem çubuğu. API_CONTRACT.md §4.9.
//
//  Tasarım sözleşmesi:
//    • Teal = eylem, yeşil = onay, turuncu = dikkat, gri = pasif.
//    • Kutu/çizgi yerine ListGroup + boşluk.
//    • Yeni gün formu sheet içinde; UNIQUE(application_id, entry_date)
//      ihlali için "Bu gün için zaten kayıt var." uyarısı gösterilir.
//

import SwiftUI

struct StajDefterView: View {

    let application: Application

    @StateObject private var viewModel: StajDefterViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var duplicateWarning: String?

    init(application: Application) {
        self.application = application
        _viewModel = StateObject(wrappedValue: StajDefterViewModel(application: application))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                heroSection
                statsSection
                noticeSection
                entriesSection
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.bottomBar)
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

    // MARK: - İstatistikler

    private var statsSection: some View {
        HStack(spacing: AppSpacing.xs) {
            statBox(value: "\(viewModel.entries.count)", label: "Kayıtlı Gün")
            statBox(value: "\(viewModel.totalHours)", label: "Toplam Saat")
            statBox(value: dayMonthText(Date()), label: "Bugün")
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private func statBox(value: String, label: String) -> some View {
        VStack(spacing: AppSpacing.xxs) {
            Text(value)
                .font(AppFont.font(size: 17, weight: .semibold))
                .foregroundColor(AppColor.textStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColor.fill2)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    // MARK: - Bilgi notu

    private var noticeSection: some View {
        NoticeBanner(
            text: "3308 sayılı Kanun gereği staj defterini günlük olarak doldur. Her gün için yapılan işi yaz; aynı güne ikinci kayıt eklenemez.",
            style: .primary,
            icon: "book.closed"
        )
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
                        ? "Her staj gününde yaptığın işi kaydet; staj sonunda defterin hazır olsun."
                        : "Yalnızca onaylı (Olumlu) başvurular için defter tutulabilir."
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

    // MARK: - Tarih biçimleri

    private func dayMonthText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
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
                    .font(AppFont.font(size: 15, weight: .bold))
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

struct StajDefterView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            StajDefterView(application: Application(id: "1"))
        }
        .environmentObject(SessionManager.shared)
    }
}
//
//  StajDefterView.swift
//  Stajyeri
//
//  Staj Defteri: günlük listesi + yeni gün ekle / düzenle / sil.
//  Başvurularım ekranındaki "Defteri Aç" ile açılır (yalnızca "Olumlu"
//  başvurular). API_CONTRACT.md §4.9.
//

import SwiftUI

struct StajDefterView: View {

    let application: Application

    @StateObject private var viewModel: StajDefterViewModel
    @Environment(\.dismiss) private var dismiss

    init(application: Application) {
        self.application = application
        _viewModel = StateObject(wrappedValue: StajDefterViewModel(application: application))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                summaryCard
                noticeSection
                entriesSection
            }
            .padding(AppSpacing.screen)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Staj Defteri")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    viewModel.openNew()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(viewModel.canAddEntry ? AppColor.primary : AppColor.textFaint)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .disabled(!viewModel.canAddEntry)
                .accessibilityLabel("Yeni gün ekle")
            }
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

    // MARK: - Özet kartı

    private var summaryCard: some View {
        CardView(padding: AppSpacing.xl) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(spacing: AppSpacing.md) {
                    CompanyLogoView(logoUrl: application.jobPosts?.companyDetails?.logoUrl,
                                    logoColor: application.jobPosts?.companyDetails?.logoColor,
                                    initial: application.jobPosts?.companyDetails?.initial ?? "S",
                                    size: 48)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(application.jobPosts?.title ?? "Staj")
                            .fontCardTitle()
                            .foregroundColor(AppColor.navy)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(application.jobPosts?.companyName ?? "")
                            .fontMeta()
                            .foregroundColor(AppColor.textSoft)
                    }

                    Spacer(minLength: 0)
                }

                HStack(spacing: AppSpacing.lg) {
                    summaryItem(value: "\(viewModel.entries.count)", label: "Kayıtlı Gün")
                    summaryItem(value: "\(viewModel.totalHours)", label: "Toplam Saat")
                    BadgeView(text: "Onaylı Staj", style: .success, systemImage: "checkmark.seal")
                }
            }
        }
    }

    private func summaryItem(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .fontSectionTitle()
                .foregroundColor(AppColor.primary)
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    // MARK: - Bilgi notu

    private var noticeSection: some View {
        NoticeBanner(
            text: "3308 sayılı Kanun gereği staj defterinizi günlük olarak doldurun. Her gün için yapılan işi yazın; aynı güne ikinci kayıt eklenemez.",
            style: .primary,
            icon: "book.closed"
        )
    }

    // MARK: - Günlük listesi

    @ViewBuilder
    private var entriesSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack {
                SectionHeader(title: "Günlükler")
                Spacer()
                if viewModel.canAddEntry {
                    Button {
                        viewModel.openNew()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "plus.circle.fill")
                            Text("Yeni Gün")
                        }
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                    }
                    .frame(minHeight: 44)
                    .accessibilityLabel("Yeni gün ekle")
                }
            }

            switch viewModel.loadState {
            case .idle, .loading:
                VStack(spacing: AppSpacing.md) {
                    ForEach(0..<3, id: \.self) { _ in
                        SkeletonBlock(height: 84, cornerRadius: AppRadius.lg)
                    }
                }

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
                    VStack(spacing: AppSpacing.md) {
                        ForEach(items) { entry in
                            entryCard(entry)
                        }
                    }
                }
            }
        }
    }

    private func entryCard(_ entry: StajEntry) -> some View {
        CardView(padding: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.dateText)
                            .fontCardTitle()
                            .foregroundColor(AppColor.navy)
                        if let hours = entry.hours {
                            IconLabel(systemName: "clock", text: "\(hours) saat", tint: AppColor.textSoft)
                        }
                    }

                    Spacer(minLength: 0)

                    if viewModel.canAddEntry {
                        Menu {
                            Button {
                                viewModel.openEdit(entry)
                            } label: {
                                Label("Düzenle", systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                Task { await viewModel.delete(entry) }
                            } label: {
                                Label("Sil", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(AppColor.textMuted)
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .accessibilityLabel("Kayıt işlemleri")
                    }
                }

                Text(entry.workDone ?? "")
                    .fontBody()
                    .foregroundColor(AppColor.textStrong)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.dateText): \(entry.workDone ?? "")")
    }

    // MARK: - Ekle / düzenle formu

    private var editorSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    if let message = viewModel.message {
                        NoticeBanner(text: message, style: .danger, icon: "exclamationmark.circle")
                    }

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

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Yapılan İş *")
                            .fontMeta()
                            .foregroundColor(AppColor.textMuted)

                        TextEditor(text: $viewModel.workDone)
                            .fontBody()
                            .foregroundColor(AppColor.textStrong)
                            .frame(minHeight: 140)
                            .padding(8)
                            .background(AppColor.bg)
                            .cornerRadius(AppRadius.md)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                    .stroke(AppColor.border, lineWidth: 1)
                            )
                            .accessibilityLabel("Yapılan iş")
                    }

                    AppTextField(label: "Saat (isteğe bağlı)",
                                 placeholder: "Örn. 8",
                                 text: $viewModel.hoursText,
                                 keyboardType: .numberPad)

                    PrimaryButton(title: viewModel.editingEntry == nil ? "Günü Kaydet" : "Kaydı Güncelle",
                                  isLoading: viewModel.isSaving) {
                        Task { await viewModel.save() }
                    }
                }
                .padding(AppSpacing.screen)
            }
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle(viewModel.editingEntry == nil ? "Yeni Gün" : "Kaydı Düzenle")
            .navigationBarTitleDisplayMode(.inline)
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
}

struct StajDefterView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            StajDefterView(application: Application(id: "1"))
        }
        .environmentObject(SessionManager.shared)
    }
}
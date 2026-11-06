//
//  NotificationsView.swift
//  Stajyeri
//
//  Bildirimler — okunmamışlar üstte, ListGroup satırları, okundu işaretleme.
//
//  Tasarım sözleşmesi:
//    • Tip ikonu: bilgi = mavi, onay = yeşil, uyarı = turuncu, hata = kırmızı.
//    • Okunmamış satır: sol kenarda 3pt teal çizgi + kalın başlık.
//    • Kutu/çizgi yerine ListGroup + boşluk.
//

import SwiftUI

struct NotificationsView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = NotificationsViewModel()

    var body: some View {
        content
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle("Bildirimler")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await viewModel.markAllAsRead() }
                    } label: {
                        Text("Tümünü Okundu İşaretle")
                            .fontMeta()
                            .foregroundColor(AppColor.primary)
                    }
                    .frame(minHeight: 44)
                    .accessibilityLabel("Tümünü okundu işaretle")
                }
            }
            .task {
                await viewModel.loadIfNeeded()
            }
            .onAppear {
                session.refreshUnreadCount()
            }
    }

    // MARK: - İçerik

    @ViewBuilder
    private var content: some View {
        switch viewModel.loadState {
        case .idle, .loading:
            ScrollView {
                LazyVStack(spacing: AppSpacing.md) {
                    ForEach(0..<5, id: \.self) { _ in
                        SkeletonBlock(height: 76, cornerRadius: AppRadius.lg)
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

        case .loaded(let items):
            if items.isEmpty {
                ScrollView {
                    EmptyStateView(
                        icon: "bell",
                        title: "Bildirimin yok",
                        message: "Başvuruların ve yeni ilanlar hakkında haberler burada görünecek."
                    )
                    .padding(.top, AppSpacing.xxxl)
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: AppSpacing.xl) {
                        if !unreadItems.isEmpty {
                            ListGroup(header: "Okunmamışlar") {
                                ForEach(unreadItems) { notification in
                                    NotificationRow(notification: notification,
                                                    isUnread: true) {
                                        Task { await viewModel.markAsRead(notification) }
                                    }
                                    if notification.id != unreadItems.last?.id {
                                        ListDivider()
                                    }
                                }
                            }
                        }

                        if !readItems.isEmpty {
                            ListGroup(header: "Okunanlar") {
                                ForEach(readItems) { notification in
                                    NotificationRow(notification: notification,
                                                    isUnread: false) {
                                        Task { await viewModel.markAsRead(notification) }
                                    }
                                    if notification.id != readItems.last?.id {
                                        ListDivider()
                                    }
                                }
                            }
                        }
                    }
                    .padding(.top, AppSpacing.xs)
                    .padding(.bottom, AppSpacing.xxxl)
                }
                .refreshable {
                    await viewModel.load()
                }
            }
        }
    }

    // MARK: - Sıralama: okunmamışlar üstte, her grup içinde en yeni önce

    private var unreadItems: [NotificationItem] {
        viewModel.loadState.value?
            .filter { $0.isRead != true }
            .sorted { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
            ?? []
    }

    private var readItems: [NotificationItem] {
        viewModel.loadState.value?
            .filter { $0.isRead == true }
            .sorted { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
            ?? []
    }
}

// MARK: - Bildirim satırı

private struct NotificationRow: View {
    let notification: NotificationItem
    let isUnread: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                        .fill(typeColor.opacity(0.14))
                    Image(systemName: typeIcon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(typeColor)
                }
                .frame(width: 29, height: 29)
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(notification.displayTitle)
                        .font(.system(size: 15.5, weight: isUnread ? .semibold : .regular))
                        .foregroundColor(isUnread ? AppColor.textStrong : AppColor.textMuted)
                        .lineLimit(1)

                    if !notification.displayMessage.isEmpty {
                        Text(notification.displayMessage)
                            .font(.system(size: 12.5, weight: .regular))
                            .foregroundColor(AppColor.textSoft)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer(minLength: AppSpacing.xs)

                Text(notification.createdText)
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
                    .lineLimit(1)
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
            .overlay(alignment: .leading) {
                if isUnread {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(AppColor.primary)
                        .frame(width: 3, height: 34)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(notification.displayTitle), \(notification.displayMessage), \(notification.createdText), \(isUnread ? "okunmamış" : "okundu")")
        .accessibilityHint("Okundu işaretle")
    }

    /// Tipe göre ikon: info = mavi, success = yeşil, warning = turuncu, error = kırmızı.
    private var typeIcon: String {
        switch notification.type {
        case "success": return "checkmark.circle.fill"
        case "warning": return "exclamationmark.triangle.fill"
        case "error": return "xmark.octagon.fill"
        case "info": return "info.circle.fill"
        default: return "bell.fill"
        }
    }

    private var typeColor: Color {
        switch notification.type {
        case "success": return AppColor.success
        case "warning": return AppColor.amber
        case "error": return AppColor.danger
        case "info": return AppColor.info
        default: return AppColor.primary
        }
    }
}

struct NotificationsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            NotificationsView()
        }
        .environmentObject(SessionManager.shared)
    }
}
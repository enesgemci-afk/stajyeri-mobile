//
//  NotificationsView.swift
//  Stajyeri
//
//  Bildirimler: okunmamış sayısı rozette, liste, okundu işaretleme.
//

import SwiftUI

struct NotificationsView: View {

    @EnvironmentObject private var session: SessionManager
    @StateObject private var viewModel = NotificationsViewModel()

    var body: some View {
        content
            .background(AppColor.bg.ignoresSafeArea())
            .navigationTitle("Bildirimler")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Tümünü Okundu İşaretle") {
                        Task { await viewModel.markAllAsRead() }
                    }
                    .fontMeta()
                    .foregroundColor(AppColor.primary)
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
                    LazyVStack(spacing: AppSpacing.md) {
                        ForEach(items) { notification in
                            notificationRow(notification)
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

    // MARK: - Bildirim satırı

    private func notificationRow(_ notification: NotificationItem) -> some View {
        let isUnread = notification.isRead != true

        return Button {
            Task { await viewModel.markAsRead(notification) }
        } label: {
            CardView(padding: AppSpacing.lg) {
                HStack(alignment: .top, spacing: AppSpacing.md) {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(isUnread ? AppColor.primarySoft : AppColor.border.opacity(0.5))
                            .frame(width: 40, height: 40)
                        Image(systemName: "bell")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(isUnread ? AppColor.primary : AppColor.textFaint)
                    }
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(notification.displayTitle)
                            .fontCardTitle()
                            .foregroundColor(isUnread ? AppColor.navy : AppColor.textMuted)

                        if !notification.displayMessage.isEmpty {
                            Text(notification.displayMessage)
                                .fontBody()
                                .foregroundColor(AppColor.textSoft)
                                .lineLimit(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Text(notification.createdText)
                            .fontMeta()
                            .foregroundColor(AppColor.textFaint)
                    }

                    Spacer(minLength: 0)

                    if isUnread {
                        Circle()
                            .fill(AppColor.accent)
                            .frame(width: 10, height: 10)
                            .accessibilityLabel("Okunmamış")
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(notification.displayTitle), \(isUnread ? "okunmamış" : "okundu")")
        .accessibilityHint("Okundu işaretle")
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
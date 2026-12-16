//
//  ListKit.swift
//  Stajyeri
//
//  iOS'un kendi liste dili: gruplu liste, satır, zaman çizelgesi,
//  ilerleme halkası ve alt eylem çubuğu.
//
//  NEDEN: Kutu/çizgi yerine boşluk ve zemin tonuyla ayrım yaratmak
//  (bkz. DESIGN_TOKENS.md ve kariyernet-arastirma.html).
//

import SwiftUI

// MARK: - Gruplu liste

/// iOS "grouped table" görünümü: yuvarlak köşeli beyaz panel,
/// içinde ince ayraçla ayrılmış satırlar.
struct ListGroup<Content: View>: View {
    var header: String? = nil
    var footer: String? = nil
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            if let header, !header.isEmpty {
                Text(header.uppercased())
                    .fontTag()
                    .foregroundColor(AppColor.textSoft)
                    .padding(.horizontal, AppSpacing.md)
            }

            VStack(spacing: 0) { content }
                .background(AppColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))

            if let footer, !footer.isEmpty {
                Text(footer)
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
                    .padding(.horizontal, AppSpacing.md)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }
}

/// Gruplu liste satırı. Varsayılan: ikon + başlık + alt metin + değer + ok.
struct ListRow: View {
    var icon: String? = nil
    var iconColor: Color = AppColor.primary
    var iconBackground: Color = AppColor.primarySoft
    var title: String
    var subtitle: String? = nil
    var value: String? = nil
    var showsChevron: Bool = true
    var titleColor: Color = AppColor.textStrong
    var action: (() -> Void)? = nil

    var body: some View {
        let row = HStack(spacing: AppSpacing.sm) {
            if let icon {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                        .fill(iconBackground)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                .frame(width: 29, height: 29)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15.5, weight: .regular))
                    .foregroundColor(titleColor)
                    .lineLimit(1)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 12.5, weight: .regular))
                        .foregroundColor(AppColor.textSoft)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: AppSpacing.xs)

            if let value, !value.isEmpty {
                Text(value)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(AppColor.textSoft)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppColor.textFaint)
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: 50)
        .contentShape(Rectangle())

        if let action {
            Button(action: action) { row }
                .buttonStyle(.plain)
        } else {
            row
        }
    }
}

/// Grup içinde satırlar arası ince ayraç.
struct ListDivider: View {
    var body: some View {
        Rectangle()
            .fill(AppColor.border)
            .frame(height: 0.5)
            .padding(.leading, 52)
    }
}

// MARK: - İlerleme halkası (özgeçmiş gücü)

/// Dairesel ilerleme göstergesi. Değer 0...1.
struct ProgressRing: View {
    var progress: Double
    var size: CGFloat = 66
    var lineWidth: CGFloat = 8
    var label: String? = nil
    var color: Color = AppColor.primary

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColor.fill, lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.5), value: progress)

            Text(label ?? "%\(Int(progress * 100))")
                .font(.system(size: size * 0.26, weight: .bold))
                .foregroundColor(AppColor.textStrong)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("Tamamlanma yüzde \(Int(progress * 100))")
    }
}

// MARK: - Zaman çizelgesi (başvuru takibi)

struct TimelineStep: Identifiable {
    let id = UUID()
    let title: String
    let detail: String?
    let state: State

    enum State {
        case done      // tamamlandı
        case current   // şu an bu adımda
        case upcoming  // henüz gelmedi
    }
}

struct TimelineView: View {
    let steps: [TimelineStep]

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    // Nokta + bağlantı çizgisi
                    VStack(spacing: 0) {
                        ZStack {
                            Circle()
                                .fill(dotColor(for: step.state))
                                .frame(width: 12, height: 12)
                            if step.state == .current {
                                Circle()
                                    .fill(AppColor.amber.opacity(0.22))
                                    .frame(width: 24, height: 24)
                            }
                        }
                        .frame(width: 24, height: 24)

                        if index < steps.count - 1 {
                            Rectangle()
                                .fill(AppColor.border)
                                .frame(width: 2)
                                .frame(maxHeight: .infinity)
                        }
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(step.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(step.state == .upcoming ? AppColor.textSoft : AppColor.textStrong)
                        if let detail = step.detail, !detail.isEmpty {
                            Text(detail)
                                .font(.system(size: 11.5, weight: .regular))
                                .foregroundColor(AppColor.textSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.top, 2)

                    Spacer(minLength: 0)
                }
            }
        }
    }

    private func dotColor(for state: TimelineStep.State) -> Color {
        switch state {
        case .done: return AppColor.primary
        case .current: return AppColor.amber
        case .upcoming: return AppColor.textFaint
        }
    }
}

// MARK: - Alt eylem çubuğu (ilan detayı)

/// Ekranın altına yapışan eylem çubuğu.
/// Kalıp: Paylaş · Kaydet · Başvur  (bkz. kariyernet-arastirma.html)
struct BottomActionBar<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: AppSpacing.sm) { content }
            .padding(.horizontal, AppSpacing.md)
            .padding(.top, AppSpacing.sm)
            .padding(.bottom, AppSpacing.lg)
            .background(
                AppColor.surface
                    .opacity(0.94)
                    .background(.ultraThinMaterial)
            )
            .overlay(
                Rectangle()
                    .fill(AppColor.borderSoft)
                    .frame(height: 0.5),
                alignment: .top
            )
    }
}

/// İkincil ikon butonu (eylem çubuğu için).
struct BarIconButton: View {
    let icon: String
    var isActive: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .fill(isActive ? AppColor.accentSoft : AppColor.fill)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(isActive ? AppColor.accent : AppColor.textMuted)
            }
            .frame(width: 48, height: 48)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isActive ? "Kayıtlı" : "Kaydet")
    }
}

/// Eylem çubuğundaki birincil buton.
struct BarPrimaryButton: View {
    let title: String
    var isEnabled: Bool = true
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView().tint(AppColor.onBrand)
                } else {
                    Text(title)
                        .fontAppButton()
                        .foregroundColor(AppColor.onBrand)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .fill(isEnabled ? AppColor.primary : AppColor.primary.opacity(0.40))
            )
            .actionShadow()
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
    }
}

// MARK: - Kademeli açılım

/// Uzun içeriği gizler; "Göster" ile açar.
/// 3-4 aksiyon kuralını korumak için kullanılır.
struct CollapsibleSection<Content: View>: View {
    let title: String
    var systemImage: String = "text.alignleft"
    @ViewBuilder var content: Content

    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Button {
                withAnimation(.easeInOut(duration: 0.22)) { expanded.toggle() }
            } label: {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: systemImage)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppColor.textSoft)
                    Text(title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(AppColor.textMuted)
                    Spacer()
                    Text(expanded ? "Gizle" : "Göster")
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(AppColor.primary)
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .background(AppColor.fill2)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
            }
            .buttonStyle(.plain)

            if expanded {
                content
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, AppSpacing.md)
    }
}

// MARK: - Hızlı başvuru butonu

/// Liste içindeki tek dokunuş başvuru.
struct QuickApplyButton: View {
    var isLoading: Bool = false
    var isApplied: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if isLoading {
                    ProgressView().tint(AppColor.onBrand).scaleEffect(0.75)
                } else {
                    Image(systemName: isApplied ? "checkmark" : "bolt.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text(isApplied ? "Başvuruldu" : "Hızlı Başvur")
                        .font(.system(size: 12, weight: .bold))
                }
            }
            .foregroundColor(AppColor.onBrand)
            .padding(.horizontal, 13)
            .padding(.vertical, 7)
            .background(
                Capsule().fill(isApplied ? AppColor.success : AppColor.primary)
            )
            .shadow(color: (isApplied ? AppColor.success : AppColor.primary).opacity(0.30),
                    radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .disabled(isLoading || isApplied)
        .accessibilityLabel(isApplied ? "Başvuru yapıldı" : "Hızlı başvuru yap")
    }
}

// MARK: - Onaylı işletme rozeti

/// Güven unsuru rozeti (usta öğretici / onaylı işletme).
struct TrustBadge: View {
    var text: String = "Onaylı işletme"
    var systemImage: String = "checkmark.seal.fill"

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 11, weight: .semibold))
            Text(text)
                .font(.system(size: 11.5, weight: .bold))
        }
        .foregroundColor(AppColor.success)
        .padding(.horizontal, 11)
        .padding(.vertical, 5)
        .background(
            Capsule().fill(AppColor.success.opacity(0.16))
        )
    }
}

// MARK: - Durum rozeti (başvuru)

struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.14)))
    }
}
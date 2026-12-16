//
//  Components.swift
//  Stajyeri
//
//  Ortak arayüz bileşenleri (DESIGN_TOKENS.md → "Bileşen Kalıpları").
//  Erişilebilirlik: tüm dokunulabilir bileşenlerde en az 44pt hedef alanı,
//  accessibilityLabel ve Dynamic Type desteği bulunur.
//

import SwiftUI
import UIKit

// MARK: - Basma geri bildirimi

/// Dokunulan kart/çipte hafif ölçek + opaklık geri bildirimi.
/// Android'deki ripple (dalga) karşılığıdır — her iki platformda aynı his.
struct PressableStyle: ButtonStyle {
    /// Basıldığında ölçek (1 = değişmez).
    var scale: CGFloat = 0.97
    /// Basıldığında opaklık.
    var opacity: Double = 0.92

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? opacity : 1)
            .animation(.easeOut(duration: AppMotion.fast), value: configuration.isPressed)
    }
}

// MARK: - Butonlar

/// Birincil buton — primary zemin, beyaz metin, radiusMd, yükseklik 48.
struct PrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            ZStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(AppColor.onBrand)
                } else {
                    Text(title)
                        .fontAppButton()
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .padding(.horizontal, AppSpacing.lg)
            .background(isEnabled ? AppColor.primary : AppColor.primary.opacity(0.40))
            .foregroundColor(AppColor.onBrand)
            .cornerRadius(AppRadius.md)
        }
        .disabled(!isEnabled || isLoading)
        .actionShadow()
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

/// Accent buton — gradient accent → accentLight, beyaz metin, radiusMd.
struct AccentButton: View {
    let title: String
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            ZStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(AppColor.onBrand)
                } else {
                    Text(title)
                        .fontAppButton()
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .padding(.horizontal, AppSpacing.lg)
            .background(
                LinearGradient(colors: [AppColor.accent, AppColor.accentLight],
                               startPoint: .leading,
                               endPoint: .trailing)
            )
            .foregroundColor(AppColor.onBrand)
            .cornerRadius(AppRadius.md)
        }
        .disabled(!isEnabled || isLoading)
        .accentShadow()
        .accessibilityLabel(title)
    }
}

/// İkincil buton — beyaz zemin, border, textStrong metin.
struct SecondaryButton: View {
    let title: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            Text(title)
                .fontAppButton()
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .padding(.horizontal, AppSpacing.lg)
                .background(AppColor.surface)
                .foregroundColor(AppColor.textStrong)
                .cornerRadius(AppRadius.md)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(AppColor.border, lineWidth: 1)
                )
        }
        .disabled(!isEnabled)
        .accessibilityLabel(title)
    }
}

// Not: fontAppButton() tanımı DesignSystem/Theme.swift içindedir ve
// tüm projeye açıktır. Burada tekrar tanımlamayın (invalid redeclaration).

// MARK: - Rozet / Chip

struct BadgeView: View {
    enum Style {
        case primary, accent, success, danger, neutral, info, warning

        var background: Color {
            switch self {
            case .primary: return AppColor.primarySoft
            case .accent: return AppColor.accentSoft
            case .success: return AppColor.success.opacity(0.12)
            case .danger: return AppColor.danger.opacity(0.12)
            case .neutral: return AppColor.border.opacity(0.5)
            case .info: return AppColor.info.opacity(0.12)
            case .warning: return AppColor.amber.opacity(0.15)
            }
        }

        var foreground: Color {
            switch self {
            case .primary: return AppColor.primary
            case .accent: return AppColor.accent
            case .success: return AppColor.success
            case .danger: return AppColor.danger
            case .neutral: return AppColor.textSoft
            case .info: return AppColor.info
            case .warning: return AppColor.amber
            }
        }
    }

    let text: String
    var style: Style = .primary
    var systemImage: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 9, weight: .black))
            }
            Text(text)
                .fontBadge()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(style.background)
        .foregroundColor(style.foreground)
        .clipShape(Capsule())
        // İnce kenarlık — Android `Badge` ile aynı (yalnızca kapsül, dolu değil)
        .overlay(
            Capsule().stroke(style.foreground.opacity(0.16), lineWidth: 0.5)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(text)
    }
}

/// Filtre chip'i — radiusFull; seçili: primarySoft zemin + primary metin/border.
struct ChipView: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            Text(title)
                .fontMeta()
                .multilineTextAlignment(.center)
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(isSelected ? AppColor.primarySoft : AppColor.surface)
                .foregroundColor(isSelected ? AppColor.primary : AppColor.textMuted)
                .overlay(
                    Capsule().stroke(isSelected ? AppColor.primary : AppColor.border, lineWidth: 1)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

// MARK: - Kart

/// Kart — surface zemin, radiusLg, 1px border, kart gölgesi.
struct CardView<Content: View>: View {
    var padding: CGFloat = AppSpacing.lg
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.surface)
            .cornerRadius(AppRadius.lg)
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                    .stroke(AppColor.border, lineWidth: 1)
            )
            .cardShadow()
    }
}

// MARK: - Durum görünümleri

/// Skeleton blok — #E2E8F0, 12 radius, hafif shimmer.
struct SkeletonBlock: View {
    var height: CGFloat = 16
    var cornerRadius: CGFloat = AppRadius.md
    @State private var shimmer = false

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(AppColor.border)
            .frame(height: height)
            .opacity(shimmer ? 0.55 : 1.0)
            .animation(.easeInOut(duration: AppMotion.shimmer).repeatForever(autoreverses: true), value: shimmer)
            .onAppear { shimmer = true }
            .accessibilityHidden(true)
    }
}

/// Yükleme görünümü.
struct LoadingView: View {
    var message: String = "Yükleniyor..."

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            ProgressView()
                .progressViewStyle(.circular)
                .tint(AppColor.primary)
            Text(message)
                .fontBody()
                .foregroundColor(AppColor.textSoft)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(AppSpacing.xxl)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message)
    }
}

/// Boş durum görünümü — ortalanmış ikon, açıklama, opsiyonel buton.
struct EmptyStateView: View {
    let icon: String
    let title: String
    var message: String? = nil
    var buttonTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(AppColor.primarySoft)
                    .frame(width: 84, height: 84)
                    .shadow(color: AppColor.primary.opacity(0.14), radius: 12, x: 0, y: 6)
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .regular))
                    .foregroundColor(AppColor.primary)
            }
            .accessibilityHidden(true)

            Text(title)
                .fontSectionTitle()
                .foregroundColor(AppColor.navy)
                .multilineTextAlignment(.center)

            if let message {
                Text(message)
                    .fontBody()
                    .foregroundColor(AppColor.textSoft)
                    .multilineTextAlignment(.center)
            }

            if let buttonTitle, let action {
                PrimaryButton(title: buttonTitle, action: action)
                    .frame(maxWidth: 260)
                    .padding(.top, AppSpacing.sm)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.xxl)
    }
}

/// Hata durumu görünümü + tekrar dene.
struct ErrorStateView: View {
    var title: String = "Bir şeyler ters gitti"
    let message: String
    var retryTitle: String = "Tekrar Dene"
    var retry: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(AppColor.danger.opacity(0.10))
                    .frame(width: 84, height: 84)
                    .shadow(color: AppColor.danger.opacity(0.12), radius: 12, x: 0, y: 6)
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 32, weight: .regular))
                    .foregroundColor(AppColor.danger)
            }
            .accessibilityHidden(true)

            Text(title)
                .fontSectionTitle()
                .foregroundColor(AppColor.navy)
                .multilineTextAlignment(.center)

            Text(message)
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)

            if let retry {
                SecondaryButton(title: retryTitle, action: retry)
                    .frame(maxWidth: 260)
                    .padding(.top, AppSpacing.sm)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.xxl)
    }
}

// MARK: - Giriş alanları

/// Arama alanı.
struct SearchField: View {
    let placeholder: String
    @Binding var text: String
    var onSubmit: (() -> Void)? = nil
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(isFocused ? AppColor.primary : AppColor.textFaint)
                .accessibilityHidden(true)

            TextField(placeholder, text: $text)
                .fontBody()
                .foregroundColor(AppColor.textStrong)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($isFocused)
                .onSubmit { onSubmit?() }

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(AppColor.textFaint)
                }
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel("Aramayı temizle")
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .background(AppColor.bg)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(isFocused ? AppColor.primary : AppColor.border,
                        lineWidth: isFocused ? 1.5 : 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(AppColor.primarySoft20, lineWidth: isFocused ? 2 : 0)
        )
        .cornerRadius(AppRadius.md)
    }
}

/// Standart metin alanı (DESIGN_TOKENS.md → Input).
struct AppTextField: View {
    let label: String
    var placeholder: String = ""
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    var autocapitalization: TextInputAutocapitalization = .sentences
    var textContentType: UITextContentType? = nil

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textMuted)

            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .fontBody()
            .foregroundColor(AppColor.textStrong)
            .keyboardType(keyboardType)
            .textInputAutocapitalization(autocapitalization)
            .textContentType(textContentType)
            .focused($isFocused)
            .padding(.horizontal, 14)
            .frame(minHeight: 48)
            .background(AppColor.bg)
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .stroke(isFocused ? AppColor.primary : AppColor.border,
                            lineWidth: isFocused ? 1.5 : 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .stroke(AppColor.primarySoft20, lineWidth: isFocused ? 2 : 0)
            )
            .cornerRadius(AppRadius.md)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(label)
    }
}

/// Seçim alanı (Picker) — input stili.
struct AppPickerField: View {
    let label: String
    let options: [String]
    @Binding var selection: String
    var placeholder: String = "Seçiniz"

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textMuted)

            Menu {
                Button(placeholder) { selection = "" }
                ForEach(options, id: \.self) { option in
                    Button(option) { selection = option }
                }
            } label: {
                HStack {
                    Text(selection.isEmpty ? placeholder : selection)
                        .fontBody()
                        .foregroundColor(selection.isEmpty ? AppColor.textFaint : AppColor.textStrong)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppColor.textFaint)
                }
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .background(AppColor.bg)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(AppColor.border, lineWidth: 1)
                )
                .cornerRadius(AppRadius.md)
            }
            .accessibilityLabel(label)
            .accessibilityValue(selection.isEmpty ? placeholder : selection)
        }
    }
}

// MARK: - Bölüm başlığı

struct SectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .fontSectionTitle()
                .foregroundColor(AppColor.navy)
            Spacer()
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .fontMeta()
                        .foregroundColor(AppColor.primary)
                }
                .frame(minHeight: 44)
                .accessibilityLabel(actionTitle)
            }
        }
    }
}

// MARK: - Bilgi satırları

/// İkon + metin satırı (ör. servis / yemek).
struct IconLabel: View {
    let systemName: String
    let text: String
    var tint: Color = AppColor.textMuted

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: systemName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 18)
                .accessibilityHidden(true)
            Text(text)
                .fontMeta()
                .foregroundColor(tint)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(text)
    }
}

/// Etiket / değer bilgi satırı.
struct InfoRow: View {
    let label: String
    let value: String
    var icon: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppColor.primary)
                    .frame(width: 20)
                    .accessibilityHidden(true)
            }
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .frame(width: 108, alignment: .leading)
            Text(value)
                .fontBody()
                .foregroundColor(AppColor.textStrong)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}

// MARK: - Uyarı kutusu

struct NoticeBanner: View {
    let text: String
    var style: BadgeView.Style = .primary
    var icon: String = "info.circle"

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(style.foreground)
                .accessibilityHidden(true)
            Text(text)
                .fontBody()
                .foregroundColor(AppColor.textStrong)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(style.background)
        .cornerRadius(AppRadius.md)
        .accessibilityElement(children: .combine)
    }
}
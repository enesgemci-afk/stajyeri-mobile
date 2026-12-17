//
//  JournalControlCard.swift
//  Stajyeri
//
//  Staj Defteri Kontrol Merkezi — iki platformda **birebir** aynı kart.
//  Android `ui/staj/JournalControlCard.kt` ile aynı sırada ve aynı metinlerle.
//
//  İçerik:
//   1. İlerleme halkası + 3 sayı (Gün · Saat · Seri)
//   2. Durum bandı (bilgi / dikkat / başarı)
//   3. Eksik gün satırları — tarihe dokununca o güne yaz, "İzin" ile çıkar
//   4. Hedef saat alanı (cihazda saklanır, local-first)
//   5. Eylemler: "Bu günü yaz" (yalnızca eksikse) · "Haftayı Kopyala" · "Defteri Paylaş"
//
//  Sözleşme: `shared/JOURNAL_RULES.md`.
//

import SwiftUI

struct JournalControlCard: View {

    let analysis: JournalAnalysis
    @Binding var targetInput: String
    let onWriteDay: (Date) -> Void
    let onWriteToday: () -> Void
    let onToggleExcused: (Date) -> Void
    let onCopyWeek: () -> Void
    let onShareAll: () -> Void

    var body: some View {
        CardView(padding: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                header
                progressSection
                statusBanner
                if !analysis.missingDays.isEmpty {
                    missingDaysSection
                }
                targetSection
                actionSection
            }
        }
    }

    // MARK: - Başlık

    private var header: some View {
        HStack(spacing: AppSpacing.xs) {
            Image(systemName: "book.closed.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(AppColor.primary)
                .accessibilityHidden(true)

            Text("Defter Kontrolü")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(AppColor.textStrong)

            Spacer(minLength: AppSpacing.xs)

            Text(analysis.progressCaption)
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Defter Kontrolü, \(analysis.progressCaption)")
    }

    // MARK: - Halka + sayılar

    private var progressSection: some View {
        HStack(spacing: AppSpacing.md) {
            VStack(spacing: 6) {
                ProgressRing(
                    progress: analysis.progress,
                    size: 64,
                    lineWidth: 7,
                    label: analysis.progressLabel,
                    color: analysis.targetHours != nil ? AppColor.primary : AppColor.success
                )
                Text("İlerleme")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
            }

            HStack(spacing: AppSpacing.xs) {
                statBox(value: formatTrInt(analysis.totalDays), label: "Gün")
                statBox(value: formatTrInt(analysis.totalHours), label: "Saat")
                statBox(value: formatTrInt(analysis.streakDays), label: "Seri")
            }
        }
        .padding(.vertical, AppSpacing.xs)
    }

    private func statBox(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(AppColor.textStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .fontMeta()
                .foregroundColor(AppColor.textMuted)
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

    // MARK: - Durum bandı

    private var statusBanner: some View {
        let status = JournalAnalysisEngine.status(analysis)
        return NoticeBanner(
            text: status.text,
            style: bannerStyle(status.tone),
            icon: bannerIcon(status.tone)
        )
    }

    private func bannerStyle(_ tone: JournalStatusTone) -> BadgeView.Style {
        switch tone {
        case .info: return .primary
        case .attention: return .warning
        case .success: return .success
        }
    }

    private func bannerIcon(_ tone: JournalStatusTone) -> String {
        switch tone {
        case .info: return "book.closed"
        case .attention: return "calendar.badge.exclamationmark"
        case .success: return "checkmark.circle"
        }
    }

    // MARK: - Eksik günler

    private var missingDaysSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("Eksik günler")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(AppColor.textStrong)

            Text("Tarihe dokununca o günü yaz. \"İzin\" ile listeden çıkar.")
                .fontMeta()
                .foregroundColor(AppColor.textSoft)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 0) {
                let rows = Array(analysis.missingDays.suffix(maxMissingRows).reversed())
                ForEach(Array(rows.enumerated()), id: \.offset) { index, day in
                    missingDayRow(day)
                    if index < rows.count - 1 {
                        Rectangle()
                            .fill(AppColor.border)
                            .frame(height: 0.5)
                    }
                }
            }
            .background(AppColor.fill2)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))

            if analysis.missingDays.count > maxMissingRows {
                Text("+\(analysis.missingDays.count - maxMissingRows) gün daha")
                    .fontMeta()
                    .foregroundColor(AppColor.textFaint)
            }
        }
    }

    private func missingDayRow(_ day: Date) -> some View {
        HStack(spacing: AppSpacing.sm) {
            Button {
                onWriteDay(day)
            } label: {
                Text(JournalAnalysisEngine.dayText(day))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColor.textStrong)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                onToggleExcused(day)
            } label: {
                Text("İzin")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppColor.textStrong)
                    .frame(minWidth: 72, minHeight: 44)
                    .background(AppColor.surface)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(AppColor.border, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(JournalAnalysisEngine.dayText(day)) gününü izinli olarak işaretle")
        }
        .padding(.horizontal, AppSpacing.sm)
    }

    // MARK: - Hedef saat

    private var targetSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            AppTextField(
                label: "Hedef saat",
                placeholder: "Örn. 240",
                text: $targetInput,
                keyboardType: .numberPad
            )
            Text("Hedefi okulundan öğren; uygulama kanuni süreyi senin adına belirlemez.")
                .fontMeta()
                .foregroundColor(AppColor.textFaint)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Eylemler

    private var actionSection: some View {
        VStack(spacing: AppSpacing.xs) {
            if analysis.todayPending {
                PrimaryButton(title: "Bu günü yaz") {
                    onWriteToday()
                }
            }

            HStack(spacing: AppSpacing.xs) {
                SecondaryButton(title: "Haftayı Kopyala") {
                    onCopyWeek()
                }
                SecondaryButton(title: "Defteri Paylaş") {
                    onShareAll()
                }
            }
        }
    }

    /// Eksik gün listesinde aynı anda gösterilen azami satır sayısı.
    private let maxMissingRows = 5
}

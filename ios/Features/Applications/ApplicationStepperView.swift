//
//  ApplicationStepperView.swift
//  Stajyeri
//
//  Başvuru ilerleme şeridi — öğrencinin "ne oldu, sırada ne var" sorusunu
//  **görsel** olarak cevaplar.
//  Android `ui/components/ApplicationStepper.kt` ile **birebir**.
//
//  4 adım, hepsi **gerçek** veriden türetilir:
//   1. Başvurdun      → created_at
//   2. Veli onayı     → guardian_status (not_required → atlanır)
//   3. İşveren yanıtı → responded_at
//   4. Staj onayı     → status (approved / rejected)
//
//  Renk rolleri (tasarım sözleşmesi): teal = tamamlandı · teal halka = sıradaki ·
//  kırmızı = olumsuz · gri = bekliyor. Yeni eylem **eklemez** — kartın 3-4
//  aksiyon kuralı bozulmaz.
//

import SwiftUI

/// Adımın görsel durumu.
enum ApplicationStepState {
    case done, active, pending, failed, skipped
}

/// İlerleme şeridinin tek adımı.
struct ApplicationStep: Identifiable {
    let label: String
    let state: ApplicationStepState
    var dateText: String? = nil

    var id: String { label }
}

struct ApplicationStepperView: View {

    let application: Application

    var body: some View {
        HStack(spacing: 0) {
            ForEach(steps) { step in
                VStack(spacing: 6) {
                    ZStack {
                        // Adımdan adıma bağlayan hat (daire altında kalır).
                        Rectangle()
                            .fill(step.state == .done ? AppColor.primary : AppColor.border)
                            .frame(height: 2)

                        StepCircle(state: step.state)
                    }
                    .frame(height: 26)

                    Text(step.label)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(labelColor(step.state))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    if let dateText = step.dateText {
                        Text(dateText)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(AppColor.textFaint)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
    }

    // MARK: - Adımlar

    /// Başvuru kaydından 4 adımlık ilerleme durumu türetilir.
    private var steps: [ApplicationStep] {
        let status = application.status
        let rejected = status == "rejected"
        let approved = status == "approved"

        let guardianState: ApplicationStepState
        switch application.guardianStatus {
        case "approved": guardianState = .done
        case "rejected": guardianState = .failed
        case "pending": guardianState = .active
        default: guardianState = .skipped
        }

        let responseState: ApplicationStepState
        if application.respondedAt != nil {
            responseState = .done
        } else if rejected {
            responseState = .failed
        } else {
            responseState = .active
        }

        let approvalState: ApplicationStepState
        if approved {
            approvalState = .done
        } else if rejected {
            approvalState = .failed
        } else {
            approvalState = .pending
        }

        return [
            ApplicationStep(label: "Başvurdun",
                            state: .done,
                            dateText: formatTrDate(application.createdAt)),
            ApplicationStep(label: "Veli onayı",
                            state: guardianState,
                            dateText: guardianState == .done ? "Tamam" : nil),
            ApplicationStep(label: "İşveren yanıtı",
                            state: responseState,
                            dateText: application.respondedAt.map { formatTrDate($0) }),
            ApplicationStep(label: "Staj onayı",
                            state: approvalState,
                            dateText: approved ? "Onaylandı" : nil)
        ]
    }

    private func labelColor(_ state: ApplicationStepState) -> Color {
        switch state {
        case .done: return AppColor.textStrong
        case .active: return AppColor.primary
        case .failed: return AppColor.danger
        case .pending, .skipped: return AppColor.textFaint
        }
    }

    private var accessibilityText: String {
        steps.map { step in
            let stateText: String
            switch step.state {
            case .done: stateText = "tamamlandı"
            case .active: stateText = "sırada"
            case .failed: stateText = "olumsuz"
            case .pending: stateText = "bekliyor"
            case .skipped: stateText = "gerekmedi"
            }
            return "\(step.label): \(stateText)"
        }.joined(separator: ", ")
    }
}

// MARK: - Adım dairesi

/// Dolu teal + onay (bitti) · halka + nokta (aktif) · boş (bekliyor) · kırmızı (olumsuz).
struct StepCircle: View {
    let state: ApplicationStepState

    var body: some View {
        ZStack {
            Circle()
                .fill(background)
                .overlay(
                    Circle().stroke(borderColor, lineWidth: 2)
                )

            switch state {
            case .done:
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(AppColor.onBrand)

            case .active:
                Circle()
                    .fill(AppColor.primary)
                    .frame(width: 9, height: 9)

            case .failed:
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)

            case .skipped:
                Capsule()
                    .fill(AppColor.textSoft)
                    .frame(width: 9, height: 2)

            case .pending:
                EmptyView()
            }
        }
        .frame(width: 26, height: 26)
    }

    private var background: Color {
        switch state {
        case .done: return AppColor.primary
        case .active: return AppColor.primarySoft
        case .failed: return AppColor.danger
        case .pending, .skipped: return AppColor.surface
        }
    }

    private var borderColor: Color {
        switch state {
        case .done: return AppColor.primary
        case .active: return AppColor.primary
        case .failed: return AppColor.danger
        case .pending, .skipped: return AppColor.border
        }
    }
}

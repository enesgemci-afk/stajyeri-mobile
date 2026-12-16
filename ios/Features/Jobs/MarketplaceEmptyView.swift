//
//  MarketplaceEmptyView.swift
//  Stajyeri
//
//  Pazaryeri boşken gösterilen on-boarding boş durumu.
//
//  AMAÇ: Canlı veritabanı boşken (0 ilan) ekranın "ölü" görünmesini engeller.
//  Kullanıcıya ne yapabileceğini anlatır ve ilan gelene kadar değer üreten
//  öğrenci aksiyonlarına (Alan Seçim Testi · CV · Staj Patikası · Mülakat)
//  yönlendirir.
//
//  TASARIM SÖZLEŞMESİ:
//  - Tek birincil buton (teal) + 3 menü satırı (menü satırları aksiyon kuralı dışındadır).
//  - Renk rolleri: teal = eylem, turuncu = dikkat (işveren çağrısı), gri = pasif.
//  - 8pt ızgara: AppSpacing.xs/sm/md/lg/xl.
//  - Karanlık mod: sabit renk yerine AppColor token'ları.
//

import SwiftUI

struct MarketplaceEmptyView: View {

    /// İşveren ilan ekleme çağrısı — aynı ürünün web sitesi.
    private let employerSite = URL(string: "https://www.stajyeri.net")

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            header
            primaryAction
            guideCard
            employerPrompt
        }
        .padding(.horizontal, AppSpacing.screen)
        .padding(.top, AppSpacing.xl)
        .padding(.bottom, AppSpacing.xxl)
    }

    // MARK: - Başlık

    private var header: some View {
        VStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(AppColor.primarySoft)
                    .frame(width: 72, height: 72)
                Image(systemName: "briefcase")
                    .font(.system(size: 30, weight: .regular))
                    .foregroundColor(AppColor.primary)
            }
            .accessibilityHidden(true)

            Text("Şu an açık staj ilanı yok")
                .fontSectionTitle()
                .foregroundColor(AppColor.navy)
                .multilineTextAlignment(.center)

            Text("Pazaryeri yeni açılıyor — işletmeler ilanlarını ekledikçe burada görünecek. Bu arada kendini hazırla: ilan geldiğinde başvurman tek dokunuş.")
                .fontBody()
                .foregroundColor(AppColor.textSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Tekincil eylem

    private var primaryAction: some View {
        NavigationLink {
            FieldTestView()
        } label: {
            Text("Alan Seçim Testini Çöz")
                .fontAppButton()
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .background(AppColor.primary)
                .foregroundColor(AppColor.onBrand)
                .cornerRadius(AppRadius.md)
        }
        .buttonStyle(PressableStyle())
        .actionShadow()
        .accessibilityLabel("Alan Seçim Testini Çöz")
    }

    // MARK: - Rehber satırları

    private var guideCard: some View {
        CardView(padding: AppSpacing.sm) {
            VStack(spacing: 0) {
                NavigationLink {
                    CVView()
                } label: {
                    guideRow(icon: "doc.text",
                             title: "CV'ni Hazırla",
                             subtitle: "Başvuruya hazır özgeçmişini oluştur.")
                }
                .buttonStyle(PressableStyle())

                Rectangle()
                    .fill(AppColor.border)
                    .frame(height: 0.5)

                NavigationLink {
                    PatikaView()
                } label: {
                    guideRow(icon: "map",
                             title: "Staj Patikası",
                             subtitle: "Çıraktan ustaya yol haritanı çıkar.")
                }
                .buttonStyle(PressableStyle())

                Rectangle()
                    .fill(AppColor.border)
                    .frame(height: 0.5)

                NavigationLink {
                    InterviewQuestionsView()
                } label: {
                    guideRow(icon: "text.book.closed",
                             title: "Mülakat Soruları",
                             subtitle: "İlk staj mülakatında sorulacak sorular ve cevapları.")
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    private func guideRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: AppSpacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                    .fill(AppColor.primarySoft)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppColor.primary)
            }
            .frame(width: 32, height: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15.5, weight: .medium))
                    .foregroundColor(AppColor.textStrong)
                Text(subtitle)
                    .font(.system(size: 12.5, weight: .regular))
                    .foregroundColor(AppColor.textSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: AppSpacing.xs)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(AppColor.textFaint)
        }
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: 50)
        .contentShape(Rectangle())
    }

    // MARK: - İşveren çağrısı (dikkat rengi = turuncu)

    @ViewBuilder
    private var employerPrompt: some View {
        if let employerSite {
            Link(destination: employerSite) {
                employerPromptContent
            }
            .accessibilityLabel("İşveren misin? İlanını stajyeri.net üzerinden ekleyebilirsin.")
        }
    }

    private var employerPromptContent: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "building.2")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(AppColor.accent)
                .frame(width: 24)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("İşveren misin?")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(AppColor.accent)
                Text("İlanını stajyeri.net üzerinden ekleyebilirsin.")
                    .font(.system(size: 12.5, weight: .regular))
                    .foregroundColor(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: AppSpacing.xs)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(AppColor.accent)
                .accessibilityHidden(true)
        }
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColor.accentSoft)
        .cornerRadius(AppRadius.md)
    }
}

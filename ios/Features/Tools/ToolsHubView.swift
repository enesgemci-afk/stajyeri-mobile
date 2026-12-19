//
//  ToolsHubView.swift
//  Stajyeri
//
//  Kariyer Araçları hub ekranı — dört yeni aracın giriş noktası.
//

import SwiftUI

struct ToolsHubView: View {

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                ListGroup(header: "Kariyer Araçları") {
                    NavigationLink {
                        PatikaView()
                    } label: {
                        ListRow(icon: "map.fill",
                                iconColor: AppColor.primary,
                                iconBackground: AppColor.primarySoft,
                                title: "Staj Patikası",
                                subtitle: "Çıraktan Ustaya Yol Haritası")
                    }
                    .buttonStyle(.plain)

                    ListDivider()

                    NavigationLink {
                        InterviewQuestionsView()
                    } label: {
                        ListRow(icon: "questionmark.bubble.fill",
                                iconColor: AppColor.primary,
                                iconBackground: AppColor.primarySoft,
                                title: "Mülakat Soruları",
                                subtitle: "Staj Mülakatında Sorulan Sorular")
                    }
                    .buttonStyle(.plain)

                    ListDivider()

                    NavigationLink {
                        OnYaziView()
                    } label: {
                        ListRow(icon: "doc.text.fill",
                                iconColor: AppColor.primary,
                                iconBackground: AppColor.primarySoft,
                                title: "Ön Yazı Örnekleri",
                                subtitle: "Hazır Şablonlar")
                    }
                    .buttonStyle(.plain)

                    ListDivider()

                    NavigationLink {
                        BlogListView()
                    } label: {
                        ListRow(icon: "book.fill",
                                iconColor: AppColor.primary,
                                iconBackground: AppColor.primarySoft,
                                title: "Kariyer Blogu",
                                subtitle: "Ücret hakları, belgeler, sınavlar ve başvuru taktikleri — sade dille.")
                    }
                    .buttonStyle(.plain)
                }

                // İşverenlere tek, küçük çıkış — uygulama öğrenci odaklıdır.
                // İlan verme ve başvuru yönetimi web'de (www.stajyeri.net).
                Link(destination: URL(string: "https://www.stajyeri.net")!) {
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
                            Text("İlan vermek ve başvuruları yönetmek için web'i kullan.")
                                .font(.system(size: 12.5, weight: .regular))
                                .foregroundColor(AppColor.textSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: AppSpacing.xs)

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(AppColor.accent)
                            .accessibilityHidden(true)
                    }
                    .padding(AppSpacing.md)
                    .background(AppColor.accentSoft, in: RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
                    .contentShape(Rectangle())
                }
                .accessibilityLabel("İşveren misin? İlan vermek ve başvuruları yönetmek için web'i kullan.")
            }
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxxl)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Kariyer Araçları")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ToolsHubView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ToolsHubView()
        }
    }
}

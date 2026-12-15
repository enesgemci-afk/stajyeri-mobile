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

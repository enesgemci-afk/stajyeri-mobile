//
//  RootView.swift
//  Stajyeri
//
//  Oturum yönlendirmesi (site ile aynı akış):
//    • Giriş yapılmamışsa da uygulama GEZİLEBİLİR (misafir modu) —
//      ilanlara göz atar, araçları kullanır.
//    • Başvuru/favori gibi hesap gerektiren işlemlerde giriş istenir
//      (bkz. AppRouter.presentLogin).
//

import SwiftUI

struct RootView: View {

    @EnvironmentObject private var session: SessionManager

    var body: some View {
        Group {
            switch session.state {
            case .loading:
                ZStack {
                    AppColor.bg.ignoresSafeArea()
                    LoadingView(message: "Stajyeri.net yükleniyor...")
                }
            case .signedOut:
                // Misafir modu: uygulamayı giriş yapmadan gezebilir.
                MainTabView()
            case .signedIn:
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: session.state == .loading)
    }
}

// MARK: - Önizleme

struct RootView_Previews: PreviewProvider {
    static var previews: some View {
        RootView()
            .environmentObject(SessionManager.shared)
    }
}
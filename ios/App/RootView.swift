//
//  RootView.swift
//  Stajyeri
//
//  Oturum yönlendirmesi: token varsa Ana Sayfa (MainTabView), yoksa Giriş.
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
                LoginView()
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
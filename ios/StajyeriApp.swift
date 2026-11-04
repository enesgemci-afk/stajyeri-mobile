//
//  StajyeriApp.swift
//  Stajyeri
//
//  Uygulama girişi. Oturum kontrolü RootView üzerinden yapılır.
//

import SwiftUI

@main
struct StajyeriApp: App {

    @StateObject private var session = SessionManager.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
                .tint(AppColor.primary)
                .task {
                    await session.bootstrap()
                }
        }
    }
}
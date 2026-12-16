//
//  OnYaziViewModel.swift
//  Stajyeri
//
//  Ön yazı şablonlarının kopyalama durumu.
//

import Foundation
import Combine
import UIKit

@MainActor
final class OnYaziViewModel: ObservableObject {

    @Published private(set) var copiedExampleID: String?

    /// "Kopyalandı" geri bildirimini sıfırlayan görev.
    /// Yeni kopyalama yapıldığında iptal edilir; aksi halde eski görev
    /// yeni kopyayı erken sıfırlar.
    private var copyResetTask: Task<Void, Never>?

    var examples: [OnYaziExampleItem] {
        OnYaziContent.examples
    }

    var tips: [String] {
        OnYaziContent.tips
    }

    func copy(_ example: OnYaziExampleItem) {
        UIPasteboard.general.string = example.body
        copiedExampleID = example.id

        // Dokunsal geri bildirim — kopyalandı (Android ile aynı)
        Haptics.light()

        // Önceki geri bildirim görevi iptal edilir — yeni kopyayı erken sıfırlamasın.
        copyResetTask?.cancel()
        copyResetTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            guard self?.copiedExampleID == example.id else { return }
            self?.copiedExampleID = nil
        }
    }
}

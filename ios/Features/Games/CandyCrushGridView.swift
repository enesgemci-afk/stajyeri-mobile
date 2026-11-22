//
//  CandyCrushGridView.swift
//  Stajyeri
//
//  Eşleştirme oyunu (test ekranı) — tasarım sistemine tam uyumlu.
//  Kural: iki komşu şekli yer değiştir, yan yana 3+ aynı şekli patlat.
//
//  Tasarım tokenları: AppColor, AppSpacing, AppRadius, font yardımcıları.
//  Şeker renkleri tasarım sisteminin sembolik renkleridir:
//  teal=eylem, turuncu=dikkat, yeşil=onay, mavi=bilgi, sarı=bekleme, kırmızı=hata.
//

import SwiftUI

// MARK: - Şeker türü

/// 6 şeker — tasarım sisteminin sembolik renkleriyle birebir eşleşir.
enum CandyKind: Int, CaseIterable {
    case teal = 0
    case orange = 1
    case green = 2
    case blue = 3
    case yellow = 4
    case red = 5

    var color: Color {
        switch self {
        case .teal:   return AppColor.primary
        case .orange: return AppColor.accent
        case .green:  return AppColor.success
        case .blue:   return AppColor.info
        case .yellow: return AppColor.amber
        case .red:    return AppColor.danger
        }
    }

    var symbol: String {
        switch self {
        case .teal:   return "circle.fill"
        case .orange: return "triangle.fill"
        case .green:  return "square.fill"
        case .blue:   return "diamond.fill"
        case .yellow: return "star.fill"
        case .red:    return "heart.fill"
        }
    }

    var name: String {
        switch self {
        case .teal:   return "turkuaz daire"
        case .orange: return "turuncu üçgen"
        case .green:  return "yeşil kare"
        case .blue:   return "mavi elmas"
        case .yellow: return "sarı yıldız"
        case .red:    return "kırmızı kalp"
        }
    }
}

// MARK: - Oyun ekranı

struct CandyCrushGridView: View {

    /// 4×4 tahta — düz dizi (0...15). row = index / 4, col = index % 4
    @State private var board: [Int] = Array(repeating: 0, count: 16)
    @State private var selectedIndex: Int? = nil
    @State private var score: Int = 0
    @State private var bestScore: Int = 0
    @State private var isResolving = false
    @State private var hasStarted = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 4)

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                scoreCard
                boardGrid
                howToPlay
                PrimaryButton(title: "Yeni Oyun") {
                    startNewGame()
                }
                .padding(.horizontal, AppSpacing.md)
            }
            .padding(.horizontal, AppSpacing.screen)
            .padding(.vertical, AppSpacing.lg)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .navigationTitle("Eşleştirme Oyunu")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !hasStarted {
                hasStarted = true
                startNewGame()
            }
        }
    }

    // MARK: - Puan kartı

    private var scoreCard: some View {
        HStack(spacing: AppSpacing.md) {
            ProgressRing(progress: min(Double(score) / 500.0, 1.0),
                         size: 44,
                         lineWidth: 4)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(score) puan")
                    .fontHero()
                    .foregroundColor(AppColor.textStrong)
                Text(bestScore > 0 ? "En iyi: \(bestScore) puan" : "500 puana ulaş")
                    .fontMeta()
                    .foregroundColor(AppColor.textSoft)
            }

            Spacer(minLength: 0)
        }
        .padding(AppSpacing.md)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Puan \(score), en iyi \(bestScore)")
    }

    // MARK: - Tahta

    private var boardGrid: some View {
        LazyVGrid(columns: columns, spacing: AppSpacing.sm) {
            ForEach(0..<16, id: \.self) { index in
                CandyCellView(kind: CandyKind(rawValue: board[index]) ?? .teal,
                              isSelected: selectedIndex == index)
                    .onTapGesture { handleTap(index) }
                    .accessibilityLabel(cellAccessibilityLabel(index))
                    .accessibilityAddTraits(.isButton)
            }
        }
        .padding(AppSpacing.md)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        .disabled(isResolving)
    }

    /// Hücre başına erişilebilirlik etiketi.
    private func cellAccessibilityLabel(_ index: Int) -> String {
        let kind = CandyKind(rawValue: board[index]) ?? .teal
        let row = index / 4 + 1
        let col = index % 4 + 1
        var label = "\(kind.name), satır \(row) sütun \(col)"
        if selectedIndex == index { label += ", seçili" }
        return label
    }

    // MARK: - Nasıl oynanır

    private var howToPlay: some View {
        Text("İki komşu şekle dokunarak yer değiştir. Yan yana 3 aynı şekil patlar ve puan kazandırır. Zincirleme eşleşmeler daha çok puan verir.")
            .fontMeta()
            .foregroundColor(AppColor.textSoft)
            .multilineTextAlignment(.center)
            .padding(.horizontal, AppSpacing.md)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Oyun mantığı

    /// Yeni, eşleşmesiz tahta üretir.
    private func startNewGame() {
        if score > bestScore { bestScore = score }
        score = 0
        selectedIndex = nil
        isResolving = false

        var candidate: [Int]
        repeat {
            candidate = (0..<16).map { _ in Int.random(in: 0..<CandyKind.allCases.count) }
        } while !findMatches(in: candidate).isEmpty

        withAnimation(.easeOut(duration: 0.25)) {
            board = candidate
        }
    }

    /// Dokunma akışı: seç → komşuya dokun → yer değiştir → eşleşme varsa çöz.
    private func handleTap(_ index: Int) {
        guard !isResolving else { return }

        if let first = selectedIndex {
            if first == index {
                // Aynı hücreye ikinci dokunuş: seçimi kaldır.
                withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                    selectedIndex = nil
                }
                return
            }
            if isAdjacent(first, index) {
                trySwap(first, index)
            } else {
                withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                    selectedIndex = index
                }
            }
        } else {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                selectedIndex = index
            }
        }
    }

    /// İki hücre komşu mu? (yatay veya dikey)
    private func isAdjacent(_ a: Int, _ b: Int) -> Bool {
        let dr = abs(a / 4 - b / 4)
        let dc = abs(a % 4 - b % 4)
        return dr + dc == 1
    }

    /// Yer değiştirir; eşleşme yoksa geri alır.
    private func trySwap(_ a: Int, _ b: Int) {
        isResolving = true
        selectedIndex = nil

        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
            board.swapAt(a, b)
        }

        if findMatches(in: board).isEmpty {
            // Eşleşme yok — geri al.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                    board.swapAt(a, b)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    isResolving = false
                }
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                resolveBoard()
            }
        }
    }

    /// Eşleşmeleri patlatır, üsttekileri düşürür, yenilerini doldurur;
    /// zincir eşleşmeler olursa sürdürür.
    private func resolveBoard() {
        let matches = findMatches(in: board)
        guard !matches.isEmpty else {
            isResolving = false
            return
        }

        score += matches.count * 10

        withAnimation(.easeIn(duration: 0.2)) {
            collapseAndRefill(matched: matches)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            resolveBoard()
        }
    }

    /// Eşleşen hücreleri kaldırır; sütunları aşağı düşürür, boşluğu yukarıdan doldurur.
    private func collapseAndRefill(matched: Set<Int>) {
        for col in 0..<4 {
            // Sütunu alttan üste tarayıp eşleşmeyenleri topla (altta kalacaklar).
            var surviving: [Int] = []
            for row in (0..<4).reversed() {
                let idx = row * 4 + col
                if !matched.contains(idx) {
                    surviving.append(board[idx])
                }
            }
            // Üstteki boşlukları yeni şekerle doldur.
            while surviving.count < 4 {
                surviving.append(Int.random(in: 0..<CandyKind.allCases.count))
            }
            // Sütunu geri yaz (surviving[0] en alt).
            for row in 0..<4 {
                board[(3 - row) * 4 + col] = surviving[row]
            }
        }
    }

    /// 3+ yan yana (yatay/dikey) dizilimleri bulur.
    private func findMatches(in grid: [Int]) -> Set<Int> {
        var matches = Set<Int>()

        // Yatay dizilimler
        for row in 0..<4 {
            var run = 1
            for col in 1..<4 {
                let idx = row * 4 + col
                let prev = idx - 1
                if grid[idx] == grid[prev] {
                    run += 1
                } else {
                    run = 1
                }
                if run >= 3 {
                    for k in 0..<run {
                        matches.insert(idx - k)
                    }
                }
            }
        }

        // Dikey dizilimler
        for col in 0..<4 {
            var run = 1
            for row in 1..<4 {
                let idx = row * 4 + col
                let prev = idx - 4
                if grid[idx] == grid[prev] {
                    run += 1
                } else {
                    run = 1
                }
                if run >= 3 {
                    for k in 0..<run {
                        matches.insert(idx - k * 4)
                    }
                }
            }
        }

        return matches
    }
}

// MARK: - Hücre görünümü

private struct CandyCellView: View {
    let kind: CandyKind
    let isSelected: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .fill(kind.color.opacity(isSelected ? 0.30 : 0.16))

            Image(systemName: kind.symbol)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(kind.color)
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .stroke(isSelected ? AppColor.textStrong : AppColor.border,
                        lineWidth: isSelected ? 2 : 0.5)
        )
        .scaleEffect(isSelected ? 1.06 : 1.0)
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: isSelected)
        .contentShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
    }
}

// MARK: - Önizleme

struct CandyCrushGridView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            CandyCrushGridView()
        }
        .preferredColorScheme(.dark)
    }
}

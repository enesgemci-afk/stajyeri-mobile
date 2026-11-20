// swift-tools-version:5.9
import SwiftUI

// MARK: - Candy Crush Grid View
// A matching game demo using the Stajyeri design system
//
// Kullanılan tasarım tokenları:
// - AppColor: primary, secondary, success, info, warning, error, teal, orange, bg, border, text*
// - AppSpacing: xxxs through lg
// - AppRadius: sm, md
// - AppConstants: brandName

/// Candy (kârta) öğesi
struct Candy: Identifiable, Hashable {
    let id = UUID()
    var colorIndex: Int
    var isSelected: Bool = false
    var isMatched: Bool = false
    
    static let colorCount = 12
}

/// 4x4 matching grid using design system tokens
struct CandyCrushGridView: View {
    // 4x4 grid - 16 candies
    @State private var grid: [[Candy]] = []
    @State private var selectedIndex: Int?  // linear index 0..15
    @State private var matchedIndices: Set<Int> = []
    
    // Design system color palette for candies
    private let candyColorIndices: [Int] = [0,1,2,3, 4,5,6,7, 8,9,10,11, 0,1,2,3] // 16 values cycling
    
    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            // Header with design system tokens
            HStack {
                Text("Candy Crush 🍬")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(AppColor.textStrong)
                    .accessibilityLabel("Candy Crush başlık")
                
                Spacer()
                
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppColor.success)
                    Text("125")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(AppColor.textMedium)
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 10)
                .background(AppColor.surface)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
                .accessibilityElement(children: .compress)
            }
            .padding(AppSpacing.md)
            .background(AppColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous).stroke(AppColor.border, lineWidth: 0.5))
            
            // Grid
            ScrollView {
                LazyVGrid(columns: gridColumns, spacing: AppSpacing.sm) {
                    ForEach(0..<16, id: \.self) { index in
                        CandyCell(
                            candy: $grid[index / 4][index % 16].self,
                            colorIndex: index,
                            isSelected: selectedIndex == index,
                            isMatched: matchedIndices.contains(index),
                            onTap: { tapCell(index: index) }
                        )
                        .accessibilityLabel("Candy \(index + 1)")
                        .accessibilityValue(selectedIndex != nil ? "Seçili" : "Seçili değil")
                    }
                }
                .padding(AppSpacing.md)
            }
            
            // Action bar - single primary button per spec
            HStack(spacing: AppSpacing.md) {
                Button("Karıştır") {
                    mixCandies()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppColor.teal)
                .accessibilityLabel("Karıştır butonu")
                
                Button("Temizle") {
                    clearMatches()
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("Temizle butonu")
                
                Spacer()
                
                HStack(spacing: 4) {
                    Text("Eşleşme:")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppColor.textSoft)
                    
                    Text("\(matchedIndices.count)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(AppColor.success)
                }
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xs)
                .background(AppColor.surface.opacity(0.5))
                .clipShape(Capsule())
            }
            .padding(AppSpacing.md)
        }
        .background(AppColor.bg.ignoresSafeArea())
        .onAppear(perform: initializeGrid)
        .onChange(of: matchedIndices) { _, new in
            if !new.isEmpty {
                // Small haptic/visual feedback
                print("✅ \(new.count) candy eşleşti!")
            }
        }
    }
    
    // MARK: - Grid Layout
    
    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 4)
    }
    
    // MARK: - Lifecycle
    
    func initializeGrid() {
        // Initialize 4x4 grid with randomized colors using design tokens
        grid = (0..<4).map { row in
            (0..<4).map { col in
                Candy(colorIndex: candyColorIndices[(row * 4 + col) % candyColorIndices.count])
            }
        }
    }
    
    // MARK: - Cell Actions
    
    func tapCell(index: Int) {
        guard selectedIndex == nil else {
            // Deselect or handle second tap
            selectedIndex = nil
            return
        }
        
        selectedIndex = index
    }
    
    func swap(at i: Int, with j: Int) {
        grid.swapAt(i, j)
        checkMatches()
        selectedIndex = nil
    }
    
    func checkMatches() {
        var newMatches: Set<Int> = []
        
        // Horizontal matches (1-based: 3 in a row)
        for row in 0..<4 {
            for col in 0..<2 {  // col 0,1 -> can have col, col+1, col+2
                let idx1 = row * 4 + col
                let idx2 = row * 4 + col + 1
                let idx3 = row * 4 + col + 2
                if grid[idx1 / 4][idx1 % 4].colorIndex == grid[idx2 / 4][idx2 % 4].colorIndex &&
                   grid[idx2 / 4][idx2 % 4].colorIndex == grid[idx3 / 4][idx3 % 4].colorIndex {
                    newMatches.formUnion([idx1, idx2, idx3])
                }
            }
        }
        
        // Vertical matches
        for col in 0..<4 {
            for row in 0..<2 {
                let idx1 = row * 4 + col
                let idx2 = (row + 1) * 4 + col
                let idx3 = (row + 2) * 4 + col
                if grid[idx1 / 4][idx1 % 4].colorIndex == grid[idx2 / 4][idx2 % 4].colorIndex &&
                   grid[idx2 / 4][idx2 % 4].colorIndex == grid[idx3 / 4][idx3 % 4].colorIndex {
                    newMatches.formUnion([idx1, idx2, idx3])
                }
            }
        }
        
        matchedIndices.formUnion(newMatches)
        
        if !newMatches.isEmpty {
            // Animation then refill
            withAnimation(.easeInOut(duration: 0.3)) {
                // Matched candies will visually disappear
            }
            
            // Refill after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                refillMatched()
            }
        }
    }
    
    func refillMatched() {
        // Replace matched positions with new random colors
        for index in matchedIndices {
            let row = index / 4
            let col = index % 4
            grid[row][col].colorIndex = Int.random(in: 0..<Candy.colorCount)
        }
        matchedIndices.removeAll()
        selectedIndex = nil
    }
    
    func mixCandies() {
        for row in 0..<4 {
            for col in 0..<4 {
                let idx = row * 4 + col
                grid[row][col].colorIndex = Int.random(in: 0..<Candy.colorCount)
            }
        }
        matchedIndices.removeAll()
        selectedIndex = nil
    }
    
    func clearMatches() {
        matchedIndices.removeAll()
    }
}

// MARK: - Candy Cell View

struct CandyCell: View {
    @Binding var candy: Candy
    let colorIndex: Int
    let isSelected: Bool
    let isMatched: Bool
    let onTap: () -> Void
    
    // Map color index to AppColor using design system palette
    private var color: AppColor {
        AppColor.allCases[colorIndex % AppColor.allCases.count]
        // Fallback if allCases doesn't exist:
        // primary, secondary, tertiary, quaternary, success, info, warning, error, teal, orange, purple, pink
    }
    
    var body: some View {
        Button(action: onTap) {
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .fill(cellBackgroundColor)
                .frame(height: 56)
                .frame(maxWidth: .infinity)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(borderColor, lineWidth: 0.5)
                )
                .overlay(cellContent)
                .scaleEffect(cellScale)
                .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityLabel(cellAccessibilityLabel)
    }
    
    // MARK: - Computed Properties
    
    private var cellBackgroundColor: Color {
        if isMatched {
            return color.opacity(0.3)
        }
        if isSelected {
            return color.shade(0.1) // darker when selected
        }
        return color
    }
    
    private var borderColor: Color {
        if isMatched {
            return AppColor.success.opacity(0.5)
        }
        if isSelected {
            return AppColor.teal
        }
        return AppColor.border
    }
    
    private var cellScale: CGFloat {
        if isMatched || isSelected {
            return 1.05
        }
        return 1.0
    }
    
    private var cellContent: some View {
        ZStack {
            // Color indicator (small rectangle)
            if !isMatched {
                Rectangle()
                    .fill(color)
                    .frame(width: 20, height: 20)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.xs, style: .continuous))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }
            
            // Index text (for debugging/accessibility)
            Text("\(colorIndex + 1)")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white)
                .minimumScaleFactor(0.5)
        }
    }
    
    private var cellAccessibilityLabel: String {
        if isMatched {
            return "Eşleşen kârta, index \(colorIndex + 1)"
        }
        if isSelected {
            return "Seçili kârta, renk index \(colorIndex + 1)"
        }
        return "Kârta, renk index \(colorIndex + 1), tekrar dokunarak seçin"
    }
}

// MARK: - AppColor Extension (design system)

extension AppColor {
    // Simple mapping for demo - in real code this comes from Asset catalog
    static let allCases: [AppColor] = [
        .primary, .secondary, .tertiary, .quaternary,
        .success, .info, .warning, .error,
        .teal, .orange, .purple, .pink
    ]
    
    var shade: (Double) -> Color {
        { factor in
            // Simple shade implementation
            Color(self).opacity(factor)
        }
    }
}

// MARK: - Preview

struct CandyCrushGridView_Previews: PreviewProvider {
    static var previews: some View {
        CandyCrushGridView()
            .preferredColorScheme(.dark)
            .environment(\.locale, .init(identifier: "tr_TR"))
    }
}

// MARK: - Supporting Types

// Design system renk enum (partial - only used values)
enum AppColor: String, CaseIterable, Identifiable {
    case primary = "primary"
    case secondary = "secondary"
    case tertiary = "tertiary"
    case quaternary = "quaternary"
    case success = "success"
    case info = "info"
    case warning = "warning"
    case error = "error"
    case teal = "teal"
    case orange = "orange"
    case purple = "purple"
    case pink = "pink"
    
    var id: String { rawValue }
    
    // For demo: map to Color (would be Asset catalog colors in real app)
    var color: Color {
        switch self {
        case .primary:    return Color("AppColorPrimary")    ?? .blue
        case .secondary:  return Color("AppColorSecondary")  ?? .gray
        case .tertiary:   return Color("AppColorTertiary")   ?? .green
        case .quaternary: return Color("AppColorQuaternary") ?? .orange
        case .success:    return Color("AppColorSuccess")    ?? .green
        case .info:       return Color("AppColorInfo")       ?? .blue
        case .warning:    return Color("AppColorWarning")    ?? .orange
        case .error:      return Color("AppColorError")      ?? .red
        case .teal:       return Color("AppColorTeal")       ?? .teal
        case .orange:     return Color("AppColorOrange")     ?? .orange
        case .purple:     return Color("AppColorPurple")     ?? .purple
        case .pink:       return Color("AppColorPink")       ?? .pink
        }
    }
}

// Extension for Color from AppColor hex strings (design system convention)
extension Color {
    init?(_ appColor: AppColor) {
        // In real app: asset catalog lookup
        switch appColor {
        case .primary:    self = .blue
        case .secondary:  self = .gray
        case .tertiary:   self = .green
        case .quaternary: self = .orange
        case .success:    self = .green
        case .info:       self = .blue
        case .warning:    self = .orange
        case .error:      self = .red
        case .teal:       self = .teal
        case .orange:     self = .orange
        case .purple:     self = .purple
        case .pink:       self = .pink
        }
    }
}

// Helper extension for Color.opacity (already available, but explicit)
extension Color {
    func shade(_ factor: Double) -> Color {
        opacity(factor)
    }
}

// GridColumns helper (already available from SwiftUI, but keeping for clarity)
extension GridItem {
    static var flexible: GridItem { GridItem(.flexible()) }
}
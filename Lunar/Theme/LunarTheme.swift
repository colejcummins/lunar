import SwiftUI

enum LunarTheme {
    static let background = Color(red: 0.039, green: 0.039, blue: 0.043) // #0A0A0B
    static let elevated = Color(red: 0.075, green: 0.075, blue: 0.082) // #131315
    static let text = Color(red: 0.945, green: 0.941, blue: 0.925) // #F1F0EC
    static let secondaryText = Color(red: 0.45, green: 0.45, blue: 0.47)
    static let tertiaryText = Color(red: 0.32, green: 0.32, blue: 0.34)
    /// Soft lunar silver — the only accent.
    static let accent = Color(red: 0.72, green: 0.74, blue: 0.78) // #B8BDC7
    static let hairline = Color.white.opacity(0.08)
    static let progressTrack = Color.white.opacity(0.08)
    static let progressFill = accent.opacity(0.85)

    static let displayFont: Font = .system(.largeTitle, design: .serif).weight(.medium)
    static let titleFont: Font = .system(.title2, design: .serif).weight(.medium)
    static let headlineFont: Font = .system(.headline, design: .rounded).weight(.semibold)
    static let bodyFont: Font = .system(.body, design: .rounded)
    static let captionFont: Font = .system(.caption, design: .rounded)
    static let monoFont: Font = .system(.body, design: .monospaced).weight(.medium)
}

struct LunarScreenBackground: View {
    var body: some View {
        ZStack {
            LunarTheme.background
            RadialGradient(
                colors: [
                    Color(red: 0.12, green: 0.13, blue: 0.16).opacity(0.55),
                    Color.clear
                ],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 420
            )
            LinearGradient(
                colors: [
                    Color.white.opacity(0.03),
                    Color.clear
                ],
                startPoint: .top,
                endPoint: .center
            )
        }
        .ignoresSafeArea()
    }
}

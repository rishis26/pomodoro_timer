import SwiftUI

enum PomoTheme {
    // MARK: - AMOLED Dark Color Palette
    static let background = Color(hex: 0x000000)
    static let surface = Color(hex: 0x0B0B0D)
    static let surfaceElevated = Color(hex: 0x141417)
    static let primary = Color(hex: 0xE96D38)
    static let primaryHover = Color(hex: 0xF27B48)
    static let textPrimary = Color(hex: 0xF5F2EA)
    static let textSecondary = Color(hex: 0x8E8A82)
    static let border = Color(hex: 0x222226)
    static let success = Color(hex: 0x65866B)
    static let focusRing = Color(hex: 0xE96D38)
    static let iconTileBackground = Color(hex: 0xF5F2EA)

    // MARK: - Restrained Shadows & Radii
    static let cardCornerRadius: CGFloat = 20
    static let pillCornerRadius: CGFloat = 999
    static let controlShadowColor = Color.black.opacity(0.45)
    static let surfaceShadowColor = Color.black.opacity(0.6)
    static let primaryShadowColor = Color(hex: 0xE96D38).opacity(0.28)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

import SwiftUI

extension Color {
    static let accent       = Color(hex: "#7C3AED")  // Purple — primary
    static let accentLight  = Color(hex: "#A78BFA")
    static let background   = Color(hex: "#0A0A0F")
    static let cardBg       = Color(hex: "#13131A")
    static let border       = Color(hex: "#1E1E2E")
    static let textPrimary  = Color(hex: "#F0F0F5")
    static let textMuted    = Color(hex: "#6E6E8A")
    static let danger       = Color(hex: "#EF4444")
    static let success      = Color(hex: "#22C55E")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

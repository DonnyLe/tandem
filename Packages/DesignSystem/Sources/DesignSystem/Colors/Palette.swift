import SwiftUI

/// The app's colors, named for how they look. Names and values match the Palette variables in Figma.
/// Light mode only for now.
public enum Palette {
    public static let offWhite = Color(hex: 0xFFFDFC)
    public static let cream = Color(hex: 0xF7F3F2)
    public static let sand = Color(hex: 0xECE7E8)
    public static let stone = Color(hex: 0xDAD3D2)
    public static let warmGray = Color(hex: 0x655E5C)
    public static let charcoal = Color(hex: 0x2A2625)

    public static let rose = Color(hex: 0xC99A99)
    public static let lightRose = Color(hex: 0xF7EEEE)
    public static let sage = Color(hex: 0xA3AC8B)
    public static let lightSage = Color(hex: 0xF0F2EA)
}

private extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

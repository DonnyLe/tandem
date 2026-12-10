import SwiftUI

extension Color {
    /// A color that switches between a light and a dark value with the system appearance.
    ///
    /// Built in code rather than an asset catalog so each value sits next to its Figma name in
    /// `Palette` and diffs read clearly in review.
    init(light: UInt32, dark: UInt32) {
        #if canImport(UIKit)
        self.init(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
        #elseif canImport(AppKit)
        // macOS only exists so `swift build` runs without a simulator; see Package.swift.
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
        #endif
    }
}

/// One 0–1 channel of a `0xRRGGBB` value; `shift` is 16 for red, 8 for green, 0 for blue.
private func channel(_ hex: UInt32, shift: UInt32) -> CGFloat {
    CGFloat((hex >> shift) & 0xFF) / 255
}

#if canImport(UIKit)
private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: channel(hex, shift: 16), green: channel(hex, shift: 8), blue: channel(hex, shift: 0), alpha: 1)
    }
}
#elseif canImport(AppKit)
private extension NSColor {
    convenience init(hex: UInt32) {
        self.init(srgbRed: channel(hex, shift: 16), green: channel(hex, shift: 8), blue: channel(hex, shift: 0), alpha: 1)
    }
}
#endif

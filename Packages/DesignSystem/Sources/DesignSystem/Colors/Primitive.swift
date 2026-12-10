/// Raw color values, copied from the Figma file's `Primitives` collection.
///
/// Internal on purpose: views use the semantic names in `Palette`, never these. Names mirror Figma,
/// e.g. `rose/400` is `rose400`. Change a value here and in Figma together.
enum Primitive {
    // MARK: Neutral (warm)

    static let neutral0: UInt32 = 0xFFFDFC
    static let neutral100: UInt32 = 0xF7F3F2
    static let neutral200: UInt32 = 0xECE7E8
    static let neutral300: UInt32 = 0xDAD3D2
    static let neutral400: UInt32 = 0xB3ABA9
    static let neutral500: UInt32 = 0x857D7B
    static let neutral600: UInt32 = 0x655E5C
    static let neutral700: UInt32 = 0x4A4442
    static let neutral800: UInt32 = 0x2A2625
    static let neutral900: UInt32 = 0x181514

    // MARK: Rose (me)

    static let rose100: UInt32 = 0xF7EEEE
    static let rose200: UInt32 = 0xEFDCDC
    static let rose300: UInt32 = 0xDDB7B6
    static let rose400: UInt32 = 0xC99A99
    static let rose500: UInt32 = 0xB07F80
    static let rose600: UInt32 = 0x9A6A6C
    static let rose700: UInt32 = 0x85565A
    static let rose800: UInt32 = 0x6A4247
    static let rose900: UInt32 = 0x4A2F33

    // MARK: Sage (partner)

    static let sage100: UInt32 = 0xF0F2EA
    static let sage200: UInt32 = 0xE1E6D6
    static let sage300: UInt32 = 0xBFC6AB
    static let sage400: UInt32 = 0xA3AC8B
    static let sage500: UInt32 = 0x8E9877
    static let sage600: UInt32 = 0x757F5F
    static let sage700: UInt32 = 0x5C6648
    static let sage800: UInt32 = 0x474F37
    static let sage900: UInt32 = 0x323827

    // MARK: Status
    // Teal and brick instead of green and pink, so a status never reads as "me" or "partner".

    static let success300: UInt32 = 0x9DC4C0
    static let success700: UInt32 = 0x2F6A66
    static let warning300: UInt32 = 0xE5C789
    static let warning700: UInt32 = 0x79551E
    static let danger300: UInt32 = 0xEAA597
    static let danger700: UInt32 = 0xA03C2C
}

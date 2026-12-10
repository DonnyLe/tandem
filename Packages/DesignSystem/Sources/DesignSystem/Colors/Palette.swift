import SwiftUI

/// Semantic colors for all general UI. Views use these, never raw hex or system colors like `.blue`.
///
/// Each name maps one-to-one to a variable in the Figma file's `Color` collections: drop the slashes
/// and camel-case the rest, so `background/primary` is `backgroundPrimary` and `me/subtle` is
/// `meSubtle`. Every color has a light and a dark value.
///
/// Rose and sage are reserved for the two partners. Everything else is a warm neutral, so the only
/// colors that mean something on screen are yours and your partner's.
public enum Palette {
    // MARK: Backgrounds and surfaces

    /// The screen background.
    public static let backgroundPrimary = Color(light: Primitive.neutral100, dark: Primitive.neutral900)
    /// Grouped sections and inset areas on top of `backgroundPrimary`.
    public static let backgroundSecondary = Color(light: Primitive.neutral200, dark: Primitive.neutral800)
    /// Cards and sheets.
    public static let surfaceCard = Color(light: Primitive.neutral0, dark: Primitive.neutral800)
    /// Hairline borders and dividers.
    public static let border = Color(light: Primitive.neutral300, dark: Primitive.neutral600)

    // MARK: Text

    public static let textPrimary = Color(light: Primitive.neutral900, dark: Primitive.neutral0)
    public static let textSecondary = Color(light: Primitive.neutral700, dark: Primitive.neutral200)
    public static let textTertiary = Color(light: Primitive.neutral600, dark: Primitive.neutral400)
    /// Text and icons on top of `accent`.
    public static let textOnAccent = Color(light: Primitive.neutral0, dark: Primitive.neutral900)

    // MARK: Accent
    // A warm charcoal rather than a hue, so buttons and links don't take either partner's side.

    /// Primary buttons, links and selected states.
    public static let accent = Color(light: Primitive.neutral800, dark: Primitive.neutral100)
    /// Quiet fills for secondary buttons and selected rows.
    public static let accentSubtle = Color(light: Primitive.neutral200, dark: Primitive.neutral700)

    // MARK: Partners
    // `me` and `partner` are fills (progress, avatars, dots). In light mode they are too light for
    // text on `backgroundPrimary`; if text needs a partner's color, add a darker token rather than
    // reusing these.

    /// The current user's color: dusty rose.
    public static let me = Color(light: Primitive.rose400, dark: Primitive.rose300)
    /// Tracks and tinted backgrounds behind `me`.
    public static let meSubtle = Color(light: Primitive.rose100, dark: Primitive.rose900)
    /// The partner's color: sage.
    public static let partner = Color(light: Primitive.sage400, dark: Primitive.sage300)
    /// Tracks and tinted backgrounds behind `partner`.
    public static let partnerSubtle = Color(light: Primitive.sage100, dark: Primitive.sage900)

    // MARK: Status

    public static let statusSuccess = Color(light: Primitive.success700, dark: Primitive.success300)
    public static let statusWarning = Color(light: Primitive.warning700, dark: Primitive.warning300)
    public static let statusDanger = Color(light: Primitive.danger700, dark: Primitive.danger300)
}

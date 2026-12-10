import CoreGraphics

/// Corner radii. Matches the Radius variables in Figma, except `full`: use `Capsule()` for pills.
public enum Radius {
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let xl: CGFloat = 24
}

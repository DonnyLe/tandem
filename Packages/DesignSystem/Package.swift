// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DesignSystem",
    // macOS is listed so `swift build` works on a Mac without a simulator. The app only ships on iOS.
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
    ],
    targets: [
        // No tests: it's color constants, checked by eye in PaletteGallery's preview.
        .target(name: "DesignSystem"),
    ]
)

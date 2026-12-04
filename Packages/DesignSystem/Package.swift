// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DesignSystem",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
    ],
    targets: [
        // No test target on purpose. DesignSystem is constants (colors, fonts, spacing)
        // and simple views, which are checked by eye in DesignSystemGallery's previews.
        // Add tests here if it gains real logic.
        .target(name: "DesignSystem"),
    ]
)

// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DesignSystem",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
    ],
    targets: [
        // No test target on purpose. DesignSystem's tests live in the app's TandemTests
        // target (#9): DesignSystem is UI code that only the app uses, its tests are
        // small, and one app test target is less to maintain than a separate target
        // plus its own CI jobs. GoalKit keeps its own tests because its logic runs
        // fast with `swift test`, without building the app.
        .target(name: "DesignSystem"),
    ]
)

// swift-tools-version: 6.2
import PackageDescription

// Runs the tests of the app's logic (`App/Core`) with `swift test`, on a Mac or on Linux, with no Simulator and no Xcode
// Cloud time. The app doesn't use it: Xcode builds every file from `project.yml`. So `App/Core` imports Foundation only.
let package = Package(
    name: "KaasuLogic",
    platforms: [.macOS("26.0")],
    targets: [
        .target(name: "Kaasu", path: "App/Core", swiftSettings: [.defaultIsolation(MainActor.self)]),
        .testTarget(
            name: "KaasuTests", dependencies: ["Kaasu"], path: "Tests/KaasuTests",
            swiftSettings: [.defaultIsolation(MainActor.self)]),
    ],
    swiftLanguageModes: [.v6]
)

// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MicSwitcher",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "MicSwitcher", path: "Sources/MicSwitcher")
    ]
)

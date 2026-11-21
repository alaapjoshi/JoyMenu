// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "JoyMenu",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "JoyMenuCore"),
        .executableTarget(name: "JoyMenu", dependencies: ["JoyMenuCore"]),
        .testTarget(name: "JoyMenuCoreTests", dependencies: ["JoyMenuCore"]),
    ]
)

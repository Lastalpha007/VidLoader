// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "VidLoad",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(name: "VidLoad", path: "Sources/VidLoad")
    ]
)

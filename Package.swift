// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Shukr",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Shukr", path: "Sources/Shukr")
    ]
)

// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ejectamundo",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "ejectamundo",
            path: "Sources/ejectamundo"
        )
    ]
)

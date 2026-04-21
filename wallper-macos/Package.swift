// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WallperMacOS",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "WallperMacOS",
            targets: ["WallperMacOS"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "WallperMacOS",
            path: "Sources",
            resources: [
                .copy("Resources")
            ]
        )
    ]
)

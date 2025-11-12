// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "caffy",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "caffy",
            targets: ["caffy"]
        ),
    ],
    targets: [
        .executableTarget(
            name: "caffy",
            dependencies: [],
            path: "Sources",
            resources: [
                .process("caffy.icns")
            ]
        ),
    ]
)

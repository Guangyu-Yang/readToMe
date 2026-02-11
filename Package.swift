// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ReadToMe",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.7.0"),
        .package(url: "https://github.com/apple/swift-testing.git", branch: "main"),
    ],
    targets: [
        .executableTarget(
            name: "ReadToMe",
            dependencies: ["SwiftSoup"],
            path: "Sources",
            linkerSettings: [
                .linkedFramework("WebKit"),
                .linkedFramework("AVFoundation"),
            ]
        ),
        .testTarget(
            name: "ReadToMeTests",
            dependencies: [
                "ReadToMe",
                .product(name: "Testing", package: "swift-testing"),
            ],
            path: "Tests"
        ),
    ]
)

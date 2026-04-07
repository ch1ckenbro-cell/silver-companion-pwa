// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SilverCompanion",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "SilverCompanion",
            targets: ["SilverCompanion"]
        )
    ],
    targets: [
        .executableTarget(
            name: "SilverCompanion"
        ),
    ],
    swiftLanguageModes: [.v6]
)

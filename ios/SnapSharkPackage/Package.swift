// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SnapSharkFeature",
    platforms: [.iOS(.v18)],
    products: [
        .library(
            name: "SnapSharkFeature",
            targets: ["SnapSharkFeature"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/clerk/clerk-ios", from: "1.7.5"),
    ],
    targets: [
        .target(
            name: "SnapSharkFeature",
            dependencies: [
                .product(name: "ClerkKit", package: "clerk-ios"),
            ]
        ),
        .testTarget(
            name: "SnapSharkFeatureTests",
            dependencies: [
                "SnapSharkFeature"
            ]
        ),
    ]
)

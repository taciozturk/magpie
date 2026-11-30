// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "magpie",
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "magpie",
            targets: ["magpie"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/taciozturk/magpieMath.git", branch: "main")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "magpie",
            dependencies: [
                .product(name: "magpieMath", package: "magpiemath")
            ],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "magpieTests",
            dependencies: ["magpie"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)

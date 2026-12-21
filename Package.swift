// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "HaUIHub",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "HaUIHub", targets: ["HaUIHub"])
    ],
    targets: [
        .target(name: "HaUIHub"),
        .testTarget(name: "HaUIHubTests", dependencies: ["HaUIHub"])
    ]
)

// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "MeshSDK",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(name: "MeshSDK", targets: ["MeshSDK"]),
    ],
    targets: [
        .target(
            name: "MeshSDK",
            path: "Sources/MeshSDK"
        ),
    ]
)

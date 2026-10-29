// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SuperGPersonalAPI",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "SuperGPersonalAPI", targets: ["SuperGPersonalAPI"]),
    ],
    targets: [
        .target(name: "SuperGPersonalAPI"),
        .testTarget(
            name: "SuperGPersonalAPITests",
            dependencies: ["SuperGPersonalAPI"]
        ),
    ]
)

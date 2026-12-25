// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "opened_files",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "opened-files", targets: ["opened_files"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "opened_files",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)

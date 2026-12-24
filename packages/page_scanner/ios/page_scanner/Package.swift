// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "page_scanner",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "page-scanner", targets: ["page_scanner"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "page_scanner",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ]
        )
    ]
)

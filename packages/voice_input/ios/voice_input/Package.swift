// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "voice_input",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "voice-input", targets: ["voice_input"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "voice_input",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)

// swift-tools-version: 5.9

import PackageDescription

// The bundled AnylineTireTreadSdk, pinned like in ../anyline_tire_tread_plugin.podspec.
// The release script updates both files together; keep these two lines adjacent.
let anylineTtrSdkVersion = "17.0.0"
let anylineTtrSdkChecksum = "bbb4702df8b0b67cadf41194c96aea3233be9a3dab924d4e4b9cc6bb7c6697aa"

// The SDK comes from the native TTR Swift package, so an app that also adds that
// package directly gets one copy of the SDK. A plugin-local binary target with the same
// name would fail to resolve next to it ("multiple packages declare targets with a
// conflicting name: 'AnylineTireTreadSdk'").

let package = Package(
    name: "anyline_tire_tread_plugin",
    platforms: [
        .iOS("15.0"),
    ],
    products: [
        .library(name: "anyline-tire-tread-plugin", targets: ["anyline_tire_tread_plugin"]),
    ],
    dependencies: [
        .package(url: "https://github.com/Anyline/anyline-tiretread-spm-module.git", exact: Version(stringLiteral: anylineTtrSdkVersion)),
    ],
    targets: [
        .target(
            name: "anyline_tire_tread_plugin",
            dependencies: [
                .product(name: "AnylineTireTreadSdk", package: "anyline-tiretread-spm-module"),
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy"),
            ]
        ),
    ]
)

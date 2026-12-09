// swift-tools-version: 6.1

import PackageDescription

var package = Package(
    name: "NimbusOguryKit",
    platforms: [.iOS(.v15)],
    products: [
        .library(
           name: "NimbusOguryKit",
           targets: ["NimbusOguryKit"])
    ],
    dependencies: [
        .package(url: "https://github.com/Ogury/ogury-sdk-spm", from: "5.2.0")
    ],
    targets: [
        .target(
            name: "NimbusOguryKit",
            dependencies: [
                .product(name: "NimbusKit", package: "nimbus-ios-sdk"),
                .product(name: "OgurySdk", package: "ogury-sdk-spm")
            ]
        ),
        .testTarget(
            name: "NimbusOguryKitTests",
            dependencies: ["NimbusOguryKit"],
            swiftSettings: [
                .swiftLanguageMode(.v5)
            ]
        ),
    ]
)

package.dependencies.append(.package(url: "https://github.com/adsbynimbus/nimbus-ios-sdk", from: "3.0.0"))

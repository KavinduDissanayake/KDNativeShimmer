// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "KDNativeShimmer",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "KDNativeShimmer",
            targets: ["KDNativeShimmer"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "KDNativeShimmer",
            dependencies: [],
            path: "Sources",
            exclude: ["Ss"],
            resources: [
                .process("KDNativeShimmer/PrivacyInfo.xcprivacy")
            ]
        ),
        .testTarget(
            name: "KDNativeShimmerTests",
            dependencies: ["KDNativeShimmer"],
            path: "Tests"
        )
    ],
    swiftLanguageVersions: [.v5]
)

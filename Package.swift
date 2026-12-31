// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ecma-48",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "ECMA 48",
            targets: ["ECMA 48"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ecma-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/terminal", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
    ],
    targets: [
        .target(
            name: "ECMA 48",
            dependencies: [
                .product(name: "ECMA", package: "ecma-publications"),
                .product(name: "Terminal", package: "terminal"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
            ]
        ),
        .testTarget(
            name: "ECMA 48 Tests",
            dependencies: [
                .target(name: "ECMA 48"),
                .product(name: "Random", package: "random"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}

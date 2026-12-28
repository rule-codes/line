// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "line",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Line", targets: ["Line"]), .library(name: "Line Test Support", targets: ["Line Test Support"])],
    traits: [
        .trait(name: "Point", description: "Lines of points and vectors in space")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/magnitude", branch: "main"),
        .package(url: "https://github.com/rule-codes/point", branch: "main"),
        .package(url: "https://github.com/rule-codes/vector", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
    ],
    targets: [
        .target(
            name: "Line",
            dependencies: [
                .product(name: "Magnitude", package: "magnitude", condition: .when(traits: ["Point"])),
                .product(name: "Point", package: "point", condition: .when(traits: ["Point"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Point"])),
            ]
        ),
        .target(
            name: "Line Test Support",
            dependencies: [.target(name: "Line")],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Line Tests",
            dependencies: [
                .target(name: "Line Test Support"),
                .target(name: "Line"),
                .product(name: "Point", package: "point"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Magnitude", package: "magnitude", condition: .when(traits: ["Point"])),
                .product(name: "Vector", package: "vector", condition: .when(traits: ["Point"])),
                .product(name: "Random", package: "random", condition: .when(traits: ["Point"])),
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

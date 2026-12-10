// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "line",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [.library(name: "Line", targets: ["Line"]), .library(name: "Line Test Support", targets: ["Line Test Support"])],
    dependencies: [
        .package(url: "https://github.com/rule-codes/point", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
    ],
    targets: [
        .target(name: "Line"),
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

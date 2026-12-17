// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "rossiya-snils-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsRossiyaSnils", targets: ["PublicProjectsRossiyaSnils"]),
    ],
    targets: [
        .target(name: "PublicProjectsRossiyaSnils", path: "implementations/swift/Sources/PublicProjectsRossiyaSnils"),
        .testTarget(name: "PublicProjectsRossiyaSnilsTests", dependencies: ["PublicProjectsRossiyaSnils"], path: "implementations/swift/Tests/PublicProjectsRossiyaSnilsTests"),
    ]
)

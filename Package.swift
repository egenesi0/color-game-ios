// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ColorEngine",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "ColorEngine", targets: ["ColorEngine"]),
    ],
    targets: [
        // The game rules (boards, timer, scoring, stats). No UI imports, so it builds and tests on Linux.
        .target(name: "ColorEngine"),
        .testTarget(name: "ColorEngineTests", dependencies: ["ColorEngine"]),
    ]
)

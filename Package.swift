// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MarpPreview",
    platforms: [
        .macOS("26.0")
    ],
    products: [
        .executable(name: "MarpPreview", targets: ["MarpPreview"])
    ],
    targets: [
        .executableTarget(
            name: "MarpPreview",
            path: "Sources/MarpPreview"
        ),
        .testTarget(
            name: "MarpPreviewTests",
            dependencies: ["MarpPreview"],
            path: "Tests/MarpPreviewTests"
        )
    ]
)

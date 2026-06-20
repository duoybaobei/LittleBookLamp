// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "LittleBookLamp",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "LittleBookLampCore", targets: ["LittleBookLampCore"])
    ],
    targets: [
        .target(
            name: "LittleBookLampCore",
            path: "Sources/LittleBookLampCore"
        ),
        .testTarget(
            name: "LittleBookLampTests",
            dependencies: ["LittleBookLampCore"],
            path: "Tests/LittleBookLampTests"
        )
    ]
)

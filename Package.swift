// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "WorkspaceRestore",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "WorkspaceRestore", targets: ["WorkspaceRestore"])
    ],
    targets: [
        .executableTarget(
            name: "WorkspaceRestore",
            path: "Sources/WorkspaceRestore",
            resources: [
                .process("Resources")
            ],
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("ApplicationServices")
            ]
        ),
        .testTarget(
            name: "WorkspaceRestoreTests",
            dependencies: ["WorkspaceRestore"],
            path: "Tests/WorkspaceRestoreTests"
        )
    ]
)

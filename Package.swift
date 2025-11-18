// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "YTDLGUI",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "ytdl_gui", targets: ["YTDLGUI"]),
    ],
    targets: [
        .executableTarget(
            name: "YTDLGUI",
            path: "Sources/YTDLGUI"
        ),
    ]
)

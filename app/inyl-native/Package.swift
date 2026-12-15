// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "InylNative",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "InylNative", targets: ["InylNativePlugin"])
    ],
    dependencies: [
        .package(name: "capacitor-ios", path: "../ios/App/CapApp-SPM/symlinks/capacitor-ios")
    ],
    targets: [
        .target(
            name: "InylNativePlugin",
            dependencies: [.product(name: "Capacitor", package: "capacitor-ios")],
            path: "ios/Sources/InylNativePlugin")
    ]
)

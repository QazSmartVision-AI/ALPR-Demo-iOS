// swift-tools-version: 5.9
import PackageDescription

// ALPR SDK as a prebuilt binary framework (built by AlprSDK-iOS/tools/build_xcframework.sh).
// The app links the ALPRSDK product from this package.
let package = Package(
    name: "ALPRSDK",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "ALPRSDK", targets: ["ALPRSDK"]),
    ],
    targets: [
        .binaryTarget(name: "ALPRSDK", path: "Frameworks/qsvalpr.xcframework"),
    ]
)

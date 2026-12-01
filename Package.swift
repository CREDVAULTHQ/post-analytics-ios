// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PostAnalytics",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [.library(name: "PostAnalytics", targets: ["PostAnalytics"])],
    targets: [.target(name: "PostAnalytics")]
)

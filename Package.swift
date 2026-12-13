// swift-tools-version:6.0
// Todelora for Mac (DEV). Built with SwiftPM; scripts/build-app.sh wraps the executable into Todelora Dev.app.
import PackageDescription

let package = Package(
    name: "HeyGendaMac",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "HeyGendaMac", targets: ["HeyGendaMac"])],
    dependencies: [.package(path: "HeyGendaKit")],
    targets: [
        .executableTarget(
            name: "HeyGendaMac",
            dependencies: [.product(name: "HeyGendaKit", package: "HeyGendaKit"), .product(name: "HeyGendaUI", package: "HeyGendaKit")],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)

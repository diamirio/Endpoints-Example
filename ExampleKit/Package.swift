// swift-tools-version:6.2

import PackageDescription

// ExampleKit holds everything that talks to a server. The app target only links this package, so the
// app never links EndpointsTesting. The previews and the tests do.

let package = Package(
    name: "ExampleKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(name: "ExampleKit", targets: ["ExampleKit"])
    ],
    dependencies: [
        // Endpoints 5 is not tagged yet. Replace the branch with `from: "5.0.0"` once it is.
        .package(url: "https://github.com/diamirio/Endpoints", branch: "leonardstruck-diamir-docc")
    ],
    targets: [
        .target(
            name: "ExampleKit",
            dependencies: [.product(name: "Endpoints", package: "Endpoints")]
        ),
        // Only SwiftUI previews live here. It is not a product, so no app can link it by accident.
        .target(
            name: "ExampleKitPreviews",
            dependencies: [
                "ExampleKit",
                .product(name: "Endpoints", package: "Endpoints"),
                .product(name: "EndpointsTesting", package: "Endpoints")
            ]
        ),
        .testTarget(
            name: "ExampleKitTests",
            dependencies: [
                "ExampleKit",
                .product(name: "Endpoints", package: "Endpoints"),
                .product(name: "EndpointsTesting", package: "Endpoints")
            ]
        )
    ]
)

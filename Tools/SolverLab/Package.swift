// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SolverLab",
    platforms: [.macOS(.v15)],
    dependencies: [.package(path: "../../Packages/NamiDomain")],
    targets: [
        .executableTarget(name: "SolverLab", dependencies: [
            .product(name: "NamiDomain", package: "NamiDomain")
        ]),
        .testTarget(name: "SolverLabTests", dependencies: [
            .product(name: "NamiDomain", package: "NamiDomain")
        ])
    ]
)

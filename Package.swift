// swift-tools-version: 6.0
import PackageDescription

let survicateVersion: Version = "10.1.0"

let reactNativeDefines: [(name: String, value: String)] = [
    ("RCT_NEW_ARCH_ENABLED", "1")
]

let package = Package(
    name: "react-native-survicate",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "react-native-survicate", targets: ["react-native-survicate"])
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
        .package(url: "https://github.com/Survicate/survicate-ios-sdk", exact: survicateVersion)
    ],
    targets: [
        .target(
            name: "react-native-survicate",
            dependencies: [
                .product(name: "ReactHeaders", package: "ReactNative"),
                .product(name: "ReactNativeHeaders", package: "ReactNative"),
                .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
                .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
                .product(name: "Survicate", package: "survicate-ios-sdk")
            ],
            path: "ios",
            exclude: [
                "SurvicateBindings.xcodeproj",
                "SurvicateBindings.xcworkspace",
                "survicate_ios_sdk.rb"
            ],
            publicHeadersPath: ".",
            cSettings: reactNativeDefines.map { .define($0.name, to: $0.value) },
            cxxSettings: reactNativeDefines.map { .define($0.name, to: $0.value) } + [
                .define("DEBUG", .when(configuration: .debug)),
                .define("NDEBUG", .when(configuration: .release))
            ],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("Foundation"),
                .linkedFramework("CoreText")
            ]
        )
    ],
    cxxLanguageStandard: .cxx20
)

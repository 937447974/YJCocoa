// swift-tools-version:5.9
//
//  Package.swift
//  YJCocoa
//

import PackageDescription

let package = Package(
    name: "YJCocoa",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "YJCocoa",
            type: .static,
            targets: ["YJCocoa"]
        )
    ],
    targets: [
        // Swift 源码
        .target(
            name: "YJCocoaSwift",
            path: "YJCocoa/Classes",
            exclude: ["System/OC"]
        ),
        // Objective-C 源码（含底层系统 C 封装）
        // 命名为 YJCocoaObjC 而非 YJCocoaOC，避免与 SPMHeaders 中的 YJCocoaOC.h 同名，
        // 否则 SwiftPM 会将其作为 umbrella header 导致其余头文件不进入模块
        // SwiftPM 的 Clang target 只将 publicHeadersPath 根目录加入头文件搜索路径，
        // 通过 SPMHeaders 下的扁平符号链接使跨目录的 #import "xxx.h" 可解析
        .target(
            name: "YJCocoaObjC",
            dependencies: ["YJCocoaSwift"],
            path: "YJCocoa",
            exclude: [
                "Assets",
                "YJCocoa.swift",
                "Classes/AppFrameworks",
                "Classes/DeveloperTools",
                "Classes/System/Dispatch",
                "Classes/System/Pthread",
                "Classes/System/Security"
            ],
            publicHeadersPath: "Cocoa/SPMHeaders"
        ),
        // Swift/Objective-C 统一入口，对外只暴露 YJCocoa 这一个模块；其余 target 均为内部拆分
        .target(
            name: "YJCocoa",
            dependencies: ["YJCocoaSwift", "YJCocoaObjC"],
            path: "YJCocoa",
            exclude: ["Assets", "Classes", "Cocoa"],
            sources: ["YJCocoa.swift"]
        )
    ],
    swiftLanguageVersions: [.v5]
)

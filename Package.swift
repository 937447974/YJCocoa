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
        // Objective-C 底层系统封装
        .target(
            name: "YJCocoaSystemOC",
            dependencies: ["YJCocoaSwift"],
            path: "YJCocoa/Classes/System/OC",
            publicHeadersPath: "."
        ),
        // Objective-C Cocoa 框架封装
        // 头文件通过 SPMHeaders 下的扁平符号链接暴露，使跨目录的 #import "xxx.h" 可解析
        .target(
            name: "YJCocoaOC",
            dependencies: ["YJCocoaSwift", "YJCocoaSystemOC"],
            path: "YJCocoa/Cocoa",
            publicHeadersPath: "SPMHeaders"
        ),
        // Swift/Objective-C 统一入口，对外只暴露 YJCocoa 这一个模块；其余 target 均为内部拆分
        .target(
            name: "YJCocoa",
            dependencies: ["YJCocoaSwift", "YJCocoaOC", "YJCocoaSystemOC"],
            path: "YJCocoa",
            exclude: ["Assets", "Classes", "Cocoa"],
            sources: ["YJCocoa.swift"]
        )
    ]
)

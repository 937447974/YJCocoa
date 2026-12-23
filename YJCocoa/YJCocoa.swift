@_exported import YJCocoaSwift
@_exported import YJCocoaSystemOC
@_exported import YJCocoaOC

// SwiftPM 不支持 ObjC 与 Swift 混合 target，以下公开桥接声明用于让 YJCocoa-Swift.h
// 自动 @import 各子模块，使 ObjC 侧 `@import YJCocoa;` 即可访问全部声明
@objc public final class YJCocoaOCBridge: YJNSLog {

    @objc public static func bridge(_ block: cleanup_block_t) {}

}

@objc public final class YJCocoaSwiftBridge: YJPthreadMutex {}

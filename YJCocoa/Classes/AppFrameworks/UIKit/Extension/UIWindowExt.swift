//
//  UIWindowExt.swift
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2019/9/4.
//  Copyright © 2019 YJCocoa. All rights reserved.
//

import UIKit

@objc
public extension UIWindow {
    /// 当前 UIWindow
    static var current: UIWindow? {
        let windows = UIApplication.shared.windows.reversed().filter({ $0.windowLevel == .normal })
        if windows.isEmpty {
            YJLog.logBlock(YJLogLevel.error, "不合理调用 UIWindow.current")
            return nil
        }
        if windows.count == 1 {
            return windows.first
        }
        for window in windows {
            if window.isKeyWindow, window.screen == UIScreen.main, !window.isHidden && window.alpha > 0 {
                return window
            }
        }
        return windows.first
    }
}

@objc
public extension UIWindowScene {
    // 当前 UIWindowScene
    static var current: UIWindowScene? {
        let connectedScenes = UIApplication.shared.connectedScenes
        return connectedScenes.filter({ $0.activationState == .foregroundActive })
            .first as? UIWindowScene
    }
}


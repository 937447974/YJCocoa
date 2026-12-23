//
//  CGSizeExt.swift
//  YJCocoa
//
//  Created by 阳君 on 2023/7/26.
//

import Foundation

/// UserDefaults 扩展
public extension CGSize {
    /// 扩大区域向上取整
    func ceil() -> CGSize {
        return CGSize(width: Darwin.ceil(self.width), height: Darwin.ceil(self.height))
    }
}

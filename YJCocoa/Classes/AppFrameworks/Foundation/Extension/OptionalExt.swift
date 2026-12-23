//
//  OptionalExt.swift
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  微信号:y937447974
//
//  Created by 阳君 on 2023/8/29.
//  Copyright © 2016-现在 YJCocoa. All rights reserved.
//

import UIKit

public extension Optional {
    /// Calls the specified function closure with this value as its argument.
    func `let`(_ closure: ((Wrapped) throws -> Void)) throws {
        if let self = self { try closure(self) }
    }
    
    /// Calls the specified function closure with this value as its argument.
    func `let`(_ closure: ((Wrapped)  -> Void))  {
        if let self = self { closure(self) }
    }
    
}

public extension Optional where Wrapped == Array<Any> {
    /// 判断数组是否为空
    var isEmpty: Bool {
        get { return self?.isEmpty ?? true }
    }
}

//
//  UITextViewExt.swift
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2019/10/22.
//  Copyright © 2016-现在 YJCocoa. All rights reserved.
//

import UIKit

fileprivate let fitsTextView = UITextView(frame: CGRect())
fileprivate let fitsRichtextTextView = UITextView(frame: CGRect())

@objc
public extension UITextView {
    
    /// 纯文本显示计算
    static func sizeThatFits(_ size: CGSize, font: UIFont, text: String) -> CGSize {
        fitsTextView.contentInset = UIEdgeInsets()
        return fitsTextView.sizeThatFits(size, font:font, text: text)
    }
    
    /// 纯文本显示计算
    func sizeThatFits(_ size: CGSize, font: UIFont, text: String) -> CGSize {
        self.font = font
        self.attributedText = nil
        self.text = text
        return self.sizeThatFits(size).ceil()
    }
    
    /// 富文本显示计算
    static func sizeThatFits(_ size: CGSize, text: NSAttributedString) -> CGSize {
        fitsRichtextTextView.contentInset = UIEdgeInsets()
        return fitsRichtextTextView.sizeThatFits(size, text: text)
    }
    
    /// 富文本显示计算
    func sizeThatFits(_ size: CGSize, text: NSAttributedString) -> CGSize {
        self.text = nil
        self.attributedText = text
        return self.sizeThatFits(size).ceil()
    }
    
    /// 设置标题
    /// - parameter color: 字体颜色
    /// - parameter font: 字体大小
    /// - parameter text: 标题
    func setText(_ text: String? = nil, font: UIFont, color: UIColor) {
        self.attributedText = nil
        self.textColor = color
        self.text = text
        self.font = font
    }
    
}

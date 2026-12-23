//
//  UIImageViewExt.swift
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2019/9/27.
//  Copyright © 2016-现在 YJCocoa. All rights reserved.
//

import UIKit
import Photos
import ImageIO
import CoreServices

let ImageAssetCache = NSCache<NSString, UIImage>()
let AssetIdentifier = UnsafeRawPointer.init(bitPattern: "yj_assetIdentifier".hashValue)!

/// UIImageView+PHAsset
@objc
public extension UIImageView {
    
    private var assetIdentifier: NSString {
        get { return objc_getAssociatedObject(self, AssetIdentifier) as! NSString }
        set { objc_setAssociatedObject(self, AssetIdentifier, newValue, .OBJC_ASSOCIATION_COPY_NONATOMIC) }
    }
    
    /// 清空 PHAsset 图片缓存
    static func removeCachingImagesForAllAssets() {
        ImageAssetCache.removeAllObjects()
    }
    
    /// 设置 PHAsset 图片
    func setImage(_ asset: PHAsset, placeholder: UIImage? = nil, progressHandler: PHAssetImageProgressHandler? = nil) {
        self.contentMode = .scaleAspectFill
        let scale = UIScreen.main.scale
        let size = CGSize(width: self.frameWidth * scale, height: self.frameHeight * scale)
        let key = asset.localIdentifier + "\(size)" as NSString
        self.assetIdentifier = key
        if let image = ImageAssetCache.object(forKey: key) {
            self.setAssetImage(image, identifier: key)
            return
        } else {
            self.image = placeholder
        }
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        options.progressHandler = progressHandler
        options.resizeMode = .fast
        PHImageManagerS.requestImage(for: asset, targetSize: size, contentMode: .aspectFill, options: options) { [weak self] (image, _) in
            guard let image = image else { return }
            ImageAssetCache.setObject(image, forKey: key)
            guard let assetIdentifier = self?.assetIdentifier, assetIdentifier == key else { return }
            DispatchQueue.asyncMain { [weak self] in
                self?.setAssetImage(image, identifier: key)
            }
        }
    }
    
    private func setAssetImage(_ image: UIImage, identifier: NSString) {
        guard self.assetIdentifier == identifier else { return }
        let flexibleHeight = image.size.width <= image.size.height
        self.autoresizingMask = flexibleHeight ? .flexibleHeight : .flexibleWidth
        self.image = image
    }
    
}

/// UIImageView+GIF
public extension UIImageView {
    
    func animatedImage(data: Data) {
        guard let gifImages = self.decodeGifImages(data: data) else {
            return
        }
        self.animationImages = gifImages.0
        self.animationDuration = gifImages.1
        self.startAnimating()
    }
    
    func decodeGifImages(data: Data) -> ([UIImage], TimeInterval)? {
        // kCGImageSourceShouldCache : 表示是否在存储的时候就解码
        // kCGImageSourceTypeIdentifierHint : 指明source type
        //这里的info是为了显示优化。提前解码，指定类型。
        let info: [String: Any] = [
            kCGImageSourceShouldCache as String: true,
            kCGImageSourceTypeIdentifierHint as String: kUTTypeGIF
        ]
        //然后通过CGImageSourceCreateWithData 方法创建一个CGImageSource 对象 。
        guard let imageSource = CGImageSourceCreateWithData(data as CFData, info as CFDictionary) else {
            YJLogError("创建 CGImageSource 失败")
            return nil
        }
        //获取gif的帧数
        let frameCount = CGImageSourceGetCount(imageSource)
        var gifDuration = 0.0
        var images = [UIImage]()
        for i in 0..<frameCount {
            //取出索引对应的图片
            guard let imageRef = CGImageSourceCreateImageAtIndex(imageSource, i, info as CFDictionary) else {
                YJLogError("取出对应的图片失败")
                return nil
            }
            if frameCount == 1 {
                // 单帧
                //infinity 解释: https://swifter.tips/math-number/
               gifDuration = .infinity
            } else {
                //1.获取gif没帧的时间间隔
                //获取到该帧图片的属性字典
                guard let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, i, nil) as? [String: Any] else {
                    YJLogError("获取帧图片属性字典失败")
                    return nil
                }
                //获取该帧图片中的GIF相关的属性字典
                guard let gifInfo = properties[kCGImagePropertyGIFDictionary as String] as? [String: Any] else {
                    YJLogError("获取GIF相关属性失败")
                    return nil
                }
                let defaultFrameDuration = 0.1
                //获取该帧图片的播放时间
                let unclampedDelayTime = gifInfo[kCGImagePropertyGIFUnclampedDelayTime as String] as? NSNumber
                //如果通过kCGImagePropertyGIFUnclampedDelayTime没有获取到播放时长，就通过kCGImagePropertyGIFDelayTime来获取，两者的含义是相同的；
                let delayTime = gifInfo[kCGImagePropertyGIFDelayTime as String] as? NSNumber
                let duration = unclampedDelayTime ?? delayTime
                guard let frameDuration = duration else {
                    YJLogError("获取帧时间间隔失败")
                    return nil
                }
                //对于播放时间低于0.011s的,重新指定时长为0.100s；
                let gifFrameDuration = frameDuration.doubleValue > 0.011 ? frameDuration.doubleValue : defaultFrameDuration
                //计算总时间
                gifDuration += gifFrameDuration
                //2.图片
                let frameImage = UIImage(cgImage: imageRef, scale: 1.0, orientation: .up)
                images.append(frameImage)
            }
        }
        return (images, gifDuration)
    }
    
}

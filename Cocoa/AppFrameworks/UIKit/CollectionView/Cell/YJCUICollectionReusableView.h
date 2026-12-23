//
//  YJUICollectionReusableView.h
//  YJUICollectionView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 16/7/8.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJUICollectionCellObject.h"
#import "YJCUICollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@class YJCUICollectionViewManager;
@protocol YJCUICollectionViewCellProtocol;

/** 头部|尾部*/
@interface YJCUICollectionReusableView : UICollectionReusableView <YJCUICollectionViewCellProtocol>

@property (nonatomic, weak, readonly) YJCUICollectionCellObject *cellObject;             ///< YJCUICollectionCellObject
@property (nonatomic, weak, readonly) YJCUICollectionViewManager *collectionViewManager; ///< YJCUICollectionViewManager

@end

NS_ASSUME_NONNULL_END

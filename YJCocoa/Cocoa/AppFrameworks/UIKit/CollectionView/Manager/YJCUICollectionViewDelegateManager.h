//
//  YJUICollectionViewDelegateManager.h
//  YJCollectionView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2016/10/18.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJCUICollectionViewCell.h"

@class YJCUICollectionViewManager;

/** UICollectionViewDelegate管理器*/
@interface YJCUICollectionViewDelegateManager : NSObject <UICollectionViewDelegate>

@property (nonatomic, weak, readonly) YJCUICollectionViewManager *manager; ///< YJCUICollectionViewManager

/**
 *  @abstract 初始化
 *
 *  @param manager YJCUICollectionViewManager
 *
 *  @return YJCUICollectionViewDelegateManager
 */
- (instancetype)initWithManager:(YJCUICollectionViewManager *)manager;

@end

//
//  YJUIPageViewCell.h
//  PageViewManager
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2017/2/9.
//  Copyright © 2017年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJUIPageViewCellObject.h"

NS_ASSUME_NONNULL_BEGIN

@class YJCUIPageViewManager;

/** page cell 显示*/
typedef void(^ YJCUIPageViewCellDidAppear)(NSInteger pageIndex);

/** PageView 的 cell 协议*/
@protocol YJCUIPageViewCellProtocol <NSObject>

@optional

/**
 *  @abstract 获取YJCUITableCellObject并自动填充模型。
 *
 *  @param cellModel 对应的Cell模型
 *
 *  @return YJCUITableCellObject
 */
+ (YJCUIPageViewCellObject *)cellObjectWithCellModel:(id)cellModel;

/**
 *  @abstract 刷新 YJCUIPageViewCell
 *
 *  @param cellObject       page封装的对象
 *  @param pageViewManager   YJCUIPageViewManager
 */
- (void)reloadDataWithPageViewCellObject:(YJCUIPageViewCellObject *)cellObject pageViewManager:(YJCUIPageViewManager *)pageViewManager;

/**
 *  @abstract 设置界面显示回调
 *
 *  @param cellDidAppear YJCUIPageViewCellDidAppear
 *
 */
- (void)setCellDidAppear:(YJCUIPageViewCellDidAppear)cellDidAppear;

@end


/** PageView 的 cell 基类*/
@interface YJCUIPageViewCell : UIViewController <YJCUIPageViewCellProtocol>

@property (nonatomic, weak,) YJCUIPageViewCellObject *cellObject;   ///< 封装的模型
@property (nonatomic, weak) YJCUIPageViewManager *pageViewManager; ///< YJCUIPageViewManager

@end

NS_ASSUME_NONNULL_END

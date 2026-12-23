//
//  YJUITableViewCell.h
//  YJUITableViewFactory
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 16/5/21.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJUITableCellObject.h"

NS_ASSUME_NONNULL_BEGIN

@class YJCUITableViewManager, YJUITableViewManager, YJUITableCellObject;

@protocol YJCUITableViewCellProtocol <NSObject>

@optional

@property (nonatomic, class, readonly) YJCUITableViewCellCreate cellCreate; ///< 获取初始化cell的方式

@property (nonatomic, class, readonly, weak) __kindof YJCUITableCellObject *cellObject; ///< 获取YJCUITableCellObject

/**
 *  @abstract 获取YJCUITableCellObject并自动填充模型。
 *
 *  @param cellModel 对应的Cell模型
 *
 *  @return YJCUITableCellObject
 */
+ (__kindof YJCUITableCellObject *)cellObjectWithCellModel:(id)cellModel;

+ (__kindof YJUITableCellObject *)sCellObject;
+ (__kindof YJUITableCellObject *)sCellObjectWithCellModel:(id)cellModel;

/**
 *  @abstract 获取cell的显示高。子类不实行时，会根据xib设置的高度自动计算高
 *
 *  @param cellObject cell封装的对象
 *
 *  @return CGFloat
 */
+ (CGFloat)tableViewManager:(YJCUITableViewManager *)tableViewManager heightForCellObject:(YJCUITableCellObject *)cellObject;

/**
 *  @abstract 刷新UITableViewCell
 *
 *  @param cellObject       刷新的 cell 模型
 *  @param tableViewManager YJCUITableViewManager
 */
- (void)reloadDataWithCellObject:(YJCUITableCellObject *)cellObject tableViewManager:(YJCUITableViewManager *)tableViewManager;

@end

/** UITableViewCell基类（*/
@interface YJCUITableViewCell : UITableViewCell <YJCUITableViewCellProtocol>

@property (nonatomic, weak, readonly) YJCUITableCellObject *cellObject;        ///< YJCUITableCellObject
@property (nonatomic, weak, readonly) YJCUITableViewManager *tableViewManager; ///< YJCUITableViewManager

// 兼容swift版本
@property (nonatomic, weak, readonly) YJUITableCellObject *sCellObject;        ///< YJCUITableCellObject
@property (nonatomic, weak, readonly) YJUITableViewManager *sTableViewManager; ///< YJCUITableViewManager

@end

NS_ASSUME_NONNULL_END

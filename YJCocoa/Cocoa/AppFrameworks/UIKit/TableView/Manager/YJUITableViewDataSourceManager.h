//
//  YJUITableViewDataSourceManager.h
//  YJTableView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2016/10/17.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJUITableViewCell.h"
#import "YJUITableViewHeaderFooterView.h"

NS_ASSUME_NONNULL_BEGIN

@class YJCUITableViewManager;

/** UITableViewDataSource管理器*/
@interface YJCUITableViewDataSourceManager : NSObject <UITableViewDataSource>

@property (nonatomic, weak, readonly) YJCUITableViewManager *manager; ///< YJCUITableViewManager

/**
 *  @abstract 初始化
 *
 *  @param manager YJCUITableViewManager
 *
 *  @return YJCUITableViewDataSourceManager
 */
- (instancetype)initWithManager:(YJCUITableViewManager *)manager;

/**
 *  @abstract 根据cellObject创建UITableViewCell
 *
 *  @param cellObject YJCUITableCellObject
 *
 *  @return UITableViewCell
 */
- (__kindof UITableViewCell *)dequeueReusableCellWithCellObject:(YJCUITableCellObject *)cellObject;

/**
 *  @abstract 根据 cellObject 创建 UITableViewHeaderFooterView
 *
 *  @param cellObject YJCUITableCellObject
 *
 *  @return UITableViewHeaderFooterView
 */
- (__kindof UITableViewHeaderFooterView *)dequeueReusableHeaderFooterViewWithCellObject:(YJCUITableCellObject *)cellObject;

/**
 *  @abstract 快速刷新已加载cell
 *
 *  @param cellObjects NSArray<YJCUITableCellObject *>
 */
- (void)reloadRowsAtIndexPaths:(NSArray<YJCUITableCellObject *> *)cellObjects;

@end

NS_ASSUME_NONNULL_END

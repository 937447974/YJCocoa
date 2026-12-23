//
//  YJUITableViewManager.h
//  YJTableView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2016/10/17.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJUITableViewDataSourceManager.h"
#import "YJUITableViewDelegateManager.h"
#import "YJUIScrollViewManager.h"

NS_ASSUME_NONNULL_BEGIN

/** YJCUITableViewManager的代理*/
@protocol YJCUITableViewManagerDelegate <YJCUIScrollViewManagerDelegate>

@optional

/**
 *  @abstract 用户点击整个Cell
 *
 *  @param manager    UITableView管理器
 *  @param cellObject 用户点击的cell数据
 */
- (void)tableViewManager:(YJCUITableViewManager *)manager didSelectCellWithCellObject:(YJCUITableCellObject *)cellObject;

@end


/** UITableView管理器*/
@interface YJCUITableViewManager : NSObject

@property (nonatomic, strong) NSMutableArray<YJCUITableCellObject *> *dataSourcePlain; ///< 数据源单组
@property (nonatomic, strong) NSMutableArray<NSMutableArray<YJCUITableCellObject *> *> *dataSourceGrouped; ///< 数据源多组
@property (nonatomic, strong) NSMutableArray<YJCUITableCellObject *> *dataSourceHeader; ///< 数据源头

@property (nonatomic, weak, nullable) id<YJCUITableViewManagerDelegate> delegate; ///< YJCUITableViewManagerDelegate

@property (nonatomic, weak, readonly) UITableView *tableView; ///< UITableView

@property (nonatomic, strong, readonly) YJCUITableViewDataSourceManager *dataSourceManager; ///< YJCUITableViewDataSourceManager
@property (nonatomic, strong, readonly) YJCUITableViewDelegateManager *delegateManager; ///< YJCUITableViewDelegateManager
@property (nonatomic, strong, readonly) YJCUIScrollViewManager *scrollViewManager; ///< YJCUIScrollViewManager

/**
 *  @abstract 初始化YJCUITableViewManager
 *  @discusstion 会自动填充设置tableView.dataSource=self.dataSourceManager; tableView.delegate=self.delegateManager;
 *
 *  @param tableView UITableView
 *
 *  @return YJCUITableViewManager
 */
- (instancetype)initWithTableView:(UITableView *)tableView;

/**
 *  @abstract 添加UITableView的AOP代理
 *  @discusstion VC想实现UITableViewDataSource和UITableViewDelegate时，又不想替换框架中的方法，可通过此方法添加
 *
 *  @param delegate id<UITableViewDataSource, UITableViewDelegate>
 */
- (void)addTableViewAOPDelegate:(id)delegate;

@end

NS_ASSUME_NONNULL_END

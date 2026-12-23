//
//  YJUICollectionViewDataSourceManager.h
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

NS_ASSUME_NONNULL_BEGIN

@class YJCUICollectionViewManager;

@interface YJCUICollectionViewDataSourceManager : NSObject <UICollectionViewDataSource>

@property (nonatomic, strong, readonly) NSMutableArray<YJCUICollectionCellObject *> *dataSourceHeader; ///< SectionHeader数据源
@property (nonatomic, strong, readonly) NSMutableArray<YJCUICollectionCellObject *> *dataSourceFooter; ///< SectionFooter数据源

@property (nonatomic, weak, readonly) YJCUICollectionViewManager *manager; ///< YJCUICollectionViewManager

/**
 *  @abstract 初始化
 *
 *  @param manager YJCUICollectionViewManager
 *
 *  @return YJCUICollectionViewDataSourceManager
 */
- (instancetype)initWithManager:(YJCUICollectionViewManager *)manager;

/**
 *  @abstract 根据cellObject创建UICollectionViewCell
 *
 *  @param cellObject YJCUICollectionCellObject
 *
 *  @return UICollectionViewCell
 */
- (__kindof UICollectionViewCell *)dequeueReusableCellWithCellObject:(YJCUICollectionCellObject *)cellObject;

/**
 *  @abstract 快速刷新已加载cell
 *
 *  @param cellObjects NSArray<YJCUICollectionCellObject *>
 */
- (void)reloadItemsAtCellObjects:(NSArray<YJCUICollectionCellObject *> *)cellObjects;

@end

NS_ASSUME_NONNULL_END

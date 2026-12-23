//
//  YJUICollectionViewManager.h
//  YJCollectionView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2016/10/18.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJCUICollectionViewDataSourceManager.h"
#import "YJCUICollectionViewDelegateFlowLayoutManager.h"
#import "YJUIScrollViewManager.h"

NS_ASSUME_NONNULL_BEGIN

/** CollectionViewManager的协议*/
@protocol YJCUICollectionViewManagerDelegate <YJCUICollectionViewCellProtocol, YJCUIScrollViewManagerDelegate>

@optional

/**
 *  @abstract 用户点击整个Cell
 *  @discusstion 线程安全
 *
 *  @param manager    YJCUICollectionViewManager
 *  @param cellObject 用户点击的 cell
 */
- (void)collectionViewManager:(YJCUICollectionViewManager *)manager didSelectCellWithCellObject:(YJCUICollectionCellObject *)cellObject;

@end

/** UICollectionView管理器*/
@interface YJCUICollectionViewManager : NSObject

@property (nonatomic, strong) NSMutableArray<YJCUICollectionCellObject *> *dataSourcePlain; ///< 数据源单组
@property (nonatomic, strong) NSMutableArray<NSMutableArray<YJCUICollectionCellObject *> *> *dataSourceGrouped; ///< 数据源多组

@property (nonatomic, weak, nullable) id<YJCUICollectionViewManagerDelegate> delegate; ///< YJCUITableViewManagerDelegate

@property (nonatomic, weak, readonly) UICollectionView *collectionView; ///< UICollectionView

@property (nonatomic, strong, readonly) YJCUICollectionViewDataSourceManager *dataSourceManager; ///< YJCUICollectionViewDataSourceManager
@property (nonatomic, strong, readonly) YJCUICollectionViewDelegateFlowLayoutManager *delegateFlowLayoutManager; ///< YJCUICollectionViewDelegateFlowLayoutManager
@property (nonatomic, strong, readonly) YJCUIScrollViewManager *scrollViewManager; ///< YJCUIScrollViewManager

/**
 *  @abstract 抽象的初始化接口,会自动填充设置collectionView.dataSource = self;collectionView.delegate = self.tableViewDelegate;
 *
 *  @param collectionView UICollectionView
 *
 *  @return YJCUICollectionViewDataSource
 */
- (instancetype)initWithCollectionView:(UICollectionView *)collectionView;

/**
 *  @abstract 添加UICollectionView的AOP代理
 *  @discusstion VC想实现UICollectionViewDataSource和UICollectionViewDelegate时，又不想替换框架中的方法，可通过此方法添加
 *
 *  @param delegate id<UICollectionViewDataSource, UICollectionViewDelegate>
 */
- (void)addCollectionViewAOPDelegate:(id)delegate;

@end

NS_ASSUME_NONNULL_END

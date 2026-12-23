//
//  YJUICollectionViewCell.h
//  YJUICollectionView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 16/5/21.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJUICollectionCellObject.h"

NS_ASSUME_NONNULL_BEGIN

@class YJCUICollectionViewManager;

/** cell的协议*/
@protocol YJCUICollectionViewCellProtocol <NSObject>

@optional

@property (nonatomic, class, readonly) YJCUICollectionCellCreate cellCreate; ///< 获取初始化cell的方式

@property (nonatomic, class, readonly, weak) __kindof YJCUICollectionCellObject *cellObject; ///< 获取YJCUICollectionCellObject

/**
 *  @abstract 获取YJCUICollectionCellObject并自动填充模型。
 *
 *  @param cellModel 对应的Cell模型
 *
 *  @return YJCUICollectionCellObject
 */
+ (__kindof YJCUICollectionCellObject *)cellObjectWithCellModel:(id)cellModel;

/**
 *  @abstract 获取cell的显示Size。子类不实现时，会根据xib自动计算Size
 *
 *  @param collectionViewManager YJCUICollectionViewManager
 *  @param kind                  UICollectionElementKindSectionHeader | UICollectionElementKindSectionFooter
 *  @param cellObject            cell封装的对象
 *
 *  @return CGFloat
 */
+ (CGSize)collectionViewManager:(YJCUICollectionViewManager *)collectionViewManager viewForSupplementaryElementOfKind:(NSString *)kind referenceSizeForCellObject:(YJCUICollectionCellObject *)cellObject;

/**
 *  @abstract 刷新UICollectionReusableView
 *
 *  @param cellObject            YJCUICollectionCellObject
 *  @param collectionViewManager YJCUICollectionViewManager
 */
- (void)reloadDataWithCellObject:(YJCUICollectionCellObject *)cellObject collectionViewManager:(YJCUICollectionViewManager *)collectionViewManager;

/**
 *  @abstract 用户点击Cell中的某个控件，如按钮
 *
 *  @param cell       用户操作的cell
 *  @param cellObject cell携带的数据源
 */
- (void)collectionCell:(__kindof UICollectionReusableView *)cell sendWithCellObject:(YJCUICollectionCellObject *)cellObject;

@end

/** UICollectionViewCell基类*/
@interface YJCUICollectionViewCell : UICollectionViewCell <YJCUICollectionViewCellProtocol>

@property (nonatomic, weak, readonly) YJCUICollectionCellObject *cellObject;             ///< YJCUICollectionCellObject
@property (nonatomic, weak, readonly) YJCUICollectionViewManager *collectionViewManager; ///< YJCUICollectionViewManager

/**
 *  @abstract 获取cell的显示Size。子类不实现时，会根据xib自动计算Size
 *
 *  @param collectionViewManager UICollectionView管理器
 *  @param cellObject            cell封装的对象
 *
 *  @return CGFloat
 */
+ (CGSize)collectionViewManager:(YJCUICollectionViewManager *)collectionViewManager sizeForCellObject:(YJCUICollectionCellObject *)cellObject;

@end

NS_ASSUME_NONNULL_END

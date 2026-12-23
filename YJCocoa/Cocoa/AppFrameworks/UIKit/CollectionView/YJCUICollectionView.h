//
//  YJUICollectionView.h
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2018/6/9.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJCUICollectionViewManager.h"

NS_ASSUME_NONNULL_BEGIN

/** UICollectionView*/
@interface YJCUICollectionView : UICollectionView

@property (nonatomic, strong) NSMutableArray<YJCUICollectionCellObject *> *dataSourcePlain; ///< 数据源单组
@property (nonatomic, strong) NSMutableArray<NSMutableArray<YJCUICollectionCellObject *> *> *dataSourceGrouped; ///< 数据源多组

@property (nonatomic, strong) NSMutableArray<YJCUICollectionCellObject *> *dataSourceHeader; ///< SectionHeader数据源
@property (nonatomic, strong) NSMutableArray<YJCUICollectionCellObject *> *dataSourceFooter; ///< SectionFooter数据源

@property (nonatomic, strong, readonly) YJCUICollectionViewManager *manager; ///< 管理器

@end

NS_ASSUME_NONNULL_END

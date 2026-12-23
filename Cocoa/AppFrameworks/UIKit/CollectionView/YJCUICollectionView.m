//
//  YJUICollectionView.m
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2018/6/9.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//


#import "YJCUICollectionView.h"

@implementation YJCUICollectionView

- (instancetype)initWithFrame:(CGRect)frame collectionViewLayout:(UICollectionViewLayout *)layout {
    self = [super initWithFrame:frame collectionViewLayout:layout];
    if (self) {
        _manager = [[YJCUICollectionViewManager alloc] initWithCollectionView:self];
    }
    return self;
}

- (void)awakeFromNib {
    [super awakeFromNib];
    _manager = [[YJCUICollectionViewManager alloc] initWithCollectionView:self];
}

#pragma mark - getter
- (NSMutableArray<YJCUICollectionCellObject *> *)dataSourcePlain {
    return self.manager.dataSourcePlain;
}

- (void)setDataSourcePlain:(NSMutableArray<YJCUICollectionCellObject *> *)dataSourcePlain {
    self.manager.dataSourcePlain = dataSourcePlain;
}

- (NSMutableArray<NSMutableArray<YJCUICollectionCellObject *> *> *)dataSourceGrouped {
    return self.manager.dataSourceGrouped;
}

- (NSMutableArray<YJCUICollectionCellObject *> *)dataSourceHeader {
    return self.manager.dataSourceManager.dataSourceHeader;
}

- (NSMutableArray<YJCUICollectionCellObject *> *)dataSourceFooter {
    return self.manager.dataSourceManager.dataSourceFooter;
}

@end

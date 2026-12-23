//
//  YJUICollectionViewDataSourceManager.m
//  YJCollectionView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2016/10/18.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJCUICollectionViewDataSourceManager.h"
#import "YJCUICollectionViewManager.h"
#import "YJNSLog.h"
#import "YJCUICollectionReusableView.h"

@interface YJCUICollectionViewDataSourceManager ()

@property (nonatomic, strong) NSMutableSet<NSString *> *identifierSet; ///< 记录缓存过的identifier

@end

@implementation YJCUICollectionViewDataSourceManager

- (instancetype)initWithManager:(YJCUICollectionViewManager *)manager {
    self = [super init];
    if (self) {
        _manager = manager;
        self.identifierSet = [NSMutableSet set];
        _dataSourceHeader = [NSMutableArray array];
        _dataSourceFooter = [NSMutableArray array];
    }
    return self;
}

#pragma mark 快速刷新已加载cell
- (void)reloadItemsAtCellObjects:(NSArray<YJCUICollectionCellObject *> *)cellObjects; {
    YJCUICollectionViewCell *cell;
    for (YJCUICollectionCellObject *cellObject in cellObjects) {
        cell = [self.manager.collectionView cellForItemAtIndexPath:cellObject.indexPath];
        [cell reloadDataWithCellObject:cellObject collectionViewManager:self.manager];
    }
}

- (UICollectionViewCell *)dequeueReusableCellWithCellObject:(YJCUICollectionCellObject *)cellObject {
    if (![self.identifierSet containsObject:cellObject.reuseIdentifier]) {
        switch (cellObject.createCell) {
                case YJCUICollectionCellCreateClass: // 使用Class创建cell，即使用[[UICollectionViewCell alloc] initWithFrame:CGRectZero]创建cell
                [self.manager.collectionView registerClass:cellObject.cellClass forCellWithReuseIdentifier:cellObject.reuseIdentifier];
                break;
                case YJCUICollectionCellCreateXib: // 默认使用xib创建cell，推荐此方式
                [self.manager.collectionView registerNib:[UINib nibWithNibName:cellObject.cellName bundle:nil] forCellWithReuseIdentifier:cellObject.reuseIdentifier];
                break;
                case YJCUICollectionCellCreateStoryboard: // 使用soryboard创建cell时，请使用类名作为标识符
                // Soryboard中设置UICollectionViewCell类名作为Identifier
                break;
        }
        [self.identifierSet addObject:cellObject.reuseIdentifier];
    }
    YJCUICollectionViewCell *cell = [self.manager.collectionView dequeueReusableCellWithReuseIdentifier:cellObject.reuseIdentifier forIndexPath:cellObject.indexPath];
    [cell reloadDataWithCellObject:cellObject collectionViewManager:self.manager];
    return cell;
}

#pragma mark - UICollectionViewDataSource
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return self.manager.dataSourceGrouped.count;
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (_manager.dataSourceGrouped.count <= section) {
       YJLogError(@"[YJCocoa] 数组越界; selector:%@", NSStringFromSelector(_cmd));
        return 0;
    }
    return self.manager.dataSourceGrouped[section].count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    YJCUICollectionCellObject *cellObject;
    if (_manager.dataSourceGrouped.count <= indexPath.section || _manager.dataSourceGrouped[indexPath.section].count <= indexPath.item) {
        YJLogError(@"[YJCocoa] 数组越界; selector:%@", NSStringFromSelector(_cmd));
        cellObject = [YJCUICollectionViewCell cellObject];
    } else {
        cellObject = self.manager.dataSourceGrouped[indexPath.section][indexPath.item];
    }
    cellObject.indexPath = indexPath;
    UICollectionViewCell *cell = [self dequeueReusableCellWithCellObject:cellObject];
    return cell;
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    YJCUICollectionCellObject *cellObject;
    NSArray *dataSource = [UICollectionElementKindSectionHeader isEqualToString:kind] ? self.dataSourceHeader : self.dataSourceFooter;
    if (dataSource.count <= indexPath.section) {
        YJLogError(@"[YJCocoa] 数组越界; selector:%@", NSStringFromSelector(_cmd));
        cellObject = [YJCUICollectionReusableView cellObject];
    } else {
        cellObject = dataSource[indexPath.section];
    }
    cellObject.indexPath = indexPath;
    // 判断是否缓存
    NSString *identifier = [NSString stringWithFormat:@"%@-%@", kind, cellObject.cellName];
    if (![self.identifierSet containsObject:identifier]) {
        switch (cellObject.createCell) {
                case YJCUICollectionCellCreateClass: // 使用Class创建cell，即使用[[UICollectionReusableView alloc] initWithFrame:CGRectZero]创建cell
                [self.manager.collectionView registerClass:cellObject.cellClass forSupplementaryViewOfKind:kind withReuseIdentifier:identifier];
                break;
                case YJCUICollectionCellCreateXib: // 默认使用xib创建cell，推荐此方式
                [self.manager.collectionView registerNib:[UINib nibWithNibName:cellObject.cellName bundle:nil]  forSupplementaryViewOfKind:kind withReuseIdentifier:identifier];
                break;
                case YJCUICollectionCellCreateStoryboard: // 使用soryboard创建cell时，请使用类名作为标识符
                // Soryboard中设置UICollectionViewCell类名作为Identifier
                identifier = cellObject.cellName;
                break;
        }
        [self.identifierSet addObject:identifier];
    }
    // 读取缓存
    YJCUICollectionReusableView *rv = [self.manager.collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:identifier forIndexPath:indexPath];
    // 刷新数据
    [rv reloadDataWithCellObject:cellObject collectionViewManager:self.manager];
    return rv;
}

@end

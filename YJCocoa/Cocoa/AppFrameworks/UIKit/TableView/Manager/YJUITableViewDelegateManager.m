//
//  YJUITableViewDelegateManager.m
//  YJTableView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2016/10/17.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJUITableViewDelegateManager.h"
#import "YJUITableViewManager.h"
#import "UIView+YJUIViewGeometry.h"
#import "YJNSLog.h"

@interface YJCUITableViewDelegateManager ()

@property (nonatomic, weak, readwrite) YJCUITableViewManager *manager;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSNumber *> *cacheHeightDict;

@end

@implementation YJCUITableViewDelegateManager


#pragma mark - init
- (instancetype)initWithManager:(YJCUITableViewManager *)manager {
    self = [super init];
    if (self) {
        self.cacheHeightDict = [[NSMutableDictionary alloc] init];
        self.isCacheHeight = YES;
        self.manager = manager;
    }
    return self;
}

#pragma mark - 清除缓存
- (void)clearAllCacheHeight {
    [self.cacheHeightDict removeAllObjects];
}

- (void)clearCacheHeightWithCellObject:(YJCUITableCellObject *)cellObject {
    if (!cellObject.indexPath) {
        return;
    }
    [self.cacheHeightDict removeObjectForKey:[self getKeyFromCellObject:cellObject]];
}

- (void)clearCacheHeightWithCellObjects:(NSArray<YJCUITableCellObject *> *)cellObjects {
    for (YJCUITableCellObject *cellObject in cellObjects) {
        [self clearCacheHeightWithCellObject:cellObject];
    }
}

#pragma mark 获取cellObject对应的缓存key
- (NSString *)getKeyFromCellObject:(YJCUITableCellObject *)cellObject {
    switch (self.cacheHeightStrategy) {
        case YJCUITableViewCacheHeightDefault: // 根据相同的UITableViewCell类缓存高度
            return cellObject.cellName;
        case YJCUITableViewCacheHeightIndexPath: // 根据NSIndexPath对应的位置缓存高度
            return [NSString stringWithFormat:@"%ld-%ld", (long)cellObject.indexPath.section, (long)cellObject.indexPath.row];
        case YJCUITableViewCacheHeightClassAndIndexPath: // 根据类名和NSIndexPath双重绑定缓存高度
            return [NSString stringWithFormat:@"%@(%ld-%ld)", cellObject.cellName, (long)cellObject.indexPath.section, (long)cellObject.indexPath.row];
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForCellObject:(YJCUITableCellObject *)cellObject {
    // 存放缓存高的key
    NSString *key = [self getKeyFromCellObject:cellObject];
    CGFloat rowHeight = 0;
    if (self.isCacheHeight) {
        rowHeight = [self.cacheHeightDict objectForKey:key].floatValue;
        if (rowHeight) return rowHeight;
    }
    rowHeight = [cellObject.cellClass tableViewManager:self.manager heightForCellObject:cellObject];
    // 添加缓存
    if (self.isCacheHeight) {
        [self.cacheHeightDict setObject:[NSNumber numberWithFloat:rowHeight] forKey:key];
    }
    return rowHeight;
}

#pragma mark - UITableViewDelegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_manager.dataSourceGrouped.count <= indexPath.section || _manager.dataSourceGrouped[indexPath.section].count <= indexPath.row) {
        YJLogError(@"[YJCocoa] 数组越界; selector:%@", NSStringFromSelector(_cmd));
        return self.manager.tableView.rowHeight;
    }
    YJCUITableCellObject *cellObject = self.manager.dataSourceGrouped[indexPath.section][indexPath.row];
    cellObject.indexPath = indexPath;
    return [self tableView:tableView heightForCellObject:cellObject];
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (self.manager.dataSourceHeader.count <= section) {
        return 0;
    }
    YJCUITableCellObject *cellObject = self.manager.dataSourceHeader[section];
    cellObject.indexPath = [NSIndexPath indexPathForRow:0 inSection:section];
    return [self tableView:tableView heightForCellObject:cellObject];
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    if (self.manager.dataSourceHeader.count <= section) {
        return nil;
    }
    YJCUITableCellObject *cellObject = self.manager.dataSourceHeader[section];
    cellObject.indexPath = [NSIndexPath indexPathForRow:0 inSection:section];
    return [self.manager.dataSourceManager dequeueReusableHeaderFooterViewWithCellObject:cellObject];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_manager.dataSourceGrouped.count <= indexPath.section || _manager.dataSourceGrouped[indexPath.section].count <= indexPath.row) {
        YJLogError(@"[YJCocoa] 数组越界; selector:%@", NSStringFromSelector(_cmd));
        return;
    }
    YJCUITableCellObject *co = self.manager.dataSourceGrouped[indexPath.section][indexPath.row];
    !co.didSelectRowBlock?:co.didSelectRowBlock();
    if ([self.manager.delegate respondsToSelector:@selector(tableViewManager:didSelectCellWithCellObject:)]) {
        [self.manager.delegate tableViewManager:self.manager didSelectCellWithCellObject:co];
    }
}

@end

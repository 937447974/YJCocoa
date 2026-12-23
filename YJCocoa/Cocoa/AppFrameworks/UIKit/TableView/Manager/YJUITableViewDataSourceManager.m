//
//  YJUITableViewDataSourceManager.m
//  YJTableView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2016/10/17.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJUITableViewDataSourceManager.h"
#import "YJUITableViewManager.h"
#import "YJNSLog.h"

@interface YJCUITableViewDataSourceManager ()

@property (nonatomic, strong) NSMutableSet<NSString *> *identifierSet; ///< 记录缓存过的identifier

@end

@implementation YJCUITableViewDataSourceManager

- (instancetype)initWithManager:(YJCUITableViewManager *)manager {
    self = [super init];
    if (self) {
        _manager = manager;
        self.identifierSet = [NSMutableSet set];
    }
    return self;
}

#pragma mark 快速刷新已加载cell
- (void)reloadRowsAtIndexPaths:(NSArray<YJCUITableCellObject *> *)cellObjects; {
    YJCUITableViewCell *cell;
    for (YJCUITableCellObject *cellObject in cellObjects) {
        cell = [self.manager.tableView cellForRowAtIndexPath:cellObject.indexPath];
        [cell reloadDataWithCellObject:cellObject tableViewManager:self.manager];
    }
}

#pragma mark - UITableViewDataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.manager.dataSourceGrouped.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.manager.dataSourceGrouped.count <= section) {
        YJLogError(@"[YJCocoa] 数组越界; selector:%@", NSStringFromSelector(_cmd));
        return 0;
    }
    return [self.manager.dataSourceGrouped objectAtIndex:section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.manager.dataSourceGrouped.count <= indexPath.section || self.manager.dataSourceGrouped[indexPath.section].count <= indexPath.row) {
        YJLogError(@"[YJCocoa] 数组越界; selector:%@", NSStringFromSelector(_cmd));
        return [[YJCUITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"YJCUITableViewCell"];
    }
    YJCUITableCellObject *cellObject = self.manager.dataSourceGrouped[indexPath.section][indexPath.row];
    cellObject.indexPath = indexPath;
    return [self dequeueReusableCellWithCellObject:cellObject];
}

#pragma mark - 生成UITableViewCell
- (UITableViewCell *)dequeueReusableCellWithCellObject:(YJCUITableCellObject *)cellObject {
    if (![self.identifierSet containsObject:cellObject.reuseIdentifier]) {
        switch (cellObject.createCell) {
            case YJCUITableViewCellCreateClass:
                [self.manager.tableView registerClass:cellObject.cellClass forCellReuseIdentifier:cellObject.reuseIdentifier];
                break;
            case YJCUITableViewCellCreateXib:
                [self.manager.tableView registerNib:[UINib nibWithNibName:cellObject.cellName bundle:nil] forCellReuseIdentifier:cellObject.reuseIdentifier];
                break;
            case YJCUITableViewCellCreateSoryboard:
                break;
        }
        [self.identifierSet addObject:cellObject.reuseIdentifier];
    }
    YJCUITableViewCell *cell = [self.manager.tableView dequeueReusableCellWithIdentifier:cellObject.reuseIdentifier forIndexPath:cellObject.indexPath];
    [cell reloadDataWithCellObject:cellObject tableViewManager:self.manager];
    return cell;
}

- (UITableViewHeaderFooterView *)dequeueReusableHeaderFooterViewWithCellObject:(YJCUITableCellObject *)cellObject {
    if (![self.identifierSet containsObject:cellObject.reuseIdentifier]) {
        switch (cellObject.createCell) {
            case YJCUITableViewCellCreateClass:
                [self.manager.tableView registerClass:cellObject.cellClass forHeaderFooterViewReuseIdentifier:cellObject.reuseIdentifier];
                break;
            case YJCUITableViewCellCreateXib:
                [self.manager.tableView registerNib:[UINib nibWithNibName:cellObject.cellName bundle:nil] forHeaderFooterViewReuseIdentifier:cellObject.reuseIdentifier];
                break;
            case YJCUITableViewCellCreateSoryboard:
                break;
        }
        [self.identifierSet addObject:cellObject.reuseIdentifier];
    }
    YJCUITableViewHeaderFooterView *headerFooterView = [self.manager.tableView dequeueReusableHeaderFooterViewWithIdentifier:cellObject.reuseIdentifier];
    [headerFooterView reloadDataWithCellObject:cellObject tableViewManager:self.manager];
    return headerFooterView;
}

@end

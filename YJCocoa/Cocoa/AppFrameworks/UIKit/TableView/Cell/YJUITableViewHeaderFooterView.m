//
//  YJUITableViewHeaderFooterView.m
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2018/7/18.
//  Copyright © 2018年 YJCocoa. All rights reserved.
//

#import "YJUITableViewHeaderFooterView.h"
#import "YJUITableViewManager.h"
#import "YJNSFoundationOther.h"

@implementation UITableViewHeaderFooterView (YJCUITableView)

+ (CGFloat)tableViewManager:(YJCUITableViewManager *)tableViewManager heightForCellObject:(YJCUITableCellObject *)cellObject {
    switch (cellObject.createCell) {
        case YJCUITableViewCellCreateClass:
            return tableViewManager.tableView.sectionHeaderHeight;
        case YJCUITableViewCellCreateXib: {
            NSArray<UITableView *> *array = [[NSBundle mainBundle] loadNibNamed:cellObject.cellName owner:nil options:nil];
            return CGRectGetHeight(array.firstObject.frame);
        }
        case YJCUITableViewCellCreateSoryboard: {
            UITableViewCell *cell = [tableViewManager.tableView dequeueReusableCellWithIdentifier:cellObject.cellName];
            return CGRectGetHeight(cell.frame);
        }
    }
}

@end

@implementation YJCUITableViewHeaderFooterView

#pragma mark - getter & setter
- (NSString *)reuseIdentifier {
    NSString *reuseIdentifier = [super reuseIdentifier];
    if (reuseIdentifier) return reuseIdentifier;
    return YJNSStringFromClass(self.class);
}

#pragma mark - YJCUITableView
+ (YJCUITableViewCellCreate)cellCreate {
    return YJCUITableViewCellCreateClass;
}

+ (YJCUITableCellObject *)cellObject {
    YJCUITableCellObject *cellObject = [[YJCUITableCellObject alloc] initWithTableViewCellClass:self.class];
    cellObject.createCell = self.cellCreate;
    return cellObject;
}

+ (YJCUITableCellObject *)cellObjectWithCellModel:(id)cellModel {
    YJCUITableCellObject *cellObject = [self cellObject];
    cellObject.cellModel = cellModel;
    return cellObject;
}

+ (CGFloat)tableViewManager:(YJCUITableViewManager *)tableViewManager heightForCellObject:(YJCUITableCellObject *)cellObject {
    if ([self.class isEqual:YJCUITableViewHeaderFooterView.class]) {
        return 0;
    }
    switch (cellObject.createCell) {
        case YJCUITableViewCellCreateClass:
            return tableViewManager.tableView.sectionHeaderHeight;
        case YJCUITableViewCellCreateXib: {
            NSArray<UITableView *> *array = [[NSBundle mainBundle] loadNibNamed:cellObject.cellName owner:nil options:nil];
            return CGRectGetHeight(array.firstObject.frame);
        }
        case YJCUITableViewCellCreateSoryboard: {
            UITableViewCell *cell = [tableViewManager.tableView dequeueReusableCellWithIdentifier:cellObject.cellName];
            return CGRectGetHeight(cell.frame);
        }
    }
}

- (void)reloadDataWithCellObject:(YJCUITableCellObject *)cellObject tableViewManager:(YJCUITableViewManager *)tableViewManager {
    _cellObject = cellObject;
    _tableViewManager = tableViewManager;
}

#pragma mark - Swift
- (void)tableViewManager:(YJUITableViewManager *)tableViewManager reloadWith:(YJUITableCellObject *)cellObject {
    _sCellObject = cellObject;
    _sTableViewManager = tableViewManager;
}

@end

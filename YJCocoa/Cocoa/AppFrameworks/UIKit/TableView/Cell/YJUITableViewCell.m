//
//  YJUITableViewCell.m
//  YJUITableViewFactory
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 16/5/21.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJUITableViewCell.h"
#import "YJUITableViewManager.h"
#import "YJNSFoundationOther.h"
#if SWIFT_PACKAGE
@import YJCocoaSwift;
#else
#import <YJCocoa/YJCocoa-Swift.h>
#endif

#pragma mark - YJCUITableViewCell
@implementation YJCUITableViewCell

#pragma mark - init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        // 80%以上的业务都不会需要点击效果，故屏蔽
        self.selectionStyle = UITableViewCellSelectionStyleNone;
    }
    return self;
}

- (void)awakeFromNib {
    [super awakeFromNib];
    self.selectionStyle = UITableViewCellSelectionStyleNone;
}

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
    switch (cellObject.createCell) {
        case YJCUITableViewCellCreateClass:
            return tableViewManager.tableView.rowHeight;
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
+ (YJUITableCellObject *)sCellObject {
    return [[YJUITableCellObject alloc] initWithCellClass:self.class];
}

+ (YJUITableCellObject *)sCellObjectWithCellModel:(id)cellModel {
    YJUITableCellObject *cellObject = [self sCellObject];
    cellObject.cellModel = cellModel;
    return cellObject;
}

- (void)tableViewManager:(YJUITableViewManager *)tableViewManager reloadWith:(YJUITableCellObject *)cellObject {
    _sCellObject = cellObject;
    _sTableViewManager = tableViewManager;
}

@end

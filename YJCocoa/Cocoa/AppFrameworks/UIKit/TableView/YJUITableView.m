//
//  YJUITableView.h
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2018/6/9.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJUITableView.h"

@implementation YJCUITableView

- (instancetype)initWithFrame:(CGRect)frame style:(UITableViewStyle)style {
    self = [super initWithFrame:frame style:style];
    if (self) {
        self.manager = [[YJCUITableViewManager alloc] initWithTableView:self];
    }
    return self;
}

#pragma mark - getter
- (NSMutableArray<YJCUITableCellObject *> *)dataSourcePlain {
    return self.manager.dataSourcePlain;
}

- (void)setDataSourcePlain:(NSMutableArray<YJCUITableCellObject *> *)dataSourcePlain {
    self.manager.dataSourcePlain = dataSourcePlain;
}

- (NSMutableArray<NSMutableArray<YJCUITableCellObject *> *> *)dataSourceGrouped {
    return self.manager.dataSourceGrouped;
}

- (void)setDataSourceGrouped:(NSMutableArray<NSMutableArray<YJCUITableCellObject *> *> *)dataSourceGrouped {
    self.manager.dataSourceGrouped = dataSourceGrouped;
}

- (NSMutableArray<YJCUITableCellObject *> *)dataSourceHeader {
    return self.manager.dataSourceHeader;
}

- (void)setDataSourceHeader:(NSMutableArray<YJCUITableCellObject *> *)dataSourceHeader {
    self.manager.dataSourceHeader = dataSourceHeader;
}

@end

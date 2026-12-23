//
//  YJUIPageViewCell.m
//  PageViewManager
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2017/2/9.
//  Copyright © 2017年 YJCocoa. All rights reserved.
//

#import "YJUIPageViewCell.h"

@interface YJCUIPageViewCell ()

@property (nonatomic, copy) YJCUIPageViewCellDidAppear cellDidAppear;

@end

@implementation YJCUIPageViewCell

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    !self.cellDidAppear?:self.cellDidAppear(self.cellObject.pageIndex);
}

#pragma mark - YJCUIPageViewCellProtocol
+ (YJCUIPageViewCellObject *)cellObjectWithCellModel:(id)cellModel {
    YJCUIPageViewCellObject *co = [[YJCUIPageViewCellObject alloc] initWithPageClass:[self class]];
    co.cellModel = cellModel;
    return co;
}

- (void)reloadDataWithPageViewCellObject:(YJCUIPageViewCellObject *)cellObject pageViewManager:(YJCUIPageViewManager *)pageViewManager {
    self.cellObject = cellObject;
    self.pageViewManager = pageViewManager;
}

@end

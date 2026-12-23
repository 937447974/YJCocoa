//
//  YJUITableViewHeaderFooterView.h
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2018/7/18.
//  Copyright © 2018年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJUITableViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@class YJCUITableViewManager;


/** UITableViewHeaderFooterView 基类*/
@interface YJCUITableViewHeaderFooterView : UITableViewHeaderFooterView <YJCUITableViewCellProtocol>

@property (nonatomic, weak, readonly) YJCUITableCellObject *cellObject;        ///< YJCUITableCellObject
@property (nonatomic, weak, readonly) YJCUITableViewManager *tableViewManager; ///< YJCUITableViewManager

// swift 版本
@property (nonatomic, weak, readonly) YJUITableCellObject *sCellObject;        ///< YJCUITableCellObject
@property (nonatomic, weak, readonly) YJUITableViewManager *sTableViewManager; ///< YJCUITableViewManager

@end

NS_ASSUME_NONNULL_END


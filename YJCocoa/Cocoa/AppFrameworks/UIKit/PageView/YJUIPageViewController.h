//
//  YJUIPageViewController.h
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2018/6/10.
//  Copyright © 2018年 YJCocoa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YJUIPageViewManager.h"

NS_ASSUME_NONNULL_BEGIN

@class YJCUIPageViewController;
@protocol YJCUIPageViewControllerDelegate <NSObject>

/**
 *  @abstract 页面滑动
 *
 *  @param controller YJCUIPageViewController
 *  @param offset 偏移量[-1, 1]
 */
- (void)pageViewController:(YJCUIPageViewController *)controller didScrollOffset:(CGFloat)offset;

@end


/** UIPageViewController*/
@interface YJCUIPageViewController : UIPageViewController

@property (nonatomic, strong) YJCUIPageViewManager *manager; ///< 管理器
@property (nonatomic, strong) NSMutableArray<YJCUIPageViewCellObject *> *dataSourcePlain; ///< 数据源

@property (nonatomic, weak) id<YJCUIPageViewControllerDelegate> pageDelegate; ///< YJCUIPageViewControllerDelegate

/**
 *  @abstract 刷新pageVC
 */
- (void)reloadData;

@end

NS_ASSUME_NONNULL_END

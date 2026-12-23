//
//  YJUICollectionReusableView.m
//  YJUICollectionView
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 16/7/8.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJCUICollectionReusableView.h"
#import "YJCUICollectionViewManager.h"
#import "YJNSFoundationOther.h"

#pragma mark YJCUICollectionViewCell
@implementation YJCUICollectionReusableView

#pragma mark - getter & setter
- (NSString *)reuseIdentifier {
    NSString *reuseIdentifier = [super reuseIdentifier];
    if (reuseIdentifier) return reuseIdentifier;
    return YJNSStringFromClass(self.class);
}

#pragma mark -
#pragma mark (+)
+ (YJCUICollectionCellCreate)cellCreate {
    return YJCUICollectionCellCreateClass;
}

+ (YJCUICollectionCellObject *)cellObject {
    YJCUICollectionCellObject *cellObject = [[YJCUICollectionCellObject alloc] initWithCollectionViewCellClass:self.class];
    cellObject.createCell = self.cellCreate;
    return cellObject;
}

+ (YJCUICollectionCellObject *)cellObjectWithCellModel:(id)cellModel {
    YJCUICollectionCellObject *cellObject = self.cellObject;
    cellObject.cellModel = cellModel;
    return cellObject;
}

+ (CGSize)collectionViewManager:(YJCUICollectionViewManager *)collectionViewManager viewForSupplementaryElementOfKind:(NSString *)kind referenceSizeForCellObject:(YJCUICollectionCellObject *)cellObject {
    if (cellObject.createCell == YJCUICollectionCellCreateClass) { // 默认使用xib创建cell
        NSArray<UIView *> *array = [[NSBundle mainBundle] loadNibNamed:cellObject.cellName owner:nil options:nil];
        return array.firstObject.frame.size;
    }
    // 默认设置
    if ([UICollectionElementKindSectionHeader isEqualToString:kind]) {
        return collectionViewManager.delegateFlowLayoutManager.flowLayout.headerReferenceSize;
    }
    return collectionViewManager.delegateFlowLayoutManager.flowLayout.footerReferenceSize;
}

#pragma mark (-)
- (void)reloadDataWithCellObject:(YJCUICollectionCellObject *)cellObject collectionViewManager:(YJCUICollectionViewManager *)collectionViewManager {
    _cellObject = cellObject;
    _collectionViewManager = collectionViewManager;
}

@end

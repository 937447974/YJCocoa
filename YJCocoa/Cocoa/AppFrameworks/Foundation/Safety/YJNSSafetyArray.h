//
//  YJNSSafetyArray.h
//  YJCocoa
//
//  Created by 阳君 on 2023/11/14.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YJNSSafetyArray<ObjectType> : NSMutableArray<ObjectType>

- (void)removeObjectAtHander:(BOOL (^)(ObjectType anObject))hander;
- (NSUInteger)indexOfHander:(BOOL (^)(ObjectType anObject))hander;
- (BOOL)containsOfHander:(BOOL (^)(ObjectType anObject))hander;

@end

NS_ASSUME_NONNULL_END

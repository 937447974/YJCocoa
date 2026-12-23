//
//  YJNSSafetyArray.m
//  YJCocoa
//
//  Created by 阳君 on 2023/11/14.
//

#import "YJNSSafetyArray.h"
#import "YJPthread.h"
#import <objc/runtime.h>
#import "YJCocoaOC.h"

@interface YJNSSafetyArray () {
    pthread_mutex_t _lock;
}
@property (nonatomic, strong) NSMutableArray *list;
@end

@implementation YJNSSafetyArray

+ (instancetype)array {
    return [[self alloc] init];
}

+ (instancetype)arrayWithArray:(NSArray *)array {
    YJNSSafetyArray *sa = [[self alloc] init];
    [sa addObjectsFromArray:array];
    return sa;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        pthread_mutex_init(&_lock, NULL);
        self.list = NSMutableArray.array;
    }
    return self;
}

- (instancetype)initWithCapacity:(NSUInteger)numItems {
    self = [super initWithCapacity:numItems];
    if (self) {
        pthread_mutex_init(&_lock, NULL);
        self.list = NSMutableArray.array;
    }
    return self;
}

- (void)dealloc {
    pthread_mutex_destroy(&_lock);
}

- (id)copy {
    @synchronized_pthread(self->_lock)
    return self.list.copy;
}

#pragma mark - Array
- (NSUInteger)count {
    return self.list.count;
}

- (id)objectAtIndex:(NSUInteger)index {
    if (index >= self.list.count) return nil;
    @synchronized_pthread(self->_lock)
    if (index >= self.list.count) return nil;
    return [self.list objectAtIndex:index];
}

#pragma mark - Mutable Array
- (void)addObject:(id)anObject {
    if (!anObject) return;
    @synchronized_pthread(self->_lock)
    return [self.list addObject:anObject];
}

- (void)insertObject:(id)anObject atIndex:(NSUInteger)index {
    @synchronized_pthread(self->_lock)
    [self.list insertObject:anObject atIndex:index];
}

- (void)removeLastObject {
    @synchronized_pthread(self->_lock)
    [self.list removeLastObject];
}

- (void)removeObjectAtIndex:(NSUInteger)index {
    if (index >= self.list.count) return;
    @synchronized_pthread(self->_lock)
    if (index >= self.list.count) return;
    [self.list removeObjectAtIndex:index];
}

- (void)replaceObjectAtIndex:(NSUInteger)index withObject:(id)anObject {
    @synchronized_pthread(self->_lock)
    [self.list replaceObjectAtIndex:index withObject:anObject];
}

#pragma mark - NSExtendedMutableArray
- (void)addObjectsFromArray:(NSArray<id> *)otherArray {
    @synchronized_pthread(self->_lock)
    [self.list addObjectsFromArray:otherArray];
}

- (void)removeAllObjects {
    @synchronized_pthread(self->_lock)
    [self.list removeAllObjects];
}

#pragma mark - 自定义
- (void)removeObjectAtHander:(BOOL (^)(id anObject))hander {
    @synchronized_pthread(self->_lock)
    for (NSUInteger index = 0; index < self.list.count; ) {
        if (hander([self.list objectAtIndex:index])) {
            [self.list removeObjectAtIndex:index];
        } else {
            index++;
        }
    }
}

- (NSUInteger)indexOfHander:(BOOL (^)(id anObject))hander {
    @synchronized_pthread(self->_lock)
    for (NSUInteger index = 0; index < self.list.count; index++) {
        if (hander([self.list objectAtIndex:index])) {
            return index;
        }
    }
    return NSNotFound;
}

- (BOOL)containsOfHander:(BOOL (^)(id anObject))hander {
    return [self indexOfHander:hander] != NSNotFound;
}

@end

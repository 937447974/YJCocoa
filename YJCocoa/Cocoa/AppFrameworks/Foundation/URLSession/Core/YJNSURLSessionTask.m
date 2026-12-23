//
//  YJNSURLSessionTask.m
//  YJFoundation
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2016/11/29.
//  Copyright © 2016年 YJCocoa. All rights reserved.
//

#import "YJNSURLSessionTask.h"
#import "YJNSURLSessionPool.h"
#import "YJNSLog.h"
#import "YJCocoaOC.h"

@interface YJNSURLSessionTask ()

@property (nonatomic) YJNSURLSessionTaskState state;
@property (nonatomic) BOOL needResume;
@property (nonatomic, strong) YJNSURLRequest *request;
@property (nonatomic, copy) DataBlock success;
@property (nonatomic, copy) ErrorBlock failure;

@end

@implementation YJNSURLSessionTask

+ (instancetype)taskWithRequest:(YJNSURLRequest *)request {
    YJNSCache *cache = YJNSURLSessionPoolS.cache;
    YJNSURLSessionTask *task = [cache objectForKey:request.identifier];
    if (!task) {
        task = self.new;
        if (request.identifier) {
            [cache setObject:task forKey:request.identifier];
        }
    }
    task.request = request;
    return task;
}

- (instancetype)mainQueue:(BOOL)mainQueue {
    if (self) {
        self.mainQueue = mainQueue;
    }
    return self;
}

#pragma mark - business
- (instancetype)completionHandler:(DataBlock)success failure:(ErrorBlock)failure {
    @weakSelf
    self.success = ^(id data) {
        @strongSelf
        if (self.state == YJNSURLSessionTaskStateRunning) {
            self.state = YJNSURLSessionTaskStateSuccess;
            if (success && self.request.source) {
                data = [self responseModelWithDictionary:data];
                self.mainQueue ? dispatch_async_main(^{success(data);}) : success(data);
            }
        }
    };
    self.failure = ^(NSError *error) {
        @strongSelf
        self.needResume = YES;
        if (self.state == YJNSURLSessionTaskStateRunning) {
            self.state = YJNSURLSessionTaskStateFailure;
            if (failure && self.request.source)
                self.mainQueue ? dispatch_async_main(^{failure(error);}) : failure(error);
        }
    };
    return self;
}

- (void)resume {
    self.state = YJNSURLSessionTaskStateRunning;
    self.needResume = NO;
}

- (void)suspend {
    if (self.state == YJNSURLSessionTaskStateRunning) {
        self.state = YJNSURLSessionTaskStateSuspended;
    }
}

- (void)cancel {
    if (self.state == YJNSURLSessionTaskStateRunning) {
        self.state = YJNSURLSessionTaskStateCanceling;
        self.needResume = NO;
    }
}

- (id)responseModelWithDictionary:(NSDictionary *)md {
    if (self.request.responseModelClass && [md isKindOfClass:[NSDictionary class]]) {
        return [[self.request.responseModelClass alloc] initWithModelDictionary:md];
    }
    return md;
}

@end

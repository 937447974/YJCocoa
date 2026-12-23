//
//  YJCSchedulerHeader.h
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2018/12/29.
//  Copyright © 2019年 YJCocoa. All rights reserved.
//

#ifndef YJSchedulerHeader_h
#define YJSchedulerHeader_h

NS_ASSUME_NONNULL_BEGIN

/** 发布后执行方处理完毕的回调*/
typedef void (^ YJSPublishHandler)(id _Nullable data);
/** 订阅回调*/
typedef void (^ YJSSubscribeHandler)(id _Nullable data, YJSPublishHandler _Nullable publishHandler);
/** 能否拦截*/
typedef BOOL (^ YJSInterceptCanHandler)(NSString *topic);
/** 拦截回调*/
typedef BOOL (^ YJSInterceptHandler)(NSString *topic, id _Nullable data, YJSPublishHandler _Nullable publishHandler);


/** 调度队列*/
typedef NS_ENUM(NSInteger, YJCSchedulerQueue) {
    YJCSchedulerQueueMain,       ///< 主队列
    YJCSchedulerQueueDefault     ///< 子队列
};

NS_ASSUME_NONNULL_END

#endif /* YJCSchedulerHeader_h */

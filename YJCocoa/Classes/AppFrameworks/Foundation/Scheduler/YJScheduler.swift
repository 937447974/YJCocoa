//
//  YJScheduler.swift
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2019/5/30.
//  Copyright © 2016-现在 YJCocoa. All rights reserved.
//

import Foundation

/// 发布后执行方处理完毕的回调
public typealias YJSPublishHandler = (_ data: Any?) -> Void
/// 订阅回调
public typealias YJSSubscribeHandler = (_ data: Any?, _ publishHandler: YJSPublishHandler?) -> Void
/// 能否拦截
public typealias YJSInterceptCanHandler = (_ topic: String) -> Bool
/// 拦截回调
public typealias YJSInterceptHandler = (_ topic: String, _ data: Any?, _ publishHandler: YJSPublishHandler?) -> Void

/// 调度器单例
public let YJSchedulerS = YJScheduler()

/// 调度器
@objcMembers
open class YJScheduler: NSObject {
    
    public static let share = YJSchedulerS
    
    private lazy var workQueue: YJDispatchQueue = {
        let queue = DispatchQueue(label: "com.yjcocoa.scheduler.work")
        return YJDispatchQueue(queue: queue, maxConcurrent: 1)
    }()
    private lazy var serialQueue: YJDispatchQueue = {
        let queue = DispatchQueue(label: "com.yjcocoa.scheduler.serial")
        return YJDispatchQueue(queue: queue, maxConcurrent: 1)
    }()
    private lazy var concurrentQueue: YJDispatchQueue = {
        let queue = DispatchQueue(label: "com.yjcocoa.scheduler.concurrent", attributes: DispatchQueue.Attributes.concurrent)
        return YJDispatchQueue(queue: queue, maxConcurrent: 8)
    }()
    
    private var isInitSub = false
    private var subDict = Dictionary<String, Array<YJSchedulerSubscribe>>()
    private var interceptArray = [YJSchedulerIntercept]()
    public var timeBreaker: CFAbsoluteTime = 0
    private var breakerTopics = YJSafetyDictionary()
    public var breakerTopicData = YJSafetyDictionary()
    
}

// MARK: subscribe
public extension YJScheduler {
    
    /**
     * 订阅
     * - Parameter topic:      主题
     * - Parameter subscriber: 订阅者，自动释放（传入nil代表永不释放）
     * - Parameter mainQueue:  回调执行的队列, 默认子线程
     * - Parameter handler:    接受发布方传输的数据
     */
    func subscribe(topic: String, subscriber: AnyObject? = nil, mainQueue: Bool = false, handler: @escaping YJSSubscribeHandler) {
        YJLogVerbose("[YJScheduler] \(String(describing: subscriber)) 订阅 \(topic)")
        let target = YJSchedulerSubscribe(topic: topic, subscriber: subscriber ?? self, mainQueue: mainQueue, completionHandler: handler)
        self.workQueue.async { [unowned self] in
            guard target.subscriber != nil else { return }
            let subArray = self.subDict[topic] ?? []
            var newArray = [target]
            for item in subArray {
                if item.subscriber != nil {
                    newArray.append(item)
                } else {
                    YJLogVerbose("[YJScheduler] 自动取消订阅: \(item.topic)")
                }
            }
            self.subDict[topic] = newArray
        }
    }
    
    /**
     * 取消订阅
     * - Parameter topic:      主题
     * - Parameter subscriber: 订阅者
     * - Parameter queue:      回调执行的队列
     * - Parameter handler:    接受发布方传输的数据
     */
    func removeSubscribe(topic: String? = nil, subscriber: AnyObject) {
        func removeSubscribe(topic: String, array: Array<YJSchedulerSubscribe>) {
            var newArray = Array<YJSchedulerSubscribe>()
            for item in array {
                if item.subscriber != nil && !subscriber.isEqual(item.subscriber) {
                    newArray.append(item)
                }
            }
            self.subDict[topic] = newArray
        }
        self.workQueue.async { [unowned self] in
            if let topic = topic {
                removeSubscribe(topic: topic, array: self.subDict[topic] ?? [])
            } else {
                for (topic, array) in self.subDict {
                    removeSubscribe(topic: topic, array: array)
                }
            }
        }
    }
    
}

// MARK: intercept
public extension YJScheduler {
    
    /**
     *  拦截发布信息
     *  - Parameter interceptor 拦截者
     *  - Parameter canHandler  能否拦截
     *  - Parameter handler     拦截后执行的操作
     */
    func intercept(interceptor: AnyObject?, canHandler: @escaping YJSInterceptCanHandler, completion handler: @escaping YJSInterceptHandler) {
        let item = YJSchedulerIntercept(interceptor: interceptor ?? self, canHandler: canHandler, completionHandler: handler)
        self.workQueue.async { [unowned self] in
            self.interceptArray.append(item)
        }
    }
}

// MARK: publish
public extension YJScheduler {
    
    /**
     *  @abstract 能否发布
     *
     *  @param topic 主题
     *
     *  @return BOOL
     */
    @discardableResult
    func canPublish(topic: String) -> Bool {
        var result = false
        self.workQueue.sync { [unowned self] in
            for item in self.interceptArray {
                if item.interceptor != nil && item.canHandler(topic) {
                    result = true
                    return
                }
            }
            let array = self.subDict[topic] ?? []
            for item in array {
                if item.subscriber != nil {
                    result = true
                    return
                }
            }
        }
        return result
    }
    
    /**
     *  @abstract 发布信息
     *
     *  @param topic   主题
     *  @param data    携带的数据
     *  @param serial  yes串行发布no并行发布
     *  @param handler 接受方处理数据后的回调
     */
    func publish(topic: String, data: Any? = nil, serial: Bool = false, completion handler: YJSPublishHandler? = nil) {
        YJLogVerbose("[YJScheduler] 发布\(topic), data:\(data ?? "nil")")
        self.workQueue.async { [unowned self] in
            for item in self.interceptArray {
                if item.interceptor != nil && item.canHandler(topic) {
                    item.completionHandler(topic, data, handler)
                    return
                }
            }
            let subArray = self.subDict[topic] ?? []
            for item in subArray {
                guard let subscriber = item.subscriber else { continue }
                let block: DefaultClosure = {
                    if item.subscriber == nil { return }
                    item.completionHandler(data, handler)
                }
                if item.mainQueue {
                    DispatchQueue.asyncMain(block)
                } else {
                    let queue = serial ? self.serialQueue : self.concurrentQueue
                    queue.async(block)
                }
                _ = subscriber.hash
            }
        }
    }
    
    /**
     *  @abstract 限流发布信息
     *
     *  @param topic 主题
     */
    func publishBreaker(topic: String, data: Any? = nil) {
        let topicNS = topic as NSString
        if let count = breakerTopics.object(forKey: topicNS) as? Int {
            if let data = data {
                self.breakerTopicData.setObject(data, forKey: topicNS)
            }
            self.breakerTopics.setObject(count + 1, forKey: topicNS)
            DispatchQueue.afterDefault(delayInSeconds: 1) {
                let current = CFAbsoluteTimeGetCurrent()
                if current - self.timeBreaker < 1 { return }
                self.timeBreaker = current
                for key in self.breakerTopics.allKeys {
                    if let value = self.breakerTopics.object(forKey: key) as? Int, value != 1 {
                        self.publish(topic: key as! String, data: self.breakerTopicData.object(forKey: key))
                        self.breakerTopicData.removeObject(forKey: key)
                    }
                }
                self.breakerTopics.removeAllObjects()
            }
        } else {
            self.breakerTopics.setObject(1, forKey: topicNS)
            self.publish(topic: topic, data: data)
        }
    }
    
}

// MARK: -
/// 调度器订阅
@objcMembers
private class YJSchedulerSubscribe : NSObject {
    let topic: String
    weak var subscriber: AnyObject?
    let mainQueue: Bool
    let completionHandler: YJSSubscribeHandler
    
    init(topic: String, subscriber: AnyObject, mainQueue: Bool, completionHandler: @escaping YJSSubscribeHandler) {
        self.topic = topic
        self.subscriber = subscriber
        self.mainQueue = mainQueue
        self.completionHandler = completionHandler
    }
    
}

/// 调度器拦截
private struct YJSchedulerIntercept {
    weak var interceptor: AnyObject?
    let canHandler: YJSInterceptCanHandler
    let completionHandler: YJSInterceptHandler
}

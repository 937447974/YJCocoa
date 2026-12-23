//
//  YJSafetyDictionary.swift
//  YJCocoa
//
//  HomePage:https://github.com/937447974/YJCocoa
//  YJ技术支持群:557445088
//
//  Created by 阳君 on 2019/5/7.
//  Copyright © 2016-现在 YJCocoa. All rights reserved.
//

import Foundation

open class YJSafetyDictionary: NSObject {
    
    private var dict = NSMutableDictionary()
    private var mutex = YJPthreadMutex()
    
    public var count: Int {
        get {
            var count = 0
            self.mutex.lock {
                count = self.dict.count
            }
            return count
        }
    }
    public var allKeys: [Any] {
        get {
            return self.mutex.lockAny {[unowned self] in
                return self.dict.allKeys
            }!
        }
    }
    public var allValues: [Any] {
        get {
            return self.mutex.lockAny {[unowned self] in
                return self.dict.allValues
            }!
        }
    }
    
    open func keyEnumerator() -> NSEnumerator {
        return (self.mutex.lockObj {[unowned self] in
            return self.dict.keyEnumerator()
        })
    }
    
    open func object(forKey aKey: Any) -> Any? {
        return self.mutex.lockAny {[unowned self] in
            self.dict.object(forKey: aKey)
        }
    }
    
    open func removeAllObjects() {
        self.mutex.lock {[unowned self] in
            self.dict.removeAllObjects()
        }
    }
    
    open func removeObject(forKey aKey: Any) {
        self.mutex.lock {[unowned self] in
            self.dict.removeObject(forKey: aKey)
        }
    }
    
    open func setObject(_ anObject: Any, forKey aKey: NSCopying) {
        self.mutex.lock {
            self.dict.setObject(anObject, forKey: aKey)
            
        }
    }
}

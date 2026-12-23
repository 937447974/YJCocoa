//
//  JSONDecoderExt.swift
//  YJCocoa
//
//  Created by 阳君 on 2024/6/9.
//

import Foundation

public extension Encodable {
    ///  转json字符串
    func toJsonString() throws -> String? {
        let data = try JSONEncoder().encode(self)
        return String(data: data, encoding: .utf8)
    }
    
    /// 转 jsonObject
    func toJsonObject() throws -> Any {
        let data = try JSONEncoder().encode(self)
        return try JSONSerialization.jsonObject(with: data, options: .allowFragments)
    }
    
    /// 转 jsonDict
    func toJsonDictionary() throws -> [String: Any] {
        return try self.toJsonObject() as! [String: Any]
    }
    
    /// 转 jsonArray
    func toJsonArray() throws -> [Any] {
        return try self.toJsonObject() as! [Any]
    }
}

public extension Decodable {
    /// json 反序列化
    ///
    /// YJJSONDecoder 序列工具，对系统JSONDecoder做了优化并移除了容易引起业务问题的特性Date、Data、URL、Decimal、Dictionary
    /// 如需使用相关特性，请使用系统工具
    /// 
    /// 自定义字段使用 decoder.keyDecodingStrategy = .mapper([[""]: ""])
    static func decode(_ decoder: YJJSONDecoder = YJJSONDecoder(), from any: Any) throws -> Self? {
        do {
            if let data = any as? Data {
                return try decoder.decode(Self.self, from: data)
            } else if let string = any as? String {
                return try Self.decode(from: string.data(using: .utf8) as Any)
            } else if let dict = any as? [String: Any] {
                return try Self.decode(from: try JSONSerialization.data(withJSONObject: dict, options: []))
            }
        } catch {
            print("转换失败", self, error)
            throw error
        }
        return nil
    }
    
}



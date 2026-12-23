//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift.org open source project
//
// Copyright (c) 2014 - 2021 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
//===----------------------------------------------------------------------===//
// JSON Decoder
//===----------------------------------------------------------------------===//

import Foundation

open class YJJSONDecoder: JSONDecoder {
    public override init() {
        super.init()
    }
    
    fileprivate struct __Options {
        let keyDecodingStrategy: KeyDecodingStrategy
        let userInfo: [CodingUserInfoKey: Any]
    }
    /// The options set on the top-level decoder.
    fileprivate var __options: __Options {
        return __Options(keyDecodingStrategy: keyDecodingStrategy, userInfo: userInfo)
    }
    
    open override func decode<T>(_ type: T.Type, from data: Data) throws -> T where T : Decodable {
        do {
            var parser = JSONParser(bytes: Array(data))
            let json = try parser.parse()
            return try __JSONDecoderImpl(userInfo: self.userInfo, from: json, codingPath: [], options: self.__options).unwrap(as: type)
        } catch let error as JSONError {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: [], debugDescription: "The given data was not valid JSON.", underlyingError: error))
        } catch {
            throw error
        }
    }
    
}

public extension JSONDecoder.KeyDecodingStrategy {
    /// mapper 转换器
    static func mapper(_ container: [[String]: String]) -> JSONDecoder.KeyDecodingStrategy {
        .custom { (codingPath: [CodingKey]) -> CodingKey in
            let stringKeys = codingPath.map { $0.stringValue }
            guard container.keys.contains(stringKeys) else { return codingPath.last! }
            return __JSONKey(stringValue: container[stringKeys]!)
        }
    }
}

// MARK: - _JSONDecoder

fileprivate struct __JSONDecoderImpl {
    let codingPath: [CodingKey]
    let userInfo: [CodingUserInfoKey: Any]

    let json: __JSONValue
    let options: YJJSONDecoder.__Options

    init(userInfo: [CodingUserInfoKey: Any], from json: __JSONValue, codingPath: [CodingKey], options: YJJSONDecoder.__Options) {
        self.userInfo = userInfo
        self.codingPath = codingPath
        self.json = json
        self.options = options
    }
}

extension __JSONDecoderImpl: Decoder {
    @usableFromInline func container<Key>(keyedBy _: Key.Type) throws -> KeyedDecodingContainer<Key> where Key: CodingKey {
        switch self.json {
        case .object(let dictionary):
            let container = KeyedContainer<Key>(impl: self, codingPath: codingPath, dictionary: dictionary)
            return KeyedDecodingContainer(container)
        case .null:
            throw DecodingError.valueNotFound([String: __JSONValue].self, DecodingError.Context(codingPath: self.codingPath, debugDescription: "Cannot get keyed decoding container -- found null value instead"))
        default:
            throw DecodingError.typeMismatch([String: __JSONValue].self, DecodingError.Context( codingPath: self.codingPath, debugDescription: "Expected to decode \([String: __JSONValue].self) but found \(self.json.debugDataTypeDescription) instead."))
        }
    }

    @usableFromInline func unkeyedContainer() throws -> UnkeyedDecodingContainer {
        switch self.json {
        case .array(let array):
            return UnkeyedContainer(
                impl: self,
                codingPath: self.codingPath,
                array: array
            )
        case .null:
            throw DecodingError.valueNotFound([String: __JSONValue].self, DecodingError.Context(
                codingPath: self.codingPath,
                debugDescription: "Cannot get unkeyed decoding container -- found null value instead"
            ))
        default:
            throw DecodingError.typeMismatch([__JSONValue].self, DecodingError.Context(
                codingPath: self.codingPath,
                debugDescription: "Expected to decode \([__JSONValue].self) but found \(self.json.debugDataTypeDescription) instead."
            ))
        }
    }

    @usableFromInline func singleValueContainer() throws -> SingleValueDecodingContainer {
        SingleValueContainer(impl: self, codingPath: self.codingPath, json: self.json)
    }

    // MARK: Special case handling
    func unwrap<T: Decodable>(as type: T.Type) throws -> T {
        if type == Date.self || type == Data.self || type == URL.self || type == Decimal.self || type is Dictionary<String, Any>.Type {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: self.codingPath, debugDescription: "Not suppert \(type)"))
        }
        return try type.init(from: self)
    }

    private func unwrapFixedWidthNumber(from value: __JSONValue, for additionalKey: CodingKey? = nil) throws -> NSNumber? {
        if case .number(let number) = value, let nsNumber = NSNumber.fromJSONNumber(number)  {
            return nsNumber
        }
        var path = self.codingPath
        if let additionalKey = additionalKey {
            path.append(additionalKey)
        }
        print("\(self.codingPath), Parsed JSON number <\(value)> does not fit")
        return nil
    }

    private func createTypeMismatchError(type: Any.Type, for additionalKey: CodingKey? = nil, value: __JSONValue) -> DecodingError {
        var path = self.codingPath
        if let additionalKey = additionalKey {
            path.append(additionalKey)
        }
        return DecodingError.typeMismatch(type, .init(codingPath: path, debugDescription: "Expected to decode \(type) but found \(value.debugDataTypeDescription) instead."))
    }
}

extension __JSONDecoderImpl {
    struct SingleValueContainer: SingleValueDecodingContainer {
        let impl: __JSONDecoderImpl
        let value: __JSONValue
        let codingPath: [CodingKey]

        init(impl: __JSONDecoderImpl, codingPath: [CodingKey], json: __JSONValue) {
            self.impl = impl
            self.codingPath = codingPath
            self.value = json
        }

        func decodeNil() -> Bool {
            self.value == .null
        }

        func decode(_: Bool.Type) throws -> Bool {
            guard case .bool(let bool) = self.value else {
                throw self.impl.createTypeMismatchError(type: Bool.self, value: self.value)
            }

            return bool
        }

        func decode(_: String.Type) throws -> String {
            if case .string(let string) = self.value  {
                return string
            } else if case .number(let string) = self.value {
                return string
            }
            throw self.impl.createTypeMismatchError(type: String.self, value: self.value)
        }

        func decode(_: Double.Type) throws -> Double {
            return try self.impl.unwrapFixedWidthNumber(from: self.value)?.doubleValue ?? 0
        }

        func decode(_: Float.Type) throws -> Float {
            return try self.impl.unwrapFixedWidthNumber(from: self.value)?.floatValue ?? 0
        }

        func decode(_: Int.Type) throws -> Int {
           return try self.impl.unwrapFixedWidthNumber(from: self.value)?.intValue ?? 0
        }

        func decode(_: Int64.Type) throws -> Int64 {
            return try self.impl.unwrapFixedWidthNumber(from: self.value)?.int64Value ?? 0
        }

        func decode(_: UInt.Type) throws -> UInt {
            return try self.impl.unwrapFixedWidthNumber(from: self.value)?.uintValue ?? 0
        }

        func decode(_: UInt64.Type) throws -> UInt64 {
            return try self.impl.unwrapFixedWidthNumber(from: self.value)?.uint64Value ?? 0
        }

        func decode<T>(_ type: T.Type) throws -> T where T: Decodable {
            try self.impl.unwrap(as: type)
        }
    }
}

extension __JSONDecoderImpl {
    struct KeyedContainer<K: CodingKey>: KeyedDecodingContainerProtocol {
        typealias Key = K

        let impl: __JSONDecoderImpl
        let codingPath: [CodingKey]
        let dictionary: [String: __JSONValue]

        init(impl: __JSONDecoderImpl, codingPath: [CodingKey], dictionary: [String: __JSONValue]) {
            self.impl = impl
            self.codingPath = codingPath
            switch impl.options.keyDecodingStrategy {
            case .useDefaultKeys:
                self.dictionary = dictionary
            case .convertFromSnakeCase: // not suppert
                fatalError()
            case .custom(let converter):
                var converted = [String: __JSONValue](minimumCapacity: dictionary.count)
                dictionary.forEach { (key, value) in
                    var pathForKey = codingPath
                    pathForKey.append(__JSONKey(stringValue: key))
                    converted[converter(pathForKey).stringValue] = value
                }
                self.dictionary = converted
            @unknown default:
                fatalError()
            }
        }

        var allKeys: [K] {
            self.dictionary.keys.compactMap { K(stringValue: $0) }
        }

        func contains(_ key: K) -> Bool {
            if let _ = dictionary[key.stringValue] {
                return true
            }
            return false
        }

        func decodeNil(forKey key: K) throws -> Bool {
            let value =  getValue(forKey: key)
            return value == .null
        }

        func decode(_ type: Bool.Type, forKey key: K) throws -> Bool {
            guard let value = getValue(forKey: key) else {
                return false
            }
            if case .bool(let bool) = value {
                return bool
            } else if case .number(let number) = value {
                 return number != "0"
            }
            throw createTypeMismatchError(type: type, forKey: key, value: value)
        }

        func decode(_ type: String.Type, forKey key: K) throws -> String {
            if let value = getValue(forKey: key) {
                if case .string(let string) = value  {
                    return string
                } else if case .number(let string) = value {
                    return string
                }
            }
            print("\(self.codingPath) \(key) 使用默认值")
            return ""
        }

        func decode(_: Double.Type, forKey key: K) throws -> Double {
            try decodeFixedWidthNumber(key: key)?.doubleValue ?? 0
        }

        func decode(_: Float.Type, forKey key: K) throws -> Float {
            try decodeFixedWidthNumber(key: key)?.floatValue ?? 0
        }

        func decode(_: Int.Type, forKey key: K) throws -> Int {
            try decodeFixedWidthNumber(key: key)?.intValue ?? 0
        }

        func decode(_: Int64.Type, forKey key: K) throws -> Int64 {
            try decodeFixedWidthNumber(key: key)?.int64Value ?? 0
        }

        func decode(_: UInt.Type, forKey key: K) throws -> UInt {
            try decodeFixedWidthNumber(key: key)?.uintValue ?? 0
        }

        func decode(_: UInt64.Type, forKey key: K) throws -> UInt64 {
            try decodeFixedWidthNumber(key: key)?.uint64Value ?? 0
        }

        func decode<T>(_ type: T.Type, forKey key: K) throws -> T where T: Decodable {
            do {
                let newDecoder = try decoderForKey(key)
                return try newDecoder.unwrap(as: type)
            } catch {
                if let value = [] as? T {
                    print("\(self.codingPath) \(key) 使用默认值")
                    return value
                }
                throw error
            }
        }

        func nestedContainer<NestedKey>(keyedBy type: NestedKey.Type, forKey key: K) throws
            -> KeyedDecodingContainer<NestedKey> where NestedKey: CodingKey
        {
            try decoderForKey(key).container(keyedBy: type)
        }

        func nestedUnkeyedContainer(forKey key: K) throws -> UnkeyedDecodingContainer {
            try decoderForKey(key).unkeyedContainer()
        }

        func superDecoder() throws -> Decoder {
            return decoderForKeyNoThrow(__JSONKey.super)
        }

        func superDecoder(forKey key: K) throws -> Decoder {
            return decoderForKeyNoThrow(key)
        }

        private func decoderForKey(_ key: CodingKey) throws -> __JSONDecoderImpl {
            guard let value = getValue(forKey: key) else {
                throw DecodingError.keyNotFound(key, DecodingError.Context(codingPath: codingPath, debugDescription: "No value associated with key." ))
            }
            var newPath = self.codingPath
            newPath.append(key)
            return __JSONDecoderImpl(
                userInfo: self.impl.userInfo,
                from: value,
                codingPath: newPath,
                options: self.impl.options
            )
        }

        private func decoderForKeyNoThrow<LocalKey: CodingKey>(_ key: LocalKey) -> __JSONDecoderImpl {
            let value = getValue(forKey: key) ?? .null
            var newPath = self.codingPath
            newPath.append(key)

            return __JSONDecoderImpl(
                userInfo: self.impl.userInfo,
                from: value,
                codingPath: newPath,
                options: self.impl.options
            )
        }

        private func getValue<LocalKey: CodingKey>(forKey key: LocalKey) -> __JSONValue? {
            return dictionary[key.stringValue]
        }

        @inline(__always) private func createTypeMismatchError(type: Any.Type, forKey key: K, value: __JSONValue) -> DecodingError {
            return DecodingError.typeMismatch(type, .init(
                codingPath: self.codingPath + [key], debugDescription: "Expected to decode \(type) but found \(value.debugDataTypeDescription) instead."
            ))
        }
        
        private func decodeFixedWidthNumber(key: Self.Key) throws -> NSNumber? {
            guard let value = getValue(forKey: key) else {
                print("\(self.codingPath) \(key) 使用默认值")
                return nil
            }
            return try self.impl.unwrapFixedWidthNumber(from: value, for: key)
        }

    }
}

extension __JSONDecoderImpl {
    struct UnkeyedContainer: UnkeyedDecodingContainer {
        let impl: __JSONDecoderImpl
        let codingPath: [CodingKey]
        let array: [__JSONValue]

        var count: Int? { self.array.count }
        var isAtEnd: Bool { self.currentIndex >= (self.count ?? 0) }
        var currentIndex = 0

        init(impl: __JSONDecoderImpl, codingPath: [CodingKey], array: [__JSONValue]) {
            self.impl = impl
            self.codingPath = codingPath
            self.array = array
        }

        mutating func decodeNil() throws -> Bool {
            if try self.getNextValue(ofType: Never.self) == .null {
                self.currentIndex += 1
                return true
            }

            // The protocol states:
            //   If the value is not null, does not increment currentIndex.
            return false
        }

        mutating func decode(_ type: Bool.Type) throws -> Bool {
            let value = try self.getNextValue(ofType: Bool.self)
            guard case .bool(let bool) = value else {
                throw impl.createTypeMismatchError(type: type, for: __JSONKey(index: currentIndex), value: value)
            }

            self.currentIndex += 1
            return bool
        }

        mutating func decode(_ type: String.Type) throws -> String {
            let value = try self.getNextValue(ofType: String.self)
            guard case .string(let string) = value else {
                throw impl.createTypeMismatchError(type: type, for: __JSONKey(index: currentIndex), value: value)
            }

            self.currentIndex += 1
            return string
        }

        mutating func decode(_ type: Double.Type) throws -> Double {
            try decodeFixedWidthNumber(type)?.doubleValue ?? 0
        }

        mutating func decode(_ type: Float.Type) throws -> Float {
            try decodeFixedWidthNumber(type)?.floatValue ?? 0
        }

        mutating func decode(_ type: Int.Type) throws -> Int {
            try decodeFixedWidthNumber(type)?.intValue ?? 0
        }

        mutating func decode(_ type: Int8.Type) throws -> Int8 {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: self.codingPath, debugDescription: "not supert \(type)"))
        }

        mutating func decode(_ type: Int16.Type) throws -> Int16 {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: self.codingPath, debugDescription: "not supert \(type)"))
        }

        mutating func decode(_ type: Int32.Type) throws -> Int32 {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: self.codingPath, debugDescription: "not supert \(type)"))
        }

        mutating func decode(_ type: Int64.Type) throws -> Int64 {
            try decodeFixedWidthNumber(type)?.int64Value ?? 0
        }

        mutating func decode(_ type: UInt.Type) throws -> UInt {
            try decodeFixedWidthNumber(type)?.uintValue ?? 0
        }

        mutating func decode(_ type: UInt8.Type) throws -> UInt8 {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: self.codingPath, debugDescription: "not supert \(type)"))
        }

        mutating func decode(_ type: UInt16.Type) throws -> UInt16 {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: self.codingPath, debugDescription: "not supert \(type)"))
        }

        mutating func decode(_ type: UInt32.Type) throws -> UInt32 {
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: self.codingPath, debugDescription: "not supert \(type)"))
        }

        mutating func decode(_ type: UInt64.Type) throws -> UInt64 {
            try decodeFixedWidthNumber(type)?.uint64Value ?? 0
        }

        mutating func decode<T>(_ type: T.Type) throws -> T where T: Decodable {
            let newDecoder = try decoderForNextElement(ofType: type)
            let result = try newDecoder.unwrap(as: type)

            // Because of the requirement that the index not be incremented unless
            // decoding the desired result type succeeds, it can not be a tail call.
            // Hopefully the compiler still optimizes well enough that the result
            // doesn't get copied around.
            self.currentIndex += 1
            return result
        }

        mutating func nestedContainer<NestedKey>(keyedBy type: NestedKey.Type) throws
            -> KeyedDecodingContainer<NestedKey> where NestedKey: CodingKey
        {
            let decoder = try decoderForNextElement(ofType: KeyedDecodingContainer<NestedKey>.self)
            let container = try decoder.container(keyedBy: type)

            self.currentIndex += 1
            return container
        }

        mutating func nestedUnkeyedContainer() throws -> UnkeyedDecodingContainer {
            let decoder = try decoderForNextElement(ofType: UnkeyedDecodingContainer.self)
            let container = try decoder.unkeyedContainer()

            self.currentIndex += 1
            return container
        }

        mutating func superDecoder() throws -> Decoder {
            let decoder = try decoderForNextElement(ofType: Decoder.self)
            self.currentIndex += 1
            return decoder
        }

        private mutating func decoderForNextElement<T>(ofType: T.Type) throws -> __JSONDecoderImpl {
            let value = try self.getNextValue(ofType: T.self)
            let newPath = self.codingPath + [__JSONKey(index: self.currentIndex)]

            return __JSONDecoderImpl(
                userInfo: self.impl.userInfo,
                from: value,
                codingPath: newPath,
                options: self.impl.options
            )
        }

        @inline(__always)
        private func getNextValue<T>(ofType: T.Type) throws -> __JSONValue {
            guard !self.isAtEnd else {
                var message = "Unkeyed container is at end."
                if T.self == UnkeyedContainer.self {
                    message = "Cannot get nested unkeyed container -- unkeyed container is at end."
                }
                if T.self == Decoder.self {
                    message = "Cannot get superDecoder() -- unkeyed container is at end."
                }

                var path = self.codingPath
                path.append(__JSONKey(index: self.currentIndex))

                throw DecodingError.valueNotFound(T.self,.init(codingPath: path, debugDescription: message, underlyingError: nil))
            }
            return self.array[self.currentIndex]
        }

        private mutating func decodeFixedWidthNumber<T>(_ type: T.Type) throws -> NSNumber? {
            let value = try self.getNextValue(ofType: T.self)
            let key = __JSONKey(index: self.currentIndex)
            let result = try self.impl.unwrapFixedWidthNumber(from: value, for: key)
            self.currentIndex += 1
            return result
        }
    }
}

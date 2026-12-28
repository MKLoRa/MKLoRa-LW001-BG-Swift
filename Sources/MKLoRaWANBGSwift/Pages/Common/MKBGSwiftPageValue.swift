//
//  MKBGSwiftPageValue.swift
//  MKLoRaWANBGSwift
//

import Foundation

/// 页面层字典取值兼容工具。
///
/// BG 的 SDK 返回的数值/布尔值可能以 `String` 或 `NSNumber` 形式出现，
/// 页面层统一通过本工具取值，避免裸 `as? Int` / `as? Bool` 取不到值。
enum MKBGSwiftPageValue {

    static func string(_ value: Any?) -> String {
        if let string = value as? String {
            return string
        }
        if let number = value as? NSNumber {
            return number.stringValue
        }
        return ""
    }

    static func int(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        if let string = value as? String {
            return (string as NSString).integerValue
        }
        return 0
    }

    static func bool(_ value: Any?) -> Bool {
        if let number = value as? NSNumber {
            return number.boolValue
        }
        if let string = value as? String {
            return (string as NSString).boolValue
        }
        return false
    }
}

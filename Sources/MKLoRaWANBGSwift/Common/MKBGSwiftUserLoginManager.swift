//
//  MKBGSwiftUserLoginManager.swift
//  MKLoRaWANBGSwift
//

import Foundation

/// 登录信息本地缓存（对应 OC `MKBGUserLoginManager`）
public final class MKBGSwiftUserLoginManager {

    public static let shared = MKBGSwiftUserLoginManager()

    /// 使用的是否是正式环境
    public private(set) var isHome = false

    /// 登录的用户名
    public private(set) var username = ""

    /// 登录的密码
    public private(set) var password = ""

    private let filePath: String

    private var configures: [String: Any] = [:]

    private init() {
        let documentPath = NSSearchPathForDirectoriesInDomains(.libraryDirectory, .userDomainMask, true)[0]
        filePath = (documentPath as NSString).appendingPathComponent("bg_app.cfg")
        if let content = NSDictionary(contentsOfFile: filePath) as? [String: Any], !content.isEmpty {
            configures = content
            isHome = (content["isHome"] as? Bool) ?? false
            username = (content["username"] as? String) ?? ""
            password = (content["password"] as? String) ?? ""
        }
    }

    /// 同步登录信息
    public func syncLoginData(home isHome: Bool, username: String, password: String) {
        self.isHome = isHome
        self.username = username
        self.password = password
        configures["isHome"] = isHome
        configures["username"] = username
        configures["password"] = password
        _ = (configures as NSDictionary).write(toFile: filePath, atomically: true)
    }
}

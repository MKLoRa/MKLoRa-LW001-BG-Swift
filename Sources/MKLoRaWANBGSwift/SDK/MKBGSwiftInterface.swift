//
//  MKBGSwiftInterface.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation

/// BG SDK 对外接口（对应 OC `MKBGInterface`）
///
/// - 读接口（对应 OC `MKBGInterface.h`）全部在 `MKBGSwiftInterface+Read.swift`
/// - 配置写入接口（对应 OC `MKBGInterface+MKBGConfig`）全部在 `MKBGSwiftInterface+Config.swift`
///
/// 读接口调用方式：
/// `MKBGSwiftInterface.bg_readXxx(sucBlock:failedBlock:)`
///
/// 写接口调用方式：
/// `MKBGSwiftInterface.bg_configXxx(...sucBlock:failedBlock:)`
///
/// 成功回调返回 `[String: Any]`（`msg` / `code` / `result`），其中 `result` 为解析后的数据字典，
/// 具体字段见各方法注释（与 OC 头文件保持一致）。
public enum MKBGSwiftInterface {}

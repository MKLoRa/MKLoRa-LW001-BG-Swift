//
//  MKBGSwiftConnectModel.swift
//  MKLoRaWANBGSwift
//

import Foundation
@preconcurrency import CoreBluetooth

import MKBaseSwiftModule
import MKSwiftBleModule

/// 设备连接类型（对应 OC `bg_connectDeviceType`）
public enum MKBGSwiftConnectDeviceType: Int, Sendable {
    /// V1
    case v120 = 0
    /// V2 非充电版
    case v220
    /// V2 充电版
    case v221
}

/// 设备连接模型（对应 OC `MKBGConnectModel`）
public final class MKBGSwiftConnectModel {

    public static let shared = MKBGSwiftConnectModel()

    /// 0:LW001-BG PRO -A   1:LW001-BG PRO -B
    public var proType = 0

    /// 0:V1  1:V2非充电版  2:V2充电版
    public var deviceType: MKBGSwiftConnectDeviceType = .v120

    public private(set) var firmware = ""

    public private(set) var macAddress = ""

    private let connectQueue = DispatchQueue(label: "com.moko.connectQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    private init() {}

    // MARK: - Public method

    /// 连接设备
    /// - Parameters:
    ///   - peripheral: 设备
    ///   - password: 密码
    ///   - macAddress: macAddress
    ///   - sucBlock: 成功回调
    ///   - failedBlock: 失败回调
    public func connectDevice(_ peripheral: CBPeripheral,
                              password: String,
                              macAddress: String,
                              sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        connectQueue.async {
            let dic = self.connectDevice(peripheral, password: password)
            if !((dic["success"] as? Bool) ?? false) {
                self.operationFailedMsg(dic["msg"] as? String, completeBlock: failedBlock)
                return
            }
            if !self.configDate() {
                self.operationFailedMsg("Config Date Error", completeBlock: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedMsg("Read Firmware Error", completeBlock: failedBlock)
                return
            }
            self.macAddress = macAddress
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 判断设备固件版本是否是 V1.0.7 以上
    ///
    /// 1、debugger 功能；2、自检状态功能；3、新增弹簧开关机方式选择
    public func firmwareVersion107() -> Bool {
        if firmware.isEmpty {
            return false
        }
        var tempVersion = firmware.replacingOccurrences(of: "V", with: "")
        tempVersion = tempVersion.replacingOccurrences(of: " ", with: "")
        let versionList = tempVersion.components(separatedBy: ".")
        if versionList.isEmpty || versionList.count != 3 {
            return false
        }
        let highVersion = Int(versionList[0]) ?? 0
        if highVersion > 1 {
            return true
        }
        let centerVersion = Int(versionList[1]) ?? 0
        if highVersion == 1 && centerVersion > 0 {
            return true
        }
        let lowVersion = Int(versionList[2]) ?? 0
        if highVersion == 1 && centerVersion == 0 && lowVersion >= 7 {
            return true
        }
        return false
    }

    /// 判断设备固件版本是否是 V2.0.16 以上
    ///
    /// 1、GPS 定位结束机制功能；2、上报海拔高度开关功能
    public func firmwareVersion2016() -> Bool {
        if firmware.isEmpty {
            return false
        }
        var tempVersion = firmware.replacingOccurrences(of: "V", with: "")
        tempVersion = tempVersion.replacingOccurrences(of: " ", with: "")
        let versionList = tempVersion.components(separatedBy: ".")
        if versionList.isEmpty || versionList.count != 3 {
            return false
        }
        let highVersion = Int(versionList[0]) ?? 0
        if highVersion > 2 {
            return true
        }
        if highVersion < 2 {
            return false
        }
        // highVersion == 2
        let centerVersion = Int(versionList[1]) ?? 0
        if centerVersion > 0 {
            return true
        }
        // highVersion == 2 && centerVersion == 0
        let lowVersion = Int(versionList[2]) ?? 0
        if lowVersion >= 16 {
            return true
        }
        return false
    }

    // MARK: - Interface

    private func connectDevice(_ peripheral: CBPeripheral, password: String) -> [String: Any] {
        var connectResult: [String: Any] = [:]
        MKBGSwiftCentralManager.shared.connectPeripheral(peripheral, password: password, sucBlock: { _ in
            connectResult = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult = [
                "success": false,
                "msg": MKValid.safeString((error as NSError).userInfo["errorInfo"]),
            ]
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return connectResult
    }

    private func readFirmware() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readFirmware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.firmware = MKValid.safeString(result?["firmware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDate() -> Bool {
        var success = false
        let recordTime = UInt(Date().timeIntervalSince1970)
        MKBGSwiftInterface.bg_configDeviceTime(recordTime, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedMsg(_ msg: String?, completeBlock: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            MKBGSwiftCentralManager.shared.disconnect()
            let error = NSError(domain: "connectDevice",
                                code: -999,
                                userInfo: ["errorInfo": MKValid.safeString(msg)])
            completeBlock(error)
        }
    }
}

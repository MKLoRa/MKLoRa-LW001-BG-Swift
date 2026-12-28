//
//  MKBGSwiftBleSettingsDataModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Bluetooth Settings 页数据模型（对应 OC `MKBGBleSettingsDataModel`）
public class MKBGSwiftBleSettingsDataModel {

    public var beaconModeIsOn: Bool = false

    public var connectable: Bool = false

    public var advInterval: String = ""

    public var broadcastTimeout: String = ""

    /// 0:1M PHY (BLE 4.x)      1:1M PHY (BLE 5)    2:1M PHY (BLE 4.x + BLE 5)     3:Coded PHY(BLE 5)
    public var phy: Int = 0

    private let readQueue = DispatchQueue(label: "bleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBeaconMode() {
                self.operationFailedBlock(with: "Read Beacon Mode Error", block: failedBlock)
                return
            }
            if !self.readConnectable() {
                self.operationFailedBlock(with: "Read Connectable Error", block: failedBlock)
                return
            }
            if !self.readADVInterval() {
                self.operationFailedBlock(with: "Read Adv Interval Error", block: failedBlock)
                return
            }
            if !self.readBroadcastTimeout() {
                self.operationFailedBlock(with: "Read Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.readPHYMode() {
                self.operationFailedBlock(with: "Read Scanning Type/PHY Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            let checkMsg = self.checkParam()
            if MKValid.isStringValid(checkMsg) {
                self.operationFailedBlock(with: checkMsg, block: failedBlock)
                return
            }
            if !self.configBeaconMode() {
                self.operationFailedBlock(with: "Config Beacon Mode Error", block: failedBlock)
                return
            }
            if self.beaconModeIsOn {
                if !self.configConnectable() {
                    self.operationFailedBlock(with: "Config Connectable Error", block: failedBlock)
                    return
                }
                if !self.configADVInterval() {
                    self.operationFailedBlock(with: "Config Adv Interval Error", block: failedBlock)
                    return
                }
            } else {
                if !self.configBroadcastTimeout() {
                    self.operationFailedBlock(with: "Config Broadcast Timeout Error", block: failedBlock)
                    return
                }
            }
            if !self.configPHYMode() {
                self.operationFailedBlock(with: "Config Scanning Type/PHY Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readBeaconMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBeaconModeStatus(sucBlock: { returnData in
            success = true
            self.beaconModeIsOn = MKBGSwiftPageValue.bool(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configBeaconModeStatus(beaconModeIsOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readConnectable() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readDeviceConnectable(sucBlock: { returnData in
            success = true
            self.connectable = MKBGSwiftPageValue.bool(self.resultDic(returnData)["connectable"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configConnectable() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configDeviceConnectable(connectable, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readADVInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBeaconAdvInterval(sucBlock: { returnData in
            success = true
            self.advInterval = MKBGSwiftPageValue.string(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configADVInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configBeaconAdvInterval(Int(advInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBroadcastTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readDeviceBroadcastTimeout(sucBlock: { returnData in
            success = true
            self.broadcastTimeout = MKBGSwiftPageValue.string(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBroadcastTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configDeviceBroadcastTimeout(Int(broadcastTimeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPHYMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readScanningPHYType(sucBlock: { returnData in
            success = true
            self.phy = MKBGSwiftPageValue.int(self.resultDic(returnData)["phyType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPHYMode() -> Bool {
        var success = false
        let mode = MKBGSwiftPHYMode(rawValue: phy) ?? .ble4
        MKBGSwiftInterface.bg_configScanningPHYType(mode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func checkParam() -> String {
        if beaconModeIsOn {
            if !MKValid.isStringValid(advInterval) || (Int(advInterval) ?? 0) < 1 || (Int(advInterval) ?? 0) > 100 {
                return "ADV Interval range is 1~100"
            }
        } else {
            if !MKValid.isStringValid(broadcastTimeout) || (Int(broadcastTimeout) ?? 0) < 1 || (Int(broadcastTimeout) ?? 0) > 60 {
                return "Broadcast Timeout range is 1~60"
            }
        }
        return ""
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "bleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

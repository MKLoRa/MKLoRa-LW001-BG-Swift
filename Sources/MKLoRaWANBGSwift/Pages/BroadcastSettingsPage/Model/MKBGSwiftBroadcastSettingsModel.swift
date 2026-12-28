//
//  MKBGSwiftBroadcastSettingsModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKBaseSwiftModule

/// Broadcast Content 页数据模型（对应 OC `MKBGBroadcastSettingsModel`）
public class MKBGSwiftBroadcastSettingsModel: NSObject {

    public var advName: String = ""

    public var uuid: String = ""

    public var major: String = ""

    public var minor: String = ""

    /// -127dBm ~ 0dBm
    public var measuredPower: Int = 0

    /// 0:-40dBm  1:-20dBm  2:-16dBm  3:-12dBm  4:-8dBm  5:-4dBm  6:0dBm
    /// 7:2dBm  8:3dBm  9:4dBm  10:5dBm  11:6dBm  12:7dBm  13:8dBm
    public var txPower: Int = 6

    private let readQueue = DispatchQueue(label: "bleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readADVName() {
                self.operationFailedBlock(with: "Read Adv Name Error", block: failedBlock)
                return
            }
            if !self.readUUID() {
                self.operationFailedBlock(with: "Read UUID Error", block: failedBlock)
                return
            }
            if !self.readMajor() {
                self.operationFailedBlock(with: "Read Major Error", block: failedBlock)
                return
            }
            if !self.readMinor() {
                self.operationFailedBlock(with: "Read Minor Error", block: failedBlock)
                return
            }
            if !self.readRssi() {
                self.operationFailedBlock(with: "Read Rssi@1m Error", block: failedBlock)
                return
            }
            if !self.readTxPower() {
                self.operationFailedBlock(with: "Read Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configADVName() {
                self.operationFailedBlock(with: "Config Adv Name Error", block: failedBlock)
                return
            }
            if !self.configUUID() {
                self.operationFailedBlock(with: "Config UUID Error", block: failedBlock)
                return
            }
            if !self.configMajor() {
                self.operationFailedBlock(with: "Config Major Error", block: failedBlock)
                return
            }
            if !self.configMinor() {
                self.operationFailedBlock(with: "Config Minor Error", block: failedBlock)
                return
            }
            if !self.configRssi() {
                self.operationFailedBlock(with: "Config Rssi@1m Error", block: failedBlock)
                return
            }
            if !self.configTxPower() {
                self.operationFailedBlock(with: "Config Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readADVName() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readDeviceName(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.advName = MKBGSwiftPageValue.string(result?["deviceName"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configADVName() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readUUID() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBeaconProximityUUID(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.uuid = MKBGSwiftPageValue.string(result?["uuid"]).replacingOccurrences(of: "-", with: "")
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configUUID() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configBeaconProximityUUID(uuid, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMajor() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBeaconMajor(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.major = MKBGSwiftPageValue.string(result?["major"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMajor() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configMajor((major as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMinor() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBeaconMinor(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.minor = MKBGSwiftPageValue.string(result?["minor"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMinor() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configMinor((minor as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRssi() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMeasuredPower(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.measuredPower = MKBGSwiftPageValue.int(result?["measuredPower"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRssi() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configMeasuredPower(measuredPower, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTxPower() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readTxPower(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.txPower = self.fetchTxPower(MKBGSwiftPageValue.string(result?["txPower"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTxPower() -> Bool {
        var success = false
        let txPower = MKBGSwiftTxPower(rawValue: self.txPower) ?? .neg4dBm
        MKBGSwiftInterface.bg_configTxPower(txPower, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "bleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func fetchTxPower(_ txPower: String) -> Int {
        if txPower == "-40dBm" {
            return 0
        }
        if txPower == "-20dBm" {
            return 1
        }
        if txPower == "-16dBm" {
            return 2
        }
        if txPower == "-12dBm" {
            return 3
        }
        if txPower == "-8dBm" {
            return 4
        }
        if txPower == "-4dBm" {
            return 5
        }
        if txPower == "0dBm" {
            return 6
        }
        if txPower == "2dBm" {
            return 7
        }
        if txPower == "3dBm" {
            return 8
        }
        if txPower == "4dBm" {
            return 9
        }
        if txPower == "5dBm" {
            return 10
        }
        if txPower == "6dBm" {
            return 11
        }
        if txPower == "7dBm" {
            return 12
        }
        if txPower == "8dBm" {
            return 13
        }
        return 5
    }

    private func checkParams() -> Bool {
        if advName.count > 13 {
            return false
        }
        if !MKValid.isStringValid(uuid) || !uuid.matchesRegex(String.isHexadecimal) || uuid.count != 32 {
            return false
        }
        if !MKValid.isStringValid(major) || (major as NSString).integerValue < 0 || (major as NSString).integerValue > 65535 {
            return false
        }
        if !MKValid.isStringValid(minor) || (minor as NSString).integerValue < 0 || (minor as NSString).integerValue > 65535 {
            return false
        }
        if txPower < 0 || txPower > 13 {
            return false
        }
        if measuredPower < -127 || measuredPower > 0 {
            return false
        }
        return true
    }
}

//
//  MKBGSwiftLoRaAppSettingModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Application Settings 页数据模型（对应 OC `MKBGLoRaAppSettingModel`）
public class MKBGSwiftLoRaAppSettingModel: NSObject, MKLoRaSwiftApplicationPageProtocol {

    public var timeSyncInterval: String = ""

    public var checkInterval: String = ""

    private let readQueue = DispatchQueue(label: "LoRaAppSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - Optional

    public var hideMessageType: Bool { true }

    public var checkIntervalTitle: String { "Reconnect Interval" }

    public var checkIntervalPlaceholder: String { "0~30" }

    public var checkIntervalUnit: String { "Days" }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeSyncInterval() {
                self.operationFailedBlock(with: "Read Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.readReconnectInterval() {
                self.operationFailedBlock(with: "Read Reconnect Interval Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configTimeSyncInterval() {
                self.operationFailedBlock(with: "Config Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.configReconnectInterval() {
                self.operationFailedBlock(with: "Config Reconnect Interval Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readTimeSyncInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanTimeSyncInterval(sucBlock: { returnData in
            success = true
            self.timeSyncInterval = MKBGSwiftPageValue.string(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeSyncInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configTimeSyncInterval(Int(timeSyncInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReconnectInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanReconnectInterval(sucBlock: { returnData in
            success = true
            self.checkInterval = MKBGSwiftPageValue.string(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReconnectInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configReconnectInterval(Int(checkInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeSyncInterval) || (Int(timeSyncInterval) ?? 0) < 0 || (Int(timeSyncInterval) ?? 0) > 255 {
            return false
        }
        if !MKValid.isStringValid(checkInterval) || (Int(checkInterval) ?? 0) < 0 || (Int(checkInterval) ?? 0) > 30 {
            return false
        }
        return true
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "LoRaAppSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

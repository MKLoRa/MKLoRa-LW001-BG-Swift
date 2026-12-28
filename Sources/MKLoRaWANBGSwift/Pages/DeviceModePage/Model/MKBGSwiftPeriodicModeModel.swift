//
//  MKBGSwiftPeriodicModeModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKLoRaSwiftCommonModule

/// Periodic Mode 页数据模型（对应 OC `MKBGPeriodicModeModel`）
public class MKBGSwiftPeriodicModeModel: NSObject, MKLoRaSwiftPeriodicModePageProtocol {

    /// 0:Wifi  1:BLE  2:GPS  3:GPS+Wifi  4:GPS+BLE  5:BLE+Wifi  6:GPS+BLE+Wifi  7:BLE&GPS
    public var strategy: Int = 0

    public var interval: String = ""

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    private let readQueue = DispatchQueue(label: "periodicModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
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
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readStrategy() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readPeriodicModePositioningStrategy(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.strategy = self.getPositioningStrategy(MKBGSwiftPageValue.int(result?["strategy"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        let strategy = MKBGSwiftPositioningStrategy(rawValue: self.strategy) ?? .wifi
        MKBGSwiftInterface.bg_configPeriodicModePositioningStrategy(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readPeriodicModeReportInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = MKBGSwiftPageValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configPeriodicModeReportInterval((interval as NSString).integerValue, sucBlock: {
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
            let error = NSError(domain: "periodicModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if interval.isEmpty || (interval as NSString).integerValue < 30 || (interval as NSString).integerValue > 86400 {
            return false
        }
        return true
    }

    private func getPositioningStrategy(_ deviceValue: Int) -> Int {
        if deviceValue == 1 {
            return 0
        }
        if deviceValue == 2 {
            return 1
        }
        if deviceValue == 3 {
            return 5
        }
        if deviceValue == 4 {
            return 2
        }
        if deviceValue == 5 {
            return 3
        }
        if deviceValue == 6 {
            return 4
        }
        if deviceValue == 7 {
            return 6
        }
        return 0
    }
}

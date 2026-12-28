//
//  MKBGSwiftBlePositionDataModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

public class MKBGSwiftBlePositionDataModel: NSObject {

    /// Positioning Timeout,1s~10s
    public var interval: String = ""

    /// Number Of MAC,1~5
    public var numberOfMac: String = ""

    public var conditionAIsOn: Bool = false

    public var conditionBIsOn: Bool = false

    /// 两组规则关系，true:OR ,false:AND
    public var ABIsOr: Bool = false

    private let readQueue = DispatchQueue(label: "blePositioningQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read Positioning Timeout Error", block: failedBlock)
                return
            }
            if !self.readNumberOfMAC() {
                self.operationFailedBlock(with: "Read Number Of Mac Error", block: failedBlock)
                return
            }
            if !self.readConditionAStatus() {
                self.operationFailedBlock(with: "Read Filter Condition A Error", block: failedBlock)
                return
            }
            if !self.readConditionBStatus() {
                self.operationFailedBlock(with: "Read Filter Condition B Error", block: failedBlock)
                return
            }
            if !self.readLogicalRelationship() {
                self.operationFailedBlock(with: "Read Logical Relation Ship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configPositioningTimeout() {
                self.operationFailedBlock(with: "Config Positioning Timeout Error", block: failedBlock)
                return
            }
            if !self.configNumberOfMAC() {
                self.operationFailedBlock(with: "Config Number Of Mac Error", block: failedBlock)
                return
            }
            if !self.configLogicalRelationship() {
                self.operationFailedBlock(with: "Config Logical Relation Ship Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readPositioningTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEPositioningTimeout(sucBlock: { returnData in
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

    private func configPositioningTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configBLEPositioningTimeout((interval as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfMAC() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLENumberOfMac(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.numberOfMac = MKBGSwiftPageValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfMAC() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configBLENumberOfMac((numberOfMac as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readConditionAStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterStatus(.classA, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.conditionAIsOn = MKBGSwiftPageValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readConditionBStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterStatus(.classB, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.conditionBIsOn = MKBGSwiftPageValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLogicalRelationship() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLELogicalRelationship(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.ABIsOr = (MKBGSwiftPageValue.int(result?["type"]) == 0)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLogicalRelationship() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configBLELogicalRelationship(ABIsOr ? .or : .and, sucBlock: {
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
            let error = NSError(domain: "blePositioningParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if interval.isEmpty || (interval as NSString).integerValue < 1 || (interval as NSString).integerValue > 10 {
            return false
        }
        if numberOfMac.isEmpty || (numberOfMac as NSString).integerValue < 1 || (numberOfMac as NSString).integerValue > 5 {
            return false
        }
        return true
    }
}

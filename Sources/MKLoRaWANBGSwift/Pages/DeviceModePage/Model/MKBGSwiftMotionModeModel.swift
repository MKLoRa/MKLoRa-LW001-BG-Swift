//
//  MKBGSwiftMotionModeModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKLoRaSwiftCommonModule

/// 运动模式事件模型（对应 OC `MKBGMotionModeEventsModel`）
public class MKBGSwiftMotionModeEventsModel: NSObject, MKBGSwiftMotionModeEventsProtocol {

    public var fixOnStart: Bool = false

    public var fixInTrip: Bool = false

    public var fixOnEnd: Bool = false

    public var notifyEventOnStart: Bool = false

    public var notifyEventInTrip: Bool = false

    public var notifyEventOnEnd: Bool = false
}

/// Motion Mode 页数据模型（对应 OC `MKBGMotionModeModel`）
public class MKBGSwiftMotionModeModel: NSObject, MKLoRaSwiftMotionModePageProtocol {

    public var fixOnStart: Bool = false

    public var numberOfFixOnStart: String = ""

    /// 0:Wifi  1:BLE  2:GPS  3:GPS+Wifi  4:GPS+BLE  5:BLE+Wifi  6:GPS+BLE+Wifi
    public var posStrategyOnStart: Int = 0

    public var fixInTrip: Bool = false

    public var reportIntervalInTrip: String = ""

    /// 0:Wifi  1:BLE  2:GPS  3:GPS+Wifi  4:GPS+BLE  5:BLE+Wifi  6:GPS+BLE+Wifi
    public var posStrategyInTrip: Int = 0

    public var fixOnEnd: Bool = false

    public var tripEndTimeout: String = ""

    public var numberOfFixOnEnd: String = ""

    public var reportIntervalOnEnd: String = ""

    /// 0:Wifi  1:BLE  2:GPS  3:GPS+Wifi  4:GPS+BLE  5:BLE+Wifi  6:GPS+BLE+Wifi
    public var posStrategyOnEnd: Int = 0

    public var fixOnStationary: Bool = false

    public var reportIntervalOnStationary: String = ""

    /// 0:Wifi  1:BLE  2:GPS  3:GPS+Wifi  4:GPS+BLE  5:BLE+Wifi  6:GPS+BLE+Wifi
    public var posStrategyOnStationary: Int = 0

    public var notifyEventOnStart: Bool = false

    public var notifyEventInTrip: Bool = false

    public var notifyEventOnEnd: Bool = false

    public var posStrategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public var posStrategyInTripDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public var hideStationary: Bool {
        true
    }

    public var fixCountOnStartPlaceholder: String {
        "1~255"
    }

    public var tripEndTimeoutPlaceholder: String {
        "3~180"
    }

    public var numberOfFixOnEndPlaceholder: String {
        "1~255"
    }

    private let readQueue = DispatchQueue(label: "motionModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMotionModeEvents() {
                self.operationFailedBlock(with: "Read Motion Mode Events Error", block: failedBlock)
                return
            }
            if !self.readNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Read Number Of Fix On Start Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyOnStart() {
                self.operationFailedBlock(with: "Read Pos-Strategy On Start Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalInTrip() {
                self.operationFailedBlock(with: "Read Report Interval In Trip Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyInTrip() {
                self.operationFailedBlock(with: "Read Pos-Strategy In Trip Error", block: failedBlock)
                return
            }
            if !self.readTripEndTimeout() {
                self.operationFailedBlock(with: "Read Trip End Timeout Error", block: failedBlock)
                return
            }
            if !self.readNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Read Number Of Fix On End Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Read Report Interval On End Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyOnEnd() {
                self.operationFailedBlock(with: "Read Pos-Strategy On End Error", block: failedBlock)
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
            if !self.configMotionModeEvents() {
                self.operationFailedBlock(with: "Config Motion Mode Events Error", block: failedBlock)
                return
            }
            if !self.configNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Config Number Of Fix On Start Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyOnStart() {
                self.operationFailedBlock(with: "Config Pos-Strategy On Start Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalInTrip() {
                self.operationFailedBlock(with: "Config Report Interval In Trip Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyInTrip() {
                self.operationFailedBlock(with: "Config Pos-Strategy In Trip Error", block: failedBlock)
                return
            }
            if !self.configTripEndTimeout() {
                self.operationFailedBlock(with: "Config Trip End Timeout Error", block: failedBlock)
                return
            }
            if !self.configNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Config Number Of Fix On End Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Config Report Interval On End Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyOnEnd() {
                self.operationFailedBlock(with: "Config Pos-Strategy On End Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readMotionModeEvents() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModeEvents(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.notifyEventOnStart = MKBGSwiftPageValue.bool(result?["notifyEventOnStart"])
            self.fixOnStart = MKBGSwiftPageValue.bool(result?["fixOnStart"])
            self.notifyEventInTrip = MKBGSwiftPageValue.bool(result?["notifyEventInTrip"])
            self.fixInTrip = MKBGSwiftPageValue.bool(result?["fixInTrip"])
            self.notifyEventOnEnd = MKBGSwiftPageValue.bool(result?["notifyEventOnEnd"])
            self.fixOnEnd = MKBGSwiftPageValue.bool(result?["fixOnEnd"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionModeEvents() -> Bool {
        let eventModel = MKBGSwiftMotionModeEventsModel()
        eventModel.notifyEventOnStart = notifyEventOnStart
        eventModel.fixOnStart = fixOnStart
        eventModel.notifyEventInTrip = notifyEventInTrip
        eventModel.fixInTrip = fixInTrip
        eventModel.notifyEventOnEnd = notifyEventOnEnd
        eventModel.fixOnEnd = fixOnEnd
        var success = false
        MKBGSwiftInterface.bg_configMotionModeEvents(eventModel, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnStart() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModeNumberOfFixOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.numberOfFixOnStart = MKBGSwiftPageValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnStart() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configMotionModeNumberOfFixOnStart((numberOfFixOnStart as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnStart() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModePosStrategyOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.posStrategyOnStart = self.getPositioningStrategy(MKBGSwiftPageValue.int(result?["strategy"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnStart() -> Bool {
        var success = false
        let strategy = MKBGSwiftPositioningStrategy(rawValue: posStrategyOnStart) ?? .wifi
        MKBGSwiftInterface.bg_configMotionModePosStrategyOnStart(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalInTrip() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModeReportIntervalInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportIntervalInTrip = MKBGSwiftPageValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalInTrip() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configMotionModeReportIntervalInTrip((reportIntervalInTrip as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyInTrip() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModePosStrategyInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.posStrategyInTrip = self.getPositioningStrategy(MKBGSwiftPageValue.int(result?["strategy"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyInTrip() -> Bool {
        var success = false
        let strategy = MKBGSwiftPositioningStrategy(rawValue: posStrategyInTrip) ?? .wifi
        MKBGSwiftInterface.bg_configMotionModePosStrategyInTrip(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTripEndTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModeTripEndTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.tripEndTimeout = MKBGSwiftPageValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTripEndTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configMotionModeTripEndTimeout((tripEndTimeout as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnEnd() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModeNumberOfFixOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.numberOfFixOnEnd = MKBGSwiftPageValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnEnd() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configMotionModeNumberOfFixOnEnd((numberOfFixOnEnd as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalOnEnd() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModeReportIntervalOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportIntervalOnEnd = MKBGSwiftPageValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalOnEnd() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configMotionModeReportIntervalOnEnd((reportIntervalOnEnd as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPosStrategyOnEnd() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMotionModePosStrategyOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.posStrategyOnEnd = self.getPositioningStrategy(MKBGSwiftPageValue.int(result?["strategy"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPosStrategyOnEnd() -> Bool {
        var success = false
        let strategy = MKBGSwiftPositioningStrategy(rawValue: posStrategyOnEnd) ?? .wifi
        MKBGSwiftInterface.bg_configMotionModePosStrategyOnEnd(strategy, sucBlock: {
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
            let error = NSError(domain: "motionModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if numberOfFixOnStart.isEmpty || (numberOfFixOnStart as NSString).integerValue < 1 || (numberOfFixOnStart as NSString).integerValue > 255 {
            return false
        }
        if reportIntervalInTrip.isEmpty || (reportIntervalInTrip as NSString).integerValue < 10 || (reportIntervalInTrip as NSString).integerValue > 86400 {
            return false
        }
        if tripEndTimeout.isEmpty || (tripEndTimeout as NSString).integerValue < 3 || (tripEndTimeout as NSString).integerValue > 180 {
            return false
        }
        if numberOfFixOnEnd.isEmpty || (numberOfFixOnEnd as NSString).integerValue < 1 || (numberOfFixOnEnd as NSString).integerValue > 255 {
            return false
        }
        if reportIntervalOnEnd.isEmpty || (reportIntervalOnEnd as NSString).integerValue < 10 || (reportIntervalOnEnd as NSString).integerValue > 300 {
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

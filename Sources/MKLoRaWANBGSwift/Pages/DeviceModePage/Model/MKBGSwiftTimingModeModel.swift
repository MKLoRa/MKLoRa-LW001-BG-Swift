//
//  MKBGSwiftTimingModeModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKLoRaSwiftCommonModule

/// 定时模式上报时间点模型（对应 OC `MKBGTimingModeTimePointModel`）
public typealias MKBGSwiftTimingModeTimePointModel = MKLoRaSwiftTimingModeTimePointModel

extension MKLoRaSwiftTimingModeTimePointModel: MKBGSwiftTimingModeReportingTimePointProtocol {}

/// Timing Mode 页数据模型（对应 OC `MKBGTimingModeModel`）
public class MKBGSwiftTimingModeModel: NSObject, MKLoRaSwiftTimingModePageProtocol {

    /// 0:Wifi  1:BLE  2:GPS  3:GPS+Wifi  4:GPS+BLE  5:BLE+Wifi  6:GPS+BLE+Wifi
    public var strategy: Int = 0

    public var pointList: [MKLoRaSwiftTimingModeTimePointModel] = []

    public var maxPointList: Int = 10

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public var timePointMinuteGearList: [String]? {
        ["00", "15", "30", "45"]
    }

    private let readQueue = DispatchQueue(label: "timingModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportingTimePoint() {
                self.operationFailedBlock(with: "Read Reporting Time Point Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftTimingModeTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportingTimePoint(pointList) {
                self.operationFailedBlock(with: "Config Reporting Time Point Error", block: failedBlock)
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
        MKBGSwiftInterface.bg_readTimingModePositioningStrategy(sucBlock: { returnData in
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
        MKBGSwiftInterface.bg_configTimingModePositioningStrategy(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportingTimePoint() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readTimingModeReportingTimePoint(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimingModeTimePointModel] = []
            for params in pointList {
                let pointModel = MKBGSwiftTimingModeTimePointModel()
                pointModel.hour = MKBGSwiftPageValue.int(params["hour"])
                pointModel.minuteGear = MKBGSwiftPageValue.int(params["minuteGear"])
                tempList.append(pointModel)
            }
            self.pointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportingTimePoint(_ pointList: [MKLoRaSwiftTimingModeTimePointModel]) -> Bool {
        var localList: [MKBGSwiftTimingModeReportingTimePointProtocol] = []
        for point in pointList {
            let localPoint = MKBGSwiftTimingModeTimePointModel()
            localPoint.hour = point.hour
            localPoint.minuteGear = point.minuteGear
            localList.append(localPoint)
        }
        var success = false
        MKBGSwiftInterface.bg_configTimingModeReportingTimePoint(localList, sucBlock: {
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
            let error = NSError(domain: "timingModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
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

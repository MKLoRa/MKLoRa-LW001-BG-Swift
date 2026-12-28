//
//  MKBGSwiftGpsPositionDataModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// GPS Fix 页数据模型（对应 OC `MKBGGpsPositionDataModel`）
public class MKBGSwiftGpsPositionDataModel {

    public var coldStardTime: String = ""

    public var coarseAccuracyMask: String = ""

    public var coarseTime: String = ""

    public var fineAccuracyTarget: String = ""

    public var fineTime: String = ""

    public var PDOPLimit: String = ""

    public var autonomousAiding: Bool = false

    public var adingAccuracy: String = ""

    public var aidingTime: String = ""

    /// 0:2D  1:3D  2:Auto
    public var fixMode: Int = 0

    /// 0:Portable 1:Stationary 2:Pedestrian 3:Automotive 4:At sea
    /// 5:Airborne<1g 6:Airborne<2g 7:Airborne<4g 8:Wrist 9:Bike
    public var gpsMode: Int = 0

    public var timeBudget: String = ""

    public var extremeMode: Bool = false

    /// 0: Time Priority 1: Accuracy Priority
    public var mechanism: Int = 0

    public var altitudeDataReport: Bool = false

    private let readQueue = DispatchQueue(label: "gpsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readColdStardTimeout() {
                self.operationFailedBlock(with: "Read Cold Stard Timeout Error", block: failedBlock)
                return
            }
            if !self.readCoarseAccuracyMask() {
                self.operationFailedBlock(with: "Read Coarse Accuracy Mask Error", block: failedBlock)
                return
            }
            if !self.readCoarseTimeout() {
                self.operationFailedBlock(with: "Read Coarse Timeout Error", block: failedBlock)
                return
            }
            if !self.readFineAccuracyTarget() {
                self.operationFailedBlock(with: "Read Fine Accuracy Target Error", block: failedBlock)
                return
            }
            if !self.readFineTimeout() {
                self.operationFailedBlock(with: "Read Fine Timeout Error", block: failedBlock)
                return
            }
            if !self.readPDOPLimit() {
                self.operationFailedBlock(with: "Read PDOP Limit Error", block: failedBlock)
                return
            }
            if !self.readAutonomousAiding() {
                self.operationFailedBlock(with: "Read Autonomous Aiding Error", block: failedBlock)
                return
            }
            if !self.readAdingAccuracy() {
                self.operationFailedBlock(with: "Read Ading Accuracy Error", block: failedBlock)
                return
            }
            if !self.readAidingTimeout() {
                self.operationFailedBlock(with: "Read Aiding Timeout Error", block: failedBlock)
                return
            }
            if !self.readFixMode() {
                self.operationFailedBlock(with: "Read Fix Mode Error", block: failedBlock)
                return
            }
            if !self.readGpsMode() {
                self.operationFailedBlock(with: "Read GPS Model Error", block: failedBlock)
                return
            }
            if !self.readTimeBudget() {
                self.operationFailedBlock(with: "Read Time Budget Error", block: failedBlock)
                return
            }
            if !self.readExtremeMode() {
                self.operationFailedBlock(with: "Read Extreme mode Error", block: failedBlock)
                return
            }
            if MKBGSwiftConnectModel.shared.firmwareVersion2016() {
                if !self.readGPSFixMechanism() {
                    self.operationFailedBlock(with: "Read GPS Fix Mechanism Error", block: failedBlock)
                    return
                }
                if !self.readAltitudeDataReportStatus() {
                    self.operationFailedBlock(with: "Read Altitude Data Report Status Error", block: failedBlock)
                    return
                }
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
            if !self.configColdStardTimeout() {
                self.operationFailedBlock(with: "Config Cold Stard Timeout Error", block: failedBlock)
                return
            }
            if !self.configCoarseAccuracyMask() {
                self.operationFailedBlock(with: "Config Coarse Accuracy Mask Error", block: failedBlock)
                return
            }
            if !self.configCoarseTimeout() {
                self.operationFailedBlock(with: "Config Coarse Timeout Error", block: failedBlock)
                return
            }
            if !self.configFineAccuracyTarget() {
                self.operationFailedBlock(with: "Config Fine Accuracy Target Error", block: failedBlock)
                return
            }
            if !self.configFineTimeout() {
                self.operationFailedBlock(with: "Config Fine Timeout Error", block: failedBlock)
                return
            }
            if !self.configPDOPLimit() {
                self.operationFailedBlock(with: "Config PDOP Limit Error", block: failedBlock)
                return
            }
            if !self.configAutonomousAiding() {
                self.operationFailedBlock(with: "Config Autonomous Aiding Error", block: failedBlock)
                return
            }
            if !self.configAdingAccuracy() {
                self.operationFailedBlock(with: "Config Ading Accuracy Error", block: failedBlock)
                return
            }
            if !self.configAidingTimeout() {
                self.operationFailedBlock(with: "Config Aiding Timeout Error", block: failedBlock)
                return
            }
            if !self.configFixMode() {
                self.operationFailedBlock(with: "Config Fix Mode Error", block: failedBlock)
                return
            }
            if !self.configGpsMode() {
                self.operationFailedBlock(with: "Config GPS Model Error", block: failedBlock)
                return
            }
            if !self.configTimeBudget() {
                self.operationFailedBlock(with: "Config Time Budget Error", block: failedBlock)
                return
            }
            if !self.configExtremeMode() {
                self.operationFailedBlock(with: "Config Extreme mode Error", block: failedBlock)
                return
            }
            if MKBGSwiftConnectModel.shared.firmwareVersion2016() {
                if !self.configGPSFixMechanism() {
                    self.operationFailedBlock(with: "Config GPS Fix Mechanism Error", block: failedBlock)
                    return
                }
                if !self.configAltitudeDataReportStatus() {
                    self.operationFailedBlock(with: "Config Altitude Data Report Status Error", block: failedBlock)
                    return
                }
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readColdStardTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsColdStardTime(sucBlock: { returnData in
            success = true
            self.coldStardTime = MKBGSwiftPageValue.string(self.resultDic(returnData)["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configColdStardTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsColdStardTime(Int(coldStardTime) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readCoarseAccuracyMask() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsCoarseAccuracyMask(sucBlock: { returnData in
            success = true
            self.coarseAccuracyMask = MKBGSwiftPageValue.string(self.resultDic(returnData)["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCoarseAccuracyMask() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsCoarseAccuracyMask(Int(coarseAccuracyMask) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readCoarseTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsCoarseTime(sucBlock: { returnData in
            success = true
            self.coarseTime = MKBGSwiftPageValue.string(self.resultDic(returnData)["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCoarseTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsCoarseTime(Int(coarseTime) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFineAccuracyTarget() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsFineAccuracyTarget(sucBlock: { returnData in
            success = true
            self.fineAccuracyTarget = MKBGSwiftPageValue.string(self.resultDic(returnData)["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFineAccuracyTarget() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsFineAccuracyTarget(Int(fineAccuracyTarget) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFineTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsFineTime(sucBlock: { returnData in
            success = true
            self.fineTime = MKBGSwiftPageValue.string(self.resultDic(returnData)["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFineTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsFineTime(Int(fineTime) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPDOPLimit() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsPDOPLimit(sucBlock: { returnData in
            success = true
            self.PDOPLimit = MKBGSwiftPageValue.string(self.resultDic(returnData)["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPDOPLimit() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsPDOPLimit(Int(PDOPLimit) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAutonomousAiding() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsAutonomousAidingStatus(sucBlock: { returnData in
            success = true
            self.autonomousAiding = MKBGSwiftPageValue.bool(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAutonomousAiding() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsAutonomousAidingStatus(autonomousAiding, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdingAccuracy() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsAdingAccuracy(sucBlock: { returnData in
            success = true
            self.adingAccuracy = MKBGSwiftPageValue.string(self.resultDic(returnData)["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdingAccuracy() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsAdingAccuracy(Int(adingAccuracy) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAidingTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsAidingTime(sucBlock: { returnData in
            success = true
            self.aidingTime = MKBGSwiftPageValue.string(self.resultDic(returnData)["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAidingTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsAidingTime(Int(aidingTime) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsFixMode(sucBlock: { returnData in
            success = true
            self.fixMode = MKBGSwiftPageValue.int(self.resultDic(returnData)["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixMode() -> Bool {
        var success = false
        let mode = MKBGSwiftGpsFixMode(rawValue: fixMode) ?? .auto
        MKBGSwiftInterface.bg_configGpsFixMode(mode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGpsMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsMode(sucBlock: { returnData in
            success = true
            self.gpsMode = MKBGSwiftPageValue.int(self.resultDic(returnData)["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGpsMode() -> Bool {
        var success = false
        let mode = MKBGSwiftGpsMode(rawValue: gpsMode) ?? .portable
        MKBGSwiftInterface.bg_configGpsMode(mode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTimeBudget() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsTimeBudget(sucBlock: { returnData in
            success = true
            self.timeBudget = MKBGSwiftPageValue.string(self.resultDic(returnData)["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeBudget() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsTimeBudget(Int(timeBudget) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readExtremeMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsExtremeModeStatus(sucBlock: { returnData in
            success = true
            self.extremeMode = MKBGSwiftPageValue.bool(self.resultDic(returnData)["extremeMode"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configExtremeMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsExtremeModeStatus(extremeMode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGPSFixMechanism() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGPSFixMechanism(sucBlock: { returnData in
            success = true
            self.mechanism = MKBGSwiftPageValue.int(self.resultDic(returnData)["mechanism"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGPSFixMechanism() -> Bool {
        var success = false
        let mechanismValue = MKBGSwiftGPSFixMechanism(rawValue: mechanism) ?? .timePriority
        MKBGSwiftInterface.bg_configGPSFixMechanism(mechanismValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAltitudeDataReportStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readAltitudeDataReportStatus(sucBlock: { returnData in
            success = true
            self.altitudeDataReport = MKBGSwiftPageValue.bool(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAltitudeDataReportStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configAltitudeDataReportStatus(altitudeDataReport, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(coldStardTime) || (Int(coldStardTime) ?? 0) < 3 || (Int(coldStardTime) ?? 0) > 15 {
            return false
        }
        if !MKValid.isStringValid(coarseAccuracyMask) || (Int(coarseAccuracyMask) ?? 0) < 5 || (Int(coarseAccuracyMask) ?? 0) > 100 {
            return false
        }
        if !MKValid.isStringValid(coarseTime) || (Int(coarseTime) ?? 0) < 1 || (Int(coarseTime) ?? 0) > 7620 {
            return false
        }
        if !MKValid.isStringValid(fineAccuracyTarget) || (Int(fineAccuracyTarget) ?? 0) < 5 || (Int(fineAccuracyTarget) ?? 0) > 100 {
            return false
        }
        if !MKValid.isStringValid(fineTime) || (Int(fineTime) ?? 0) < 0 || (Int(fineTime) ?? 0) > 76200 {
            return false
        }
        if !MKValid.isStringValid(PDOPLimit) || (Int(PDOPLimit) ?? 0) < 25 || (Int(PDOPLimit) ?? 0) > 100 {
            return false
        }
        if !MKValid.isStringValid(adingAccuracy) || (Int(adingAccuracy) ?? 0) < 5 || (Int(adingAccuracy) ?? 0) > 1000 {
            return false
        }
        if !MKValid.isStringValid(aidingTime) || (Int(aidingTime) ?? 0) < 1 || (Int(aidingTime) ?? 0) > 7620 {
            return false
        }
        if !MKValid.isStringValid(timeBudget) || (Int(timeBudget) ?? 0) < 0 || (Int(timeBudget) ?? 0) > 76200 {
            return false
        }
        return true
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "gpsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

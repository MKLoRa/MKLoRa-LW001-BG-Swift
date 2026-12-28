//
//  MKBGSwiftLGpsFixModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

public class MKBGSwiftLGpsFixModel: NSObject {

    public var timeout: String = ""

    public var pdop: String = ""

    public var timeBudget: String = ""

    public var extremeMode: Bool = false

    /// 0: Time Priority 1: Accuracy Priority
    public var mechanism: Int = 0

    public var altitudeDataReport: Bool = false

    private let readQueue = DispatchQueue(label: "gpsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readCoarseTimeout() {
                self.operationFailedBlock(with: "Read Coarse Timeout Error", block: failedBlock)
                return
            }
            if !self.readPDOPLimit() {
                self.operationFailedBlock(with: "Read PDOP Limit Error", block: failedBlock)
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

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configCoarseTimeout() {
                self.operationFailedBlock(with: "Config Coarse Timeout Error", block: failedBlock)
                return
            }

            if !self.configPDOPLimit() {
                self.operationFailedBlock(with: "Config PDOP Limit Error", block: failedBlock)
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

    private func readCoarseTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readGpsCoarseTime(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeout = MKBGSwiftPageValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCoarseTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsCoarseTime((timeout as NSString).integerValue, sucBlock: {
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
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.pdop = MKBGSwiftPageValue.string(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPDOPLimit() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsPDOPLimit((pdop as NSString).integerValue, sucBlock: {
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
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeBudget = MKBGSwiftPageValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeBudget() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configGpsTimeBudget((timeBudget as NSString).integerValue, sucBlock: {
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
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.extremeMode = MKBGSwiftPageValue.bool(result?["extremeMode"])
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
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.mechanism = MKBGSwiftPageValue.int(result?["mechanism"])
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
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.altitudeDataReport = MKBGSwiftPageValue.bool(result?["isOn"])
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
        if timeout.isEmpty || (timeout as NSString).integerValue < 1 || (timeout as NSString).integerValue > 7620 {
            return false
        }
        if pdop.isEmpty || (pdop as NSString).integerValue < 25 || (pdop as NSString).integerValue > 100 {
            return false
        }
        if timeBudget.isEmpty || (timeBudget as NSString).integerValue < 0 || (timeBudget as NSString).integerValue > 76200 {
            return false
        }
        return true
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

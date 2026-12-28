//
//  MKBGSwiftVibrationDataModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKLoRaSwiftCommonModule

public class MKBGSwiftVibrationDataModel: NSObject, MKLoRaSwiftVibrationPageProtocol {

    public var isOn: Bool = false

    public var reportInterval: String = ""

    public var vibrationTimeout: String = ""

    public var vibrationThresholds: String = ""

    public var hideShockThresholds: Bool {
        true
    }

    private let readQueue = DispatchQueue(label: "vibrationQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readVibrationDetection() {
                self.operationFailedBlock(with: "Read Vibration Detection Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
                return
            }
            if !self.readVibrationTimeout() {
                self.operationFailedBlock(with: "Read Vibration Timeout Error", block: failedBlock)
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
            if !self.configVibrationDetection() {
                self.operationFailedBlock(with: "Config Vibration Detection Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }
            if !self.configVibrationTimeout() {
                self.operationFailedBlock(with: "Config Vibration Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readVibrationDetection() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readVibrationDetectionStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.isOn = MKBGSwiftPageValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configVibrationDetection() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configVibrationDetectionStatus(isOn, sucBlock: {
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
        MKBGSwiftInterface.bg_readVibrationDetectionReportInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportInterval = MKBGSwiftPageValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configVibrationDetectionReportInterval((reportInterval as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVibrationTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readVibrationTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.vibrationTimeout = MKBGSwiftPageValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configVibrationTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configVibrationTimeout((vibrationTimeout as NSString).integerValue, sucBlock: {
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
            let error = NSError(domain: "vibrationParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if reportInterval.isEmpty || (reportInterval as NSString).integerValue < 3 || (reportInterval as NSString).integerValue > 255 {
            return false
        }
        if vibrationTimeout.isEmpty || (vibrationTimeout as NSString).integerValue < 1 || (vibrationTimeout as NSString).integerValue > 20 {
            return false
        }
        return true
    }
}

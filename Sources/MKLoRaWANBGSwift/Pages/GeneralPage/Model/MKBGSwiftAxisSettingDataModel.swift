//
//  MKBGSwiftAxisSettingDataModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKLoRaSwiftCommonModule

public class MKBGSwiftAxisSettingDataModel: NSObject, MKLoRaSwiftAxisSettingPageProtocol {

    public var wakeupThreshold: String = ""

    public var wakeupDuration: String = ""

    public var motionThreshold: String = ""

    public var motionDuration: String = ""

    public var vibrationThresholds: String = ""

    private let readQueue = DispatchQueue(label: "axisSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readWakeupConditions() {
                self.operationFailedBlock(with: "Read Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.readMotionConditions() {
                self.operationFailedBlock(with: "Read Motion Conditions Error", block: failedBlock)
                return
            }
            if !self.readVibrationThresholds() {
                self.operationFailedBlock(with: "Read Vibration  Thresholds Error", block: failedBlock)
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
            if !self.configWakeupConditions() {
                self.operationFailedBlock(with: "Config Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.configMotionConditions() {
                self.operationFailedBlock(with: "Config Motion Conditions Error", block: failedBlock)
                return
            }
            if !self.configVibrationThresholds() {
                self.operationFailedBlock(with: "Config Vibration  Thresholds Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readWakeupConditions() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readThreeAxisWakeupConditions(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.wakeupThreshold = MKBGSwiftPageValue.string(result?["threshold"])
            self.wakeupDuration = MKBGSwiftPageValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configWakeupConditions() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configThreeAxisWakeupConditions((wakeupThreshold as NSString).integerValue,
                                                             duration: (wakeupDuration as NSString).integerValue,
                                                             sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMotionConditions() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readThreeAxisMotionParameters(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.motionThreshold = MKBGSwiftPageValue.string(result?["threshold"])
            self.motionDuration = MKBGSwiftPageValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionConditions() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configThreeAxisMotionParameters((motionThreshold as NSString).integerValue,
                                                             duration: (motionDuration as NSString).integerValue,
                                                             sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVibrationThresholds() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readVibrationThresholds(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.vibrationThresholds = MKBGSwiftPageValue.string(result?["threshold"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configVibrationThresholds() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configVibrationThresholds((vibrationThresholds as NSString).integerValue, sucBlock: {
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
            let error = NSError(domain: "axisSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if wakeupThreshold.isEmpty || (wakeupThreshold as NSString).integerValue < 1 || (wakeupThreshold as NSString).integerValue > 20 {
            return false
        }
        if wakeupDuration.isEmpty || (wakeupDuration as NSString).integerValue < 1 || (wakeupDuration as NSString).integerValue > 10 {
            return false
        }
        if motionThreshold.isEmpty || (motionThreshold as NSString).integerValue < 10 || (motionThreshold as NSString).integerValue > 250 {
            return false
        }
        if motionDuration.isEmpty || (motionDuration as NSString).integerValue < 1 || (motionDuration as NSString).integerValue > 50 {
            return false
        }
        if vibrationThresholds.isEmpty || (vibrationThresholds as NSString).integerValue < 10 || (vibrationThresholds as NSString).integerValue > 255 {
            return false
        }
        return true
    }
}

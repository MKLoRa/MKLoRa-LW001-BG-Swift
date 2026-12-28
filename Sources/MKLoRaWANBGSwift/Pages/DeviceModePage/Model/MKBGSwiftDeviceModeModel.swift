//
//  MKBGSwiftDeviceModeModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// Device Mode 页数据模型（对应 OC `MKBGDeviceModeController` 中的读写逻辑）
public class MKBGSwiftDeviceModeModel: NSObject, MKLoRaSwiftDeviceModePageProtocol {

    /// 0:Standby Mode  1:Timing Mode  2:Periodic Mode  3:Motion Mode
    public var mode: Int = 0

    private let readQueue = DispatchQueue(label: "deviceModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readWorkMode() {
                self.operationFailedBlock(with: "Read Device Mode Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configWorkMode() {
                self.operationFailedBlock(with: "Config Device Mode Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Optional

    public func deviceModeDataList() -> [String] {
        ["Standby Mode", "Timing Mode", "Periodic Mode", "Motion Mode"]
    }

    public func deviceModeSubPageTitles() -> [String]? {
        ["Timing Mode", "Periodic Mode", "Motion Mode"]
    }

    public func deviceModeSubPageViewControllers() -> [UIViewController]? {
        let timingVC = MKLoRaSwiftTimingModeController()
        timingVC.pageProtocol = MKBGSwiftTimingModeModel()
        let periodicVC = MKLoRaSwiftPeriodicModeController()
        periodicVC.pageProtocol = MKBGSwiftPeriodicModeModel()
        let motionVC = MKLoRaSwiftMotionModeController()
        motionVC.pageProtocol = MKBGSwiftMotionModeModel()
        return [timingVC, periodicVC, motionVC]
    }

    // MARK: - Private method

    private func readWorkMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readWorkMode(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.mode = self.getDeviceModeIndex(MKBGSwiftPageValue.int(result?["mode"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configWorkMode() -> Bool {
        var deviceMode = MKBGSwiftDeviceMode.standbyMode
        if mode == 1 {
            deviceMode = .timingMode
        } else if mode == 2 {
            deviceMode = .periodicMode
        } else if mode == 3 {
            deviceMode = .motionMode
        }
        var success = false
        MKBGSwiftInterface.bg_configWorkMode(deviceMode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func getDeviceModeIndex(_ deviceMode: Int) -> Int {
        var index = 0
        if deviceMode == MKBGSwiftDeviceMode.timingMode.rawValue {
            index = 1
        } else if deviceMode == MKBGSwiftDeviceMode.periodicMode.rawValue {
            index = 2
        } else if deviceMode == MKBGSwiftDeviceMode.motionMode.rawValue {
            index = 3
        }
        return index
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "deviceModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

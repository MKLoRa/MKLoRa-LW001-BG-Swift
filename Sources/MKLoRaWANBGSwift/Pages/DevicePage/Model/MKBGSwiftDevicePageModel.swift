//
//  MKBGSwiftDevicePageModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// Device Settings 页数据模型（对应 OC `MKBGDevicePageModel`）
public class MKBGSwiftDevicePageModel: NSObject {

    /// 0 ~ 24，对应 UTC-12 ~ UTC+12
    public var currentTimeZone: Int = 0

    public var shutdownPayload: Bool = false

    public var lowPowerPayload: Bool = false

    /// 对于V1+V2非充电版 5%和10%              V2充电版10%/20%/30%/40%/50%
    public var prompt: Int = 0

    private let readQueue = DispatchQueue(label: "deviceSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readCurrentTimeZone() {
                self.operationFailedBlock(with: "Read Current Time Zone Error", block: failedBlock)
                return
            }
            if !self.readShutdownPayload() {
                self.operationFailedBlock(with: "Read Shutdown Payload Error", block: failedBlock)
                return
            }
            if MKBGSwiftConnectModel.shared.deviceType == .v221 {
                //V2充电版
                if !self.readLowPowerPayloadStatus() {
                    self.operationFailedBlock(with: "Read Low Power Payload Error", block: failedBlock)
                    return
                }
                if !self.readLowPowerPrompt() {
                    self.operationFailedBlock(with: "Read Low Power Prompt Error", block: failedBlock)
                    return
                }
            } else {
                //V1+V2非充电版
                if !self.readLowPowerParams() {
                    self.operationFailedBlock(with: "Read Low Power Params Error", block: failedBlock)
                    return
                }
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readCurrentTimeZone() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readTimeZone(sucBlock: { returnData in
            success = true
            self.currentTimeZone = MKBGSwiftPageValue.int(self.resultDic(returnData)["timeZone"]) + 12
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readShutdownPayload() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readShutdownPayloadStatus(sucBlock: { returnData in
            success = true
            self.shutdownPayload = MKBGSwiftPageValue.bool(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerParams() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLowPowerParams(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.prompt = MKBGSwiftPageValue.int(result["prompt"])
            self.lowPowerPayload = MKBGSwiftPageValue.bool(result["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayloadStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLowPowerPayloadStatus(sucBlock: { returnData in
            success = true
            self.lowPowerPayload = MKBGSwiftPageValue.bool(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPrompt() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLowPowerPrompt(sucBlock: { returnData in
            success = true
            self.prompt = MKBGSwiftPageValue.int(self.resultDic(returnData)["prompt"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "deviceSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

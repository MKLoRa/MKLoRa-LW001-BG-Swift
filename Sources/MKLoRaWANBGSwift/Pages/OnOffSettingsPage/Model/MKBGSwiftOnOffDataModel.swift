//
//  MKBGSwiftOnOffDataModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

public class MKBGSwiftOnOffDataModel: NSObject {

    /// 0:Multiple approaches   1:Continuous approach
    public var method: Int = 0

    public var isOn: Bool = false

    public var mode: Bool = false

    public var autoPowerOn: Bool = false

    private let readQueue = DispatchQueue(label: "onOffQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if MKBGSwiftConnectModel.shared.firmwareVersion107() {
                if !self.readOnOffMethod() {
                    self.operationFailedBlock(with: "Read On/Off Method Error", block: failedBlock)
                    return
                }
            }
            if !self.readOffByMagnet() {
                self.operationFailedBlock(with: "Read Off By Magnet Error", block: failedBlock)
                return
            }
            if !self.readDefaultMode() {
                if !self.readOffByMagnet() {
                    self.operationFailedBlock(with: "Read Default Mode Error", block: failedBlock)
                    return
                }
            }
            if MKBGSwiftConnectModel.shared.deviceType == .v221 {
                if !self.readAutoPowerOn() {
                    self.operationFailedBlock(with: "Read Auto Power On Error", block: failedBlock)
                    return
                }
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readOnOffMethod() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readOnOffMethod(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.method = MKBGSwiftPageValue.int(result?["method"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOffByMagnet() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readOffByMagnetStatus(sucBlock: { returnData in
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

    private func readDefaultMode() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readRepoweredDefaultMode(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.mode = MKBGSwiftPageValue.bool(result?["mode"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAutoPowerOn() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readAutoPowerOnAfterCharging(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.autoPowerOn = MKBGSwiftPageValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "onOffParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

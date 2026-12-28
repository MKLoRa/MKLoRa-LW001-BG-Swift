//
//  MKBGSwiftActiveStateDataModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

public class MKBGSwiftActiveStateDataModel: NSObject {

    public var isOn: Bool = false

    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "activeStateQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readActiveStateCount() {
                self.operationFailedBlock(with: "Read Active State Count Error", block: failedBlock)
                return
            }
            if !self.readActiveStateTimeout() {
                self.operationFailedBlock(with: "Read Active State Timeout Error", block: failedBlock)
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
            if !self.configActiveStateCount() {
                self.operationFailedBlock(with: "Config Active State Count Error", block: failedBlock)
                return
            }
            if !self.configActiveStateTimeout() {
                self.operationFailedBlock(with: "Config Active State Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readActiveStateCount() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readActiveStateCountStatus(sucBlock: { returnData in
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

    private func configActiveStateCount() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configActiveStateCountStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readActiveStateTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readActiveStateTimeout(sucBlock: { returnData in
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

    private func configActiveStateTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configActiveStateTimeout((interval as NSString).integerValue, sucBlock: {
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
            let error = NSError(domain: "activeStateParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if interval.isEmpty || (interval as NSString).integerValue < 1 || (interval as NSString).integerValue > 86400 {
            return false
        }
        return true
    }
}

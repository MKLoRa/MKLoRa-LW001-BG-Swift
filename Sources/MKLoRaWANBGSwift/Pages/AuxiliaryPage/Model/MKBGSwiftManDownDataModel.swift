//
//  MKBGSwiftManDownDataModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKLoRaSwiftCommonModule

public class MKBGSwiftManDownDataModel: NSObject, MKLoRaSwiftManDownPageProtocol {

    public var isOn: Bool = false

    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "manDownQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readManDownDetection() {
                self.operationFailedBlock(with: "Read Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.readIdleDetectionTimeout() {
                self.operationFailedBlock(with: "Read Idle Detection Timeout Error", block: failedBlock)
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
            if !self.configManDownDetection() {
                self.operationFailedBlock(with: "Config Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.configIdleDetectionTimeout() {
                self.operationFailedBlock(with: "Config Idle Detection Timeout Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func resetIdleStatus(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKBGSwiftInterface.bg_configIdleStutasReset(sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    // MARK: - Private method

    private func readManDownDetection() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readManDownDetection(sucBlock: { returnData in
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

    private func configManDownDetection() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configManDownDetectionStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readIdleDetectionTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readIdleDetectionTimeout(sucBlock: { returnData in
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

    private func configIdleDetectionTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configIdleDetectionTimeout((interval as NSString).integerValue, sucBlock: {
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
            let error = NSError(domain: "manDownParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if interval.isEmpty || (interval as NSString).integerValue < 1 || (interval as NSString).integerValue > 8760 {
            return false
        }
        return true
    }
}

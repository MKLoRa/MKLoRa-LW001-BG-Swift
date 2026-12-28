//
//  MKBGSwiftWifiPositionDataModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

public class MKBGSwiftWifiPositionDataModel: NSObject {

    public var interval: String = ""

    public var number: String = ""

    private let readQueue = DispatchQueue(label: "wifiPositionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPositioningTimeout() {
                self.operationFailedBlock(with: "Read positioning timeout error", block: failedBlock)
                return
            }
            if !self.readNumberOfBSSID() {
                self.operationFailedBlock(with: "Read number of BSSID error", block: failedBlock)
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
            if !self.configPositioningTimeout() {
                self.operationFailedBlock(with: "Config positioning timeout error", block: failedBlock)
                return
            }
            if !self.configNumberOfBSSID() {
                self.operationFailedBlock(with: "Config number of BSSID error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readPositioningTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readWifiPositioningTimeout(sucBlock: { returnData in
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

    private func configPositioningTimeout() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configWifiPositioningTimeout((interval as NSString).integerValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfBSSID() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readWifiNumberOfBSSID(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.number = MKBGSwiftPageValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfBSSID() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configWifiNumberOfBSSID((number as NSString).integerValue, sucBlock: {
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
            let error = NSError(domain: "wifiPositionParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if interval.isEmpty || (interval as NSString).integerValue < 1 || (interval as NSString).integerValue > 5 {
            return false
        }
        if number.isEmpty || (number as NSString).integerValue < 1 || (number as NSString).integerValue > 5 {
            return false
        }
        return true
    }
}

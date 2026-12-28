//
//  MKBGSwiftGeneralDataModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

public class MKBGSwiftGeneralDataModel: NSObject {

    public var heartbeatInterval: String = ""

    private let readQueue = DispatchQueue(label: "GeneralQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readHeartbeatInterval() {
                self.operationFailedBlock(with: "Read Heartbeat Interval Error", block: failedBlock)
                return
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
            if !self.configHeartbeatInterval() {
                self.operationFailedBlock(with: "Config Heartbeat Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readHeartbeatInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readDeviceHeartbeatInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.heartbeatInterval = MKBGSwiftPageValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configHeartbeatInterval() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configHeartbeatInterval((heartbeatInterval as NSString).integerValue, sucBlock: {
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
            let error = NSError(domain: "GeneralParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if heartbeatInterval.isEmpty || (heartbeatInterval as NSString).integerValue < 300 || (heartbeatInterval as NSString).integerValue > 86400 {
            return false
        }
        return true
    }
}

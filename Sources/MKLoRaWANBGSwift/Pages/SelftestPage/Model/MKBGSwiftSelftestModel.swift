//
//  MKBGSwiftSelftestModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKBaseSwiftModule
import MKSwiftBleModule

/// Selftest 页数据模型（对应 OC `MKBGSelftestModel`）
public class MKBGSwiftSelftestModel {

    public var bit0: String = ""

    public var bit1: String = ""

    public var bit2: String = ""

    public var bit3: String = ""

    public var pcbaStatus: String = ""

    private let readQueue = DispatchQueue(label: "selftestQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPCBAStatus() {
                self.operationFailedBlock(with: "Read PCBA Status Error", block: failedBlock)
                return
            }
            if !self.readSelftestStatus() {
                self.operationFailedBlock(with: "Read Self Test Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readPCBAStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readPCBAStatus(sucBlock: { returnData in
            success = true
            self.pcbaStatus = MKValid.safeString(self.resultDic(returnData)["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSelftestStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readSelftestStatus(sucBlock: { returnData in
            success = true
            let binary = MKSwiftBleSDKAdopter.binaryByhex(MKValid.safeString(self.resultDic(returnData)["status"]))
            self.bit0 = self.bit(binary, at: 7)
            self.bit1 = self.bit(binary, at: 6)
            self.bit2 = self.bit(binary, at: 5)
            self.bit3 = self.bit(binary, at: 4)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func bit(_ binary: String, at location: Int) -> String {
        guard location >= 0, location < binary.count else {
            return ""
        }
        let index = binary.index(binary.startIndex, offsetBy: location)
        return String(binary[index])
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "selftest",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

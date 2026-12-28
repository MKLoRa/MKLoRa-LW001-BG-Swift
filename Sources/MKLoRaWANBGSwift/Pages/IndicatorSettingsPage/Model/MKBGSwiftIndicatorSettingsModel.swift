//
//  MKBGSwiftIndicatorSettingsModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

public class MKBGSwiftIndicatorSettingsModel: NSObject, MKBGSwiftIndicatorSettingsProtocol {

    public var tamper: Bool = false
    public var lowPower: Bool = false
    public var inBluetoothFix: Bool = false
    public var btFixSuccessful: Bool = false
    public var failToBTFix: Bool = false
    public var inGPSFix: Bool = false
    public var gpsFixSuccessful: Bool = false
    public var failToGPSFix: Bool = false
    public var inWIFIFix: Bool = false
    public var wifiFixSuccessful: Bool = false
    public var failToWIFIFix: Bool = false

    private let readQueue = DispatchQueue(label: "indicatorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlock(with: "Read Indicator Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlock(with: "Config Indicator Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let settings = result?["indicatorSettings"] as? [String: Any] ?? [:]
            self.tamper = MKBGSwiftPageValue.bool(settings["Tamper"])
            self.lowPower = MKBGSwiftPageValue.bool(settings["LowPower"])
            self.inBluetoothFix = MKBGSwiftPageValue.bool(settings["InBluetoothFix"])
            self.btFixSuccessful = MKBGSwiftPageValue.bool(settings["BTFixSuccessful"])
            self.failToBTFix = MKBGSwiftPageValue.bool(settings["FailToBTFix"])
            self.inGPSFix = MKBGSwiftPageValue.bool(settings["InGPSFix"])
            self.gpsFixSuccessful = MKBGSwiftPageValue.bool(settings["GPSFixsuccessful"])
            self.failToGPSFix = MKBGSwiftPageValue.bool(settings["FailToGPSFix"])
            self.inWIFIFix = MKBGSwiftPageValue.bool(settings["InWIFIFix"])
            self.wifiFixSuccessful = MKBGSwiftPageValue.bool(settings["WIFIFixSuccessful"])
            self.failToWIFIFix = MKBGSwiftPageValue.bool(settings["FailToWIFIFix"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configIndicatorSettings(self, sucBlock: {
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
            let error = NSError(domain: "indicatorSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

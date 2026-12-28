//
//  MKBGSwiftDeviceInfoModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Device Information 页数据模型（对应 OC `MKBGDeviceInfoModel`）
public class MKBGSwiftDeviceInfoModel: NSObject, MKLoRaSwiftDeviceInfoPageProtocol {

    /// 当前展示设备信息的控制器（weak 持有），用于跳转子页面
    public weak var deviceInfoController: UIViewController?

    /// 软件版本
    public var software: String = ""

    /// 固件版本
    public var firmware: String = ""

    /// 硬件版本
    public var hardware: String = ""

    /// 电池电压，单位mV
    public var voltage: String = ""

    /// mac地址
    public var macAddress: String = ""

    /// 产品型号
    public var productMode: String = ""

    /// 厂商信息
    public var manu: String = ""

    private let readQueue = DispatchQueue(label: "deviceInfoParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftDeviceInfoPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBatteryPower() {
                self.operationFailedBlock(with: "Read battery power error", block: failedBlock)
                return
            }
            if !self.readMacAddress() {
                self.operationFailedBlock(with: "Read mac address error", block: failedBlock)
                return
            }
            if !self.readDeviceModel() {
                self.operationFailedBlock(with: "Read device model error", block: failedBlock)
                return
            }
            if !self.readSoftware() {
                self.operationFailedBlock(with: "Read software error", block: failedBlock)
                return
            }
            if !self.readHardware() {
                self.operationFailedBlock(with: "Read hardware error", block: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedBlock(with: "Read firmware error", block: failedBlock)
                return
            }
            if !self.readManu() {
                self.operationFailedBlock(with: "Read manu error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func deviceInfoPageShouldHandleFirmwareTap() -> Bool {
        let vc = MKLoRaSwiftUpdateController()
        vc.pageProtocol = MKBGSwiftUpdateModel()
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
        return true
    }

    public func deviceInfoPageDidSelectBatteryConsumption() {
        let vc = MKBGSwiftBatteryConsumptionController()
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageDidSelectDebugger(withMacAddress macAddress: String) {
        let vc = MKLoRaSwiftDebuggerController()
        let debuggerModel = MKBGSwiftDebuggerModel()
        debuggerModel.macAddress = macAddress
        vc.pageProtocol = debuggerModel
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageDidTripleTap() {
        let vc = MKBGSwiftSelftestController()
        deviceInfoController?.navigationController?.pushViewController(vc, animated: true)
    }

    public func deviceInfoPageShouldObserveDFUNotification() -> Bool {
        true
    }

    public func deviceInfoPageStartDfuNotificationName() -> String? {
        "mk_bg_startDfuProcessNotification"
    }

    // MARK: - interface

    private func readBatteryPower() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBatteryLevel(sucBlock: { returnData in
            success = true
            self.voltage = String(MKBGSwiftPageValue.int(self.resultDic(returnData)["batteryLevel"]))
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMacAddress() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readMacAddress(sucBlock: { returnData in
            success = true
            self.macAddress = MKBGSwiftPageValue.string(self.resultDic(returnData)["macAddress"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceModel() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readDeviceModel(sucBlock: { returnData in
            success = true
            self.productMode = MKBGSwiftPageValue.string(self.resultDic(returnData)["modeID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSoftware() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readSoftware(sucBlock: { returnData in
            success = true
            self.software = MKBGSwiftPageValue.string(self.resultDic(returnData)["software"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHardware() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readHardware(sucBlock: { returnData in
            success = true
            self.hardware = MKBGSwiftPageValue.string(self.resultDic(returnData)["hardware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFirmware() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readFirmware(sucBlock: { returnData in
            success = true
            self.firmware = MKBGSwiftPageValue.string(self.resultDic(returnData)["firmware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readManu() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readManufacturer(sucBlock: { returnData in
            success = true
            self.manu = MKBGSwiftPageValue.string(self.resultDic(returnData)["manufacturer"])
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
            let error = NSError(domain: "deviceInformation",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

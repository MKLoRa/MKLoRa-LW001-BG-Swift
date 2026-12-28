//
//  MKBGSwiftFilterConditionModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKBaseSwiftModule

/// 过滤原始数据模型（对应 OC `MKBGFilterRawAdvDataModel`）
public class MKBGSwiftFilterRawAdvDataModel: NSObject, MKBGSwiftBLEFilterRawDataProtocol {

    public var dataType: String = ""

    public var minIndex: Int = 0

    public var maxIndex: Int = 0

    public var rawData: String = ""
}

/// Filter Condition 页数据模型（对应 OC `MKBGFilterConditionModel`）
public class MKBGSwiftFilterConditionModel: NSObject {

    /// 目前支持A、B两种
    public var isConditionA: Bool = true {
        didSet {
            rulesType = (isConditionA ? .classA : .classB)
        }
    }

    public var rssiValue: Int = 0

    public var macIson: Bool = false

    public var macWhiteListIson: Bool = false

    public var macValue: String = ""

    public var advNameIson: Bool = false

    public var advNameWhiteListIson: Bool = false

    public var advNameValue: String = ""

    public var uuidIson: Bool = false

    public var uuidWhiteListIson: Bool = false

    public var uuidValue: String = ""

    public var majorIson: Bool = false

    public var majorWhiteListIson: Bool = false

    /// 过滤的Major可以是一个范围值
    public var majorMaxValue: String = ""

    /// 过滤的Major可以是一个范围值
    public var majorMinValue: String = ""

    public var minorIson: Bool = false

    public var minorWhiteListIson: Bool = false

    /// 过滤的Minor可以是一个范围值
    public var minorMaxValue: String = ""

    /// 过滤的Minor可以是一个范围值
    public var minorMinValue: String = ""

    public var rawDataIson: Bool = false

    public var rawDataWhiteListIson: Bool = false

    /// 过滤的原始数据
    public var rawDataList: [[String: Any]] = []

    public var enableFilterConditions: Bool = false

    private var rulesType: MKBGSwiftFilterRulesType = .classA

    private let readQueue = DispatchQueue(label: "filterQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readRssi() {
                self.operationFailedBlock(with: "Read rssi error", block: failedBlock)
                return
            }
            if !self.readMacAddress() {
                self.operationFailedBlock(with: "Read mac address error", block: failedBlock)
                return
            }
            if !self.readDeviceName() {
                self.operationFailedBlock(with: "Read advName error", block: failedBlock)
                return
            }
            if !self.readUUID() {
                self.operationFailedBlock(with: "Read uuid error", block: failedBlock)
                return
            }
            if !self.readMajor() {
                self.operationFailedBlock(with: "Read major error", block: failedBlock)
                return
            }
            if !self.readMinor() {
                self.operationFailedBlock(with: "Read minor error", block: failedBlock)
                return
            }
            if !self.readRawData() {
                self.operationFailedBlock(with: "Read raw data error", block: failedBlock)
                return
            }
            if !self.readEnableFilterConditions() {
                self.operationFailedBlock(with: "Read Enable Filter Condition Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(withRawDataList list: [MKBGSwiftFilterRawAdvDataModel],
                       sucBlock: @escaping () -> Void,
                       failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(list) {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configRssi() {
                self.operationFailedBlock(with: "Config rssi error", block: failedBlock)
                return
            }
            if !self.configMacAddress() {
                self.operationFailedBlock(with: "Config mac address error", block: failedBlock)
                return
            }
            if !self.configDeviceName() {
                self.operationFailedBlock(with: "Config advName error", block: failedBlock)
                return
            }
            if !self.configUUID() {
                self.operationFailedBlock(with: "Config uuid error", block: failedBlock)
                return
            }
            if !self.configMajor() {
                self.operationFailedBlock(with: "Config major error", block: failedBlock)
                return
            }
            if !self.configMinor() {
                self.operationFailedBlock(with: "Config minor error", block: failedBlock)
                return
            }
            if !self.configRawData(withList: list) {
                self.operationFailedBlock(with: "Config raw data error", block: failedBlock)
                return
            }
            if !self.configEnableFilterConditions() {
                self.operationFailedBlock(with: "Config Enable Filter Condition Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readRssi() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterDeviceRSSI(rulesType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.rssiValue = MKBGSwiftPageValue.int(result?["rssi"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRssi() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configBLEFilterDeviceRSSI(rulesType, rssi: rssiValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMacAddress() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterDeviceMac(rulesType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let rule = MKBGSwiftPageValue.int(result?["rule"])
            self.macIson = (rule > 0)
            self.macWhiteListIson = (rule == 2)
            self.macValue = MKBGSwiftPageValue.string(result?["macAddress"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMacAddress() -> Bool {
        var rules = MKBGSwiftFilterRules.off
        if macIson {
            rules = (macWhiteListIson ? .reverse : .forward)
        }
        var success = false
        MKBGSwiftInterface.bg_configBLEFilterDeviceMac(rulesType, rules: rules, mac: macValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceName() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterDeviceName(rulesType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let rule = MKBGSwiftPageValue.int(result?["rule"])
            self.advNameIson = (rule > 0)
            self.advNameWhiteListIson = (rule == 2)
            self.advNameValue = MKBGSwiftPageValue.string(result?["deviceName"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDeviceName() -> Bool {
        var rules = MKBGSwiftFilterRules.off
        if advNameIson {
            rules = (advNameWhiteListIson ? .reverse : .forward)
        }
        var success = false
        MKBGSwiftInterface.bg_configBLEFilterDeviceName(rulesType, rules: rules, deviceName: advNameValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readUUID() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterDeviceUUID(rulesType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let rule = MKBGSwiftPageValue.int(result?["rule"])
            self.uuidIson = (rule > 0)
            self.uuidWhiteListIson = (rule == 2)
            self.uuidValue = MKBGSwiftPageValue.string(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configUUID() -> Bool {
        var rules = MKBGSwiftFilterRules.off
        if uuidIson {
            rules = (uuidWhiteListIson ? .reverse : .forward)
        }
        var success = false
        MKBGSwiftInterface.bg_configBLEFilterDeviceUUID(rulesType, rules: rules, uuid: uuidValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMajor() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterDeviceMajor(rulesType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let rule = MKBGSwiftPageValue.int(result?["rule"])
            self.majorIson = (rule > 0)
            self.majorWhiteListIson = (rule == 2)
            self.majorMinValue = MKBGSwiftPageValue.string(result?["majorLow"])
            self.majorMaxValue = MKBGSwiftPageValue.string(result?["majorHigh"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMajor() -> Bool {
        var rules = MKBGSwiftFilterRules.off
        if majorIson {
            rules = (majorWhiteListIson ? .reverse : .forward)
        }
        var success = false
        MKBGSwiftInterface.bg_configBLEFilterDeviceMajor(rulesType,
                                                         rules: rules,
                                                         majorMin: (majorMinValue as NSString).integerValue,
                                                         majorMax: (majorMaxValue as NSString).integerValue,
                                                         sucBlock: {
                                                             success = true
                                                             self.semaphore.signal()
                                                         }, failedBlock: { _ in
                                                             self.semaphore.signal()
                                                         })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMinor() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterDeviceMinor(rulesType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let rule = MKBGSwiftPageValue.int(result?["rule"])
            self.minorIson = (rule > 0)
            self.minorWhiteListIson = (rule == 2)
            self.minorMinValue = MKBGSwiftPageValue.string(result?["minorLow"])
            self.minorMaxValue = MKBGSwiftPageValue.string(result?["minorHigh"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMinor() -> Bool {
        var rules = MKBGSwiftFilterRules.off
        if minorIson {
            rules = (minorWhiteListIson ? .reverse : .forward)
        }
        var success = false
        MKBGSwiftInterface.bg_configBLEFilterDeviceMinor(rulesType,
                                                         rules: rules,
                                                         minorMin: (minorMinValue as NSString).integerValue,
                                                         minorMax: (minorMaxValue as NSString).integerValue,
                                                         sucBlock: {
                                                             success = true
                                                             self.semaphore.signal()
                                                         }, failedBlock: { _ in
                                                             self.semaphore.signal()
                                                         })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRawData() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterDeviceRawData(rulesType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let rule = MKBGSwiftPageValue.int(result?["rule"])
            self.rawDataIson = (rule > 0)
            self.rawDataWhiteListIson = (rule == 2)
            self.rawDataList = result?["filterList"] as? [[String: Any]] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRawData(withList list: [MKBGSwiftFilterRawAdvDataModel]) -> Bool {
        var rules = MKBGSwiftFilterRules.off
        if rawDataIson {
            rules = (rawDataWhiteListIson ? .reverse : .forward)
        }
        var success = false
        MKBGSwiftInterface.bg_configBLEFilterDeviceRawData(rulesType, rules: rules, rawDataList: list, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEnableFilterConditions() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readBLEFilterStatus(rulesType, sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.enableFilterConditions = MKBGSwiftPageValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEnableFilterConditions() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configBLEFilterStatus(rulesType, isOn: enableFilterConditions, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func validParams(_ list: [MKBGSwiftFilterRawAdvDataModel]) -> Bool {
        if macIson {
            if macValue.count % 2 != 0 || macValue.count == 0 || macValue.count > 12 {
                return false
            }
        }
        if advNameIson {
            if !MKValid.isStringValid(advNameValue) || advNameValue.count > 29 {
                return false
            }
        }
        if uuidIson {
            if !uuidValue.matchesRegex(String.isHexadecimal) || uuidValue.count % 2 != 0 {
                return false
            }
        }
        if majorIson {
            if !MKValid.isStringValid(majorMaxValue) || (majorMaxValue as NSString).integerValue < 0 || (majorMaxValue as NSString).integerValue > 65535 {
                return false
            }
            if !MKValid.isStringValid(majorMinValue) || (majorMinValue as NSString).integerValue < 0 || (majorMinValue as NSString).integerValue > 65535 {
                return false
            }
            if (majorMaxValue as NSString).integerValue < (majorMinValue as NSString).integerValue {
                return false
            }
        }
        if minorIson {
            if !MKValid.isStringValid(minorMaxValue) || (minorMaxValue as NSString).integerValue < 0 || (minorMaxValue as NSString).integerValue > 65535 {
                return false
            }
            if !MKValid.isStringValid(minorMinValue) || (minorMinValue as NSString).integerValue < 0 || (minorMinValue as NSString).integerValue > 65535 {
                return false
            }
            if (minorMaxValue as NSString).integerValue < (minorMinValue as NSString).integerValue {
                return false
            }
        }
        if rawDataIson && list.isEmpty {
            // 打开了原始数据过滤
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

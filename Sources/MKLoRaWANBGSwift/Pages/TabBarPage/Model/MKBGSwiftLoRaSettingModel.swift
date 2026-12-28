//
//  MKBGSwiftLoRaSettingModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Connection Settings 页数据模型（对应 OC `MKBGLoRaSettingModel`）
public class MKBGSwiftLoRaSettingModel: NSObject, MKLoRaSwiftFullSettingPageProtocol {

    // MARK: - 基本参数

    /// 1:ABP,2:OTAA
    public var modem: Int = 0

    public var devEUI: String = ""

    public var appEUI: String = ""

    public var appKey: String = ""

    public var devAddr: String = ""

    public var nwkSKey: String = ""

    public var appSKey: String = ""

    /// 0:AS923 1:AU915 2:CN470 3:CN779 4:EU433 5:EU868 6:KR920 7:IN865 8:US915 9:RU864
    public var region: Int = 0

    /// 底部是否需要高级选项
    public var needAdvanceSetting: Bool = true

    /// 底部高级选项是否打开(needAdvanceSetting == YES情况下)
    public var advancedStatus: Bool = false

    public var CHL: Int = 0

    public var CHH: Int = 0

    public var dutyIsOn: Bool = false

    public var adrIsOn: Bool = false

    // MARK: - FullSetting 协议参数

    /// 0:非确认帧，1:确认帧
    public var messageType: Int = 0

    /// 0:classA，1:classC，目前不支持
    public var classType: Int = 0

    /// 0:Third Party NS, 1:MOKO IoT DM
    public var platform: Int? = 0

    /// Gateway ID
    public var gatewayEUI: String? = ""

    /// 1/2，页面使用从 0 开始的数据索引
    public var transmissions: Int? = 1

    /// 0~3，目前不支持
    public var retransmission: Int? = 0

    /// It is only used for CN470, CN779, EU433, EU868, KR920, IN865, RU864
    /// 0~15
    public var join: Int? = 0

    public var DRL: Int? = 0

    public var DRH: Int? = 0

    /// 1~255，目前不支持
    public var ackLimit: String? = ""

    /// 1~255，目前不支持
    public var ackDelay: String? = ""

    private let readQueue = DispatchQueue(label: "loraParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - FullSetting 支持项

    public var supportClassType: Bool { false }

    public var supportMessageType: Bool { true }

    public var supportServerPlatform: Bool { true }

    public var supportMaxRetransmissionTimes: Bool { false }

    public var supportADRACK: Bool { false }

    public var mokoDevEUI: String {
        let macAddress = MKBGSwiftConnectModel.shared.macAddress.replacingOccurrences(of: ":", with: "")
        guard macAddress.count == 12 else { return "" }
        let prefix = String(macAddress.prefix(6))
        let suffix = String(macAddress.suffix(6))
        return (prefix + "FFFF" + suffix).uppercased()
    }

    public var account: String { "" }

    public var isLoggedIn: Bool { false }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlock(with: "Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlock(with: "Read Region Error", block: failedBlock)
                return
            }
            if !self.readDevEUI() {
                self.operationFailedBlock(with: "Read DevEUI Error", block: failedBlock)
                return
            }
            if !self.readAppEUI() {
                self.operationFailedBlock(with: "Read AppEUI Error", block: failedBlock)
                return
            }
            if !self.readAppKey() {
                self.operationFailedBlock(with: "Read AppKey Error", block: failedBlock)
                return
            }
            if !self.readDevAddr() {
                self.operationFailedBlock(with: "Read Region Error", block: failedBlock)
                return
            }
            if !self.readAppSkey() {
                self.operationFailedBlock(with: "Read AppSKEY Error", block: failedBlock)
                return
            }
            if !self.readNwkSkey() {
                self.operationFailedBlock(with: "Read NWKSKEY Error", block: failedBlock)
                return
            }
            if !self.readMessageType() {
                self.operationFailedBlock(with: "Read Message Type Error", block: failedBlock)
                return
            }
            if !self.needAdvanceSetting {
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.currentRegion() == 1 || self.currentRegion() == 2 || self.currentRegion() == 8 {
                //US915、AU915、CN470
                if !self.readCHValue() {
                    self.operationFailedBlock(with: "Read CH Error", block: failedBlock)
                    return
                }
            }
            //Duty-cycle
            if self.currentRegion() == 3 || self.currentRegion() == 4 || self.currentRegion() == 5 || self.currentRegion() == 9 {
                //EU868,CN779, EU433,RU864
                if !self.readDutyStatus() {
                    self.operationFailedBlock(with: "Read Duty Cycle Error", block: failedBlock)
                    return
                }
            }
            if self.currentRegion() == 2 || self.currentRegion() == 3
                || self.currentRegion() == 4 || self.currentRegion() == 5 || self.currentRegion() == 6
                || self.currentRegion() == 7 || self.currentRegion() == 9 {
                //CN470, CN779, EU433, EU868,KR920, IN865, RU864
                if !self.readJoinValue() {
                    self.operationFailedBlock(with: "Read Dr For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.readUplinkStrategy() {
                self.operationFailedBlock(with: "Read Uplink  Strategy Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configModem() {
                self.operationFailedBlock(with: "Config Modem Error", block: failedBlock)
                return
            }
            if !self.configRegion() {
                self.operationFailedBlock(with: "Config Region Error", block: failedBlock)
                return
            }
            if !self.configDevEUI() {
                self.operationFailedBlock(with: "Config DevEUI Error", block: failedBlock)
                return
            }
            if !self.configAppEUI() {
                self.operationFailedBlock(with: "Config AppEUI Error", block: failedBlock)
                return
            }
            if self.modem == 1 {
                //ABP
                if !self.configDevAddr() {
                    self.operationFailedBlock(with: "Config Region Error", block: failedBlock)
                    return
                }
                if !self.configAppSkey() {
                    self.operationFailedBlock(with: "Config AppSKEY Error", block: failedBlock)
                    return
                }
                if !self.configNwkSkey() {
                    self.operationFailedBlock(with: "Config NWKSKEY Error", block: failedBlock)
                    return
                }
            } else if self.modem == 2 {
                //OTAA
                if !self.configAppKey() {
                    self.operationFailedBlock(with: "Config AppKey Error", block: failedBlock)
                    return
                }
            }

            if !self.configMessageType() {
                self.operationFailedBlock(with: "Config Message Type Error", block: failedBlock)
                return
            }
            if !self.needAdvanceSetting {
                if !self.restartDevice() {
                    self.operationFailedBlock(with: "Connect network error", block: failedBlock)
                    return
                }
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.currentRegion() == 1 || self.currentRegion() == 2 || self.currentRegion() == 8 {
                //AU915、CN470、US915
                if !self.configCHValue() {
                    self.operationFailedBlock(with: "Config CH Error", block: failedBlock)
                    return
                }
            }
            if self.currentRegion() == 3 || self.currentRegion() == 4 || self.currentRegion() == 5 || self.currentRegion() == 9 {
                //EU868,CN779, EU433,RU864
                if !self.configDutyStatus() {
                    self.operationFailedBlock(with: "Config Duty Cycle Error", block: failedBlock)
                    return
                }
            }

            if self.currentRegion() == 2 || self.currentRegion() == 3
                || self.currentRegion() == 4 || self.currentRegion() == 5 || self.currentRegion() == 6
                || self.currentRegion() == 7 || self.currentRegion() == 9 {
                //CN470, CN779, EU433, EU868,KR920, IN865, RU864
                if !self.configJoinValue() {
                    self.operationFailedBlock(with: "Config DR For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.configUplinkStrategy() {
                self.operationFailedBlock(with: "Config Uplink  Strategy Error", block: failedBlock)
                return
            }
            if !self.restartDevice() {
                self.operationFailedBlock(with: "Connect network error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - public method

    public func configAdvanceSettingDefaultParams() {
        CHL = 0
        if (platform ?? 0) == 0 {
            //Third Party NS
            if currentRegion() == 1 || currentRegion() == 8 {
                //AU915、US915
                CHL = 8
                CHH = 15
            } else if currentRegion() == 2 {
                //CN470
                CHH = 7
            } else if currentRegion() == 3 || currentRegion() == 4 || currentRegion() == 5 || currentRegion() == 6 || currentRegion() == 7 {
                //CN779、EU433、EU868、KR920、IN865
                CHH = 2
            } else if currentRegion() == 0 || currentRegion() == 9 {
                //RU864、AS923
                CHH = 1
            }
        } else {
            //MOKO IoT DM
            if region == 2 || region == 4 {
                //US915 FSB1、AU915 FSB1
                CHL = 0
                CHH = 7
            } else if region == 3 || region == 5 {
                //US915 FSB2、AU915 FSB2
                CHL = 8
                CHH = 15
            }
        }

        dutyIsOn = false

        adrIsOn = true
        transmissions = 1
        if currentRegion() == 0 || currentRegion() == 1 {
            //AS923、AU915
            join = 2
            DRL = 2
            DRH = 2
        } else {
            join = 0
            DRL = 0
            DRH = 0
        }
    }

    public func currentRegion() -> Int {
        if (platform ?? 0) == 0 {
            //Third Party NS
            return region
        }
        //MOKO IoT DM
        if region == 0 {
            //AS923
            return 0
        }
        if region == 1 {
            //EU868
            return 5
        }
        if region == 2 || region == 3 {
            //US915 FSB1、US915 FSB2
            return 8
        }
        //AU915 FSB1、AU915 FSB2
        return 1
    }

    public func regionList() -> [String] {
        if (platform ?? 0) == 0 {
            //Third Party NS
            return ["AS923", "AU915", "CN470", "CN779", "EU433", "EU868", "KR920", "IN865", "US915", "RU864"]
        }
        //MOKO IoT DM
        return ["AS923", "EU868", "US915 FSB1", "US915 FSB2", "AU915 FSB1", "AU915 FSB2"]
    }

    public func regionListIndex() -> Int {
        //region 即 RegionList 的下标（DM 模式下为 DM 列表下标）
        return region
    }

    public func CHLValueList() -> [String] {
        if currentRegion() == 1 || currentRegion() == 8 {
            //AU915、US915
            return loadString(maxValue: 63)
        }
        if currentRegion() == 2 {
            //CN470
            return loadString(maxValue: 95)
        }
        if currentRegion() == 3 || currentRegion() == 4 || currentRegion() == 5 || currentRegion() == 6 || currentRegion() == 7 {
            //CN779、EU433、EU868、KR920、IN865
            return loadString(maxValue: 2)
        }
        //RU864、AS923
        return loadString(maxValue: 1)
    }

    public func CHHValueList() -> [String] {
        let chlList = CHLValueList()
        guard CHL < chlList.count else { return chlList }
        return Array(chlList[CHL...])
    }

    public func DRValueList() -> [String] {
        if currentRegion() == 0 {
            //AS923
            return ["2", "3", "4", "5"]
        }
        if currentRegion() == 1 {
            //AU915
            return ["2", "3", "4", "5", "6"]
        }
        if currentRegion() == 8 {
            //US915
            return loadString(maxValue: 4)
        }
        return loadString(maxValue: 5)
    }

    public func DRLValueList() -> [String] {
        DRValueList()
    }

    public func DRHValueList() -> [String] {
        let drlList = DRLValueList()
        var lowIndex = 0
        for (index, value) in drlList.enumerated() where Int(value) == (DRL ?? 0) {
            lowIndex = index
            break
        }
        guard lowIndex < drlList.count else { return drlList }
        return Array(drlList[lowIndex...])
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanModem(sucBlock: { returnData in
            success = true
            self.modem = MKBGSwiftPageValue.int(self.resultDic(returnData)["modem"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configModem() -> Bool {
        var success = false
        let modemValue = MKBGSwiftLoRaWANModem(rawValue: modem - 1) ?? .abp
        MKBGSwiftInterface.bg_configModem(modemValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanRegion(sucBlock: { returnData in
            success = true
            var region = MKBGSwiftPageValue.int(self.resultDic(returnData)["region"])
            if (self.platform ?? 0) == 1 {
                //MOKO IoT DM：设备返回通用 region，需要换算成 DM 列表下标
                if region == 5 {
                    region = 1
                } else if region == 8 {
                    region = 2
                } else if region == 1 {
                    region = 4
                } else if region != 0 {
                    region = 0
                }
            }
            self.region = region
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRegion() -> Bool {
        var success = false
        let regionValue = MKBGSwiftLoRaWANRegion(rawValue: currentRegion()) ?? .as923
        MKBGSwiftInterface.bg_configRegion(regionValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevEUI() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanDEVEUI(sucBlock: { returnData in
            success = true
            self.devEUI = MKBGSwiftPageValue.string(self.resultDic(returnData)["devEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevEUI() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configDEVEUI(devEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppEUI() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanAPPEUI(sucBlock: { returnData in
            success = true
            self.appEUI = MKBGSwiftPageValue.string(self.resultDic(returnData)["appEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppEUI() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configAPPEUI(appEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppKey() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanAPPKEY(sucBlock: { returnData in
            success = true
            self.appKey = MKBGSwiftPageValue.string(self.resultDic(returnData)["appKey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppKey() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configAPPKEY(appKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevAddr() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanDEVADDR(sucBlock: { returnData in
            success = true
            self.devAddr = MKBGSwiftPageValue.string(self.resultDic(returnData)["devAddr"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevAddr() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configDEVADDR(devAddr, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppSkey() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanAPPSKEY(sucBlock: { returnData in
            success = true
            self.appSKey = MKBGSwiftPageValue.string(self.resultDic(returnData)["appSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppSkey() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configAPPSKEY(appSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMessageType() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanMessageType(sucBlock: { returnData in
            success = true
            self.messageType = MKBGSwiftPageValue.int(self.resultDic(returnData)["messageType"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMessageType() -> Bool {
        var success = false
        let messageTypeValue = MKBGSwiftLoRaWANMessageType(rawValue: messageType) ?? .unconfirmMessage
        MKBGSwiftInterface.bg_configMessageType(messageTypeValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNwkSkey() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanNWKSKEY(sucBlock: { returnData in
            success = true
            self.nwkSKey = MKBGSwiftPageValue.string(self.resultDic(returnData)["nwkSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNwkSkey() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configNWKSKEY(nwkSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readCHValue() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanCH(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.CHL = MKBGSwiftPageValue.int(result["CHL"])
            self.CHH = MKBGSwiftPageValue.int(result["CHH"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCHValue() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configCHL(CHL, CHH: CHH, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDutyStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanDutyCycleStatus(sucBlock: { returnData in
            success = true
            self.dutyIsOn = MKBGSwiftPageValue.bool(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDutyStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configDutyCycleStatus(dutyIsOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readJoinValue() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanDR(sucBlock: { returnData in
            success = true
            self.join = MKBGSwiftPageValue.int(self.resultDic(returnData)["DR"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configJoinValue() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configDR(join ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readUplinkStrategy() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanUplinkStrategy(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.adrIsOn = MKBGSwiftPageValue.bool(result["isOn"])
            self.transmissions = MKBGSwiftPageValue.int(result["transmissions"])
            self.DRL = MKBGSwiftPageValue.int(result["DRL"])
            self.DRH = MKBGSwiftPageValue.int(result["DRH"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configUplinkStrategy() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_configUplinkStrategy(adrIsOn,
                                                   twice: (transmissions == 2),
                                                   DRL: DRL ?? 0,
                                                   DRH: DRH ?? 0,
                                                   sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func restartDevice() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_restartDevice(sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func checkParams() -> Bool {
        //0:ABP,1:OTAA
        if modem != 1 && modem != 2 {
            return false
        }
        if !MKValid.isStringValid(devEUI) || devEUI.count != 16 {
            return false
        }
        if !MKValid.isStringValid(appEUI) || appEUI.count != 16 {
            return false
        }
        if modem == 1 {
            //ABP
            if !MKValid.isStringValid(devAddr) || devAddr.count != 8 {
                return false
            }
            if !MKValid.isStringValid(nwkSKey) || nwkSKey.count != 32 {
                return false
            }
            if !MKValid.isStringValid(appSKey) || appSKey.count != 32 {
                return false
            }
        } else {
            //OTAA
            if !MKValid.isStringValid(appKey) || appKey.count != 32 {
                return false
            }
        }
        if currentRegion() < 0 || currentRegion() > 9 {
            return false
        }

        if messageType != 0 && messageType != 1 {
            return false
        }
        if needAdvanceSetting {
            if currentRegion() == 1 || currentRegion() == 2 || currentRegion() == 8 {
                if CHL < 0 || CHL > 95 || CHH < CHL || CHH > 95 {
                    return false
                }
            }
            if currentRegion() == 0 || currentRegion() == 2 || currentRegion() == 3
                || currentRegion() == 4 || currentRegion() == 5 || currentRegion() == 6 || currentRegion() == 7 {
                //CN470, CN779, EU433, EU868,KR920, IN865, RU864
                if (join ?? 0) < 0 || (join ?? 0) > 15 {
                    return false
                }
            }
            if transmissions != 1 && transmissions != 2 {
                return false
            }
            if (DRL ?? 0) < 0 || (DRL ?? 0) > 15 || (DRH ?? 0) < (DRL ?? 0) || (DRH ?? 0) > 15 {
                return false
            }
        }
        return true
    }

    private func loadString(maxValue: Int) -> [String] {
        var list: [String] = []
        for i in 0 ... maxValue {
            list.append("\(i)")
        }
        return list
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

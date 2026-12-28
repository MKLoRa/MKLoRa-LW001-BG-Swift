//
//  MKBGSwiftTaskAdopter.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 通信数据解析（对应 OC `MKBGTaskAdopter`）
public enum MKBGSwiftTaskAdopter {

    // MARK: - Public method

    /// 解析读特征返回的数据
    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else {
            return [:]
        }
        switch characteristic.uuid.uuidString.uppercased() {
        case "2A19":
            // 电池电量
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            let battery = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                       range: NSRange(location: 0, length: 2))
            return dataParserGetDataSuccess(["batteryPower": battery], .readBatteryPower)
        case "2A24":
            // 产品型号
            return dataParserGetDataSuccess(["modeID": utf8String(readData)], .readDeviceModel)
        case "2A26":
            // firmware
            return dataParserGetDataSuccess(["firmware": utf8String(readData)], .readFirmware)
        case "2A27":
            // hardware
            return dataParserGetDataSuccess(["hardware": utf8String(readData)], .readHardware)
        case "2A28":
            // soft ware
            return dataParserGetDataSuccess(["software": utf8String(readData)], .readSoftware)
        case "2A29":
            // manufacturerKey
            return dataParserGetDataSuccess(["manufacturer": utf8String(readData)], .readManufacturer)
        case "AA00":
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            var state = ""
            if content.count == 10 {
                state = hexSubstring(content, 8, 2)
            }
            return dataParserGetDataSuccess(["state": state], .connectPassword)
        case "AA02":
            return parseCustomData(readData)
        default:
            return [:]
        }
    }

    /// 解析写特征返回的数据
    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        dataParserGetDataSuccess(["result": true], .default)
    }

    // MARK: - 数据解析

    /// 解析自定义特征（AA02）返回的数据
    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        if hexSubstring(readString, 0, 2) != "ed" {
            return [:]
        }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 6, length: 2))
        if readData.count != dataLen + 4 {
            return [:]
        }
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 2)
        var content = ""
        if dataLen > 0 {
            content = hexSubstring(readString, 8, dataLen * 2)
        }
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    /// 解析不分包的读取数据
    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        let operationID = MKBGSwiftTaskOperationID.default
        var resultDic: [String: Any] = [:]
        switch cmd {
        case "04":
            // 读取设备当前时区
            resultDic = ["timeZone": MKSwiftBleSDKAdopter.signedHexTurnToInt(content)]
            return dataParserGetDataSuccess(resultDic, .readTimeZone)
        case "05":
            // 读取设备连接密码
            let passwordData = data.subdata(in: 4..<data.count)
            let password = String(data: passwordData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["password": password.isEmpty ? "" : password], .readPassword)
        case "06":
            // 读取工作模式
            return dataParserGetDataSuccess(["mode": decimalString(content)], .readWorkMode)
        case "07":
            // 读取设备上电后模式选择
            return dataParserGetDataSuccess(["mode": decimalString(content)], .readRepoweredDefaultMode)
        case "08":
            // 读取心跳间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readDeviceHeartbeatInterval)
        case "09":
            // 读取磁簧开关关机功能
            return dataParserGetDataSuccess(["isOn": content == "01"], .readOffByMagnetStatus)
        case "0a":
            // 读取关机信息上报
            return dataParserGetDataSuccess(["isOn": content == "01"], .readShutdownPayloadStatus)
        case "0b":
            // 读取设备离线定位状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readOfflineFixStatus)
        case "0c":
            // 读取低电参数
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)
            let prompt = hexSubstring(binary, 7, 1)
            let isOn = hexSubstring(binary, 6, 1) == "1"
            return dataParserGetDataSuccess(["prompt": prompt, "isOn": isOn], .readLowPowerParams)
        case "0d":
            // 读取指示灯功能
            let indicatorSettings = MKBGSwiftSDKDataAdopter.fetchIndicatorSettings(content)
            return dataParserGetDataSuccess(["indicatorSettings": indicatorSettings], .readIndicatorSettings)
        case "0e":
            // 读取芯片温度
            let temperature = String(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))
            return dataParserGetDataSuccess(["temperature": temperature], .readTemperatureOfChip)
        case "0f":
            // 读取当前系统时区时间
            let year = decimalString(content, 0, 4)
            var month = decimalString(content, 4, 2)
            if month.count == 1 {
                month = "0" + month
            }
            var day = decimalString(content, 6, 2)
            if day.count == 1 {
                day = "0" + day
            }
            var hour = decimalString(content, 8, 2)
            if hour.count == 1 {
                hour = "0" + hour
            }
            var minute = decimalString(content, 10, 2)
            if minute.count == 1 {
                minute = "0" + minute
            }
            var second = decimalString(content, 12, 2)
            if second.count == 1 {
                second = "0" + second
            }
            return dataParserGetDataSuccess([
                "year": year,
                "month": month,
                "day": day,
                "hour": hour,
                "minute": minute,
                "second": second,
            ], .readCurrentSystemTimeZoneTime)
        case "11":
            // 读取电池电量
            return dataParserGetDataSuccess(["batteryLevel": decimalString(content)], .readBatteryLevel)
        case "12":
            // 读取芯片 MAC
            let macAddress = [
                hexSubstring(content, 0, 2),
                hexSubstring(content, 2, 2),
                hexSubstring(content, 4, 2),
                hexSubstring(content, 6, 2),
                hexSubstring(content, 8, 2),
                hexSubstring(content, 10, 2),
            ].joined(separator: ":")
            return dataParserGetDataSuccess(["macAddress": macAddress.uppercased()], .readMacAddress)
        case "13":
            // 读取产测状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readPCBAStatus)
        case "14":
            // 读取自检故障原因
            return dataParserGetDataSuccess(["status": content], .readSelftestStatus)
        case "15":
            // 读取磁簧开关机方式
            return dataParserGetDataSuccess(["method": decimalString(content)], .readOnOffMethod)
        case "17":
            // 读取电池信息
            return dataParserGetDataSuccess(batteryInformation(content), .readBatteryInformation)
        case "18":
            // 读取上一周期电池电量消耗
            return dataParserGetDataSuccess(batteryInformation(content), .readLastCycleBatteryInformation)
        case "19":
            // 读取所有周期电池电量消耗
            return dataParserGetDataSuccess(batteryInformation(content), .readAllCycleBatteryInformation)
        case "1a":
            // 读取低电触发心跳开关状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readLowPowerPayloadStatus)
        case "1b":
            // 读取低电百分比
            return dataParserGetDataSuccess(["prompt": decimalString(content)], .readLowPowerPrompt)
        case "1d":
            // 读取充电自动开机功能
            return dataParserGetDataSuccess(["isOn": content == "01"], .readAutoPowerOnAfterCharging)
        case "20":
            // 读取定期模式定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readPeriodicModePositioningStrategy)
        case "21":
            // 读取定期模式上报间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readPeriodicModeReportInterval)
        case "22":
            // 读取定时模式定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readTimingModePositioningStrategy)
        case "23":
            // 读取定时模式时间点
            let list = MKBGSwiftSDKDataAdopter.parseTimingModeReportingTimePoint(content)
            return dataParserGetDataSuccess(["pointList": list], .readTimingModeReportingTimePoint)
        case "24":
            // 读取运动模式事件
            let binaryHex = MKSwiftBleSDKAdopter.binaryByhex(content)
            return dataParserGetDataSuccess([
                "notifyEventOnStart": hexSubstring(binaryHex, 7, 1) == "1",
                "fixOnStart": hexSubstring(binaryHex, 6, 1) == "1",
                "notifyEventInTrip": hexSubstring(binaryHex, 5, 1) == "1",
                "fixInTrip": hexSubstring(binaryHex, 4, 1) == "1",
                "notifyEventOnEnd": hexSubstring(binaryHex, 3, 1) == "1",
                "fixOnEnd": hexSubstring(binaryHex, 2, 1) == "1",
            ], .readMotionModeEvents)
        case "25":
            // 读取运动开始定位上报次数
            return dataParserGetDataSuccess(["number": decimalString(content)], .readMotionModeNumberOfFixOnStart)
        case "26":
            // 读取运动开始定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyOnStart)
        case "27":
            // 读取运动中定位间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readMotionModeReportIntervalInTrip)
        case "28":
            // 读取运动中定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyInTrip)
        case "29":
            // 读取运动结束判断时间
            return dataParserGetDataSuccess(["time": decimalString(content)], .readMotionModeTripEndTimeout)
        case "2a":
            // 读取运动结束定位次数
            return dataParserGetDataSuccess(["number": decimalString(content)], .readMotionModeNumberOfFixOnEnd)
        case "2b":
            // 读取运动结束定位间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readMotionModeReportIntervalOnEnd)
        case "2c":
            // 读取运动结束定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readMotionModePosStrategyOnEnd)
        case "2d":
            // 读取下行请求定位策略
            return dataParserGetDataSuccess(["strategy": decimalString(content)], .readDownlinkForPositioningStrategy)
        case "30":
            // 读取 WIFI 定位超时时间
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readWifiPositioningTimeout)
        case "31":
            // 读取 WIFI 定位成功 BSSID 数量
            return dataParserGetDataSuccess(["number": decimalString(content)], .readWifiNumberOfBSSID)
        case "32":
            // 读取 BLE 定位超时时间
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readBLEPositioningTimeout)
        case "33":
            // 读取 BLE 定位成功 Mac 数量
            return dataParserGetDataSuccess(["number": decimalString(content)], .readBLENumberOfMac)
        case "34":
            // 读取蓝牙过滤规则开关与或逻辑
            return dataParserGetDataSuccess(["type": decimalString(content)], .readBLELogicalRelationship)
        case "35":
            // 读取蓝牙过滤规则 1 开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBLEFilterAStatus)
        case "36":
            // 读取蓝牙过滤规则 1 的过滤广播名称
            let rule = decimalString(content, 0, 2)
            var deviceName = ""
            if (Int(rule) ?? 0) > 0 && content.count > 2 {
                deviceName = utf8String(data, offset: 5)
            }
            if deviceName.isEmpty {
                deviceName = ""
            }
            return dataParserGetDataSuccess(["rule": rule, "deviceName": deviceName], .readBLEFilterADeviceName)
        case "37":
            // 读取蓝牙过滤规则 1 过滤的 mac 地址
            let rule = decimalString(content, 0, 2)
            var macAddress = ""
            if (Int(rule) ?? 0) > 0 && content.count > 2 {
                macAddress = hexSubstring(content, 2, content.count - 2)
            }
            return dataParserGetDataSuccess(["rule": rule, "macAddress": macAddress], .readBLEFilterADeviceMac)
        case "38":
            // 读取蓝牙过滤规则 1 过滤的 major 范围
            let rule = decimalString(content, 0, 2)
            var majorLow = ""
            var majorHigh = ""
            if (Int(rule) ?? 0) > 0 && content.count == 10 {
                majorLow = decimalString(content, 2, 4)
                majorHigh = decimalString(content, 6, 4)
            }
            return dataParserGetDataSuccess(["rule": rule, "majorLow": majorLow, "majorHigh": majorHigh],
                                            .readBLEFilterAMajor)
        case "39":
            // 读取蓝牙过滤规则 1 过滤的 minor 范围
            let rule = decimalString(content, 0, 2)
            var minorLow = ""
            var minorHigh = ""
            if (Int(rule) ?? 0) > 0 && content.count == 10 {
                minorLow = decimalString(content, 2, 4)
                minorHigh = decimalString(content, 6, 4)
            }
            return dataParserGetDataSuccess(["rule": rule, "minorLow": minorLow, "minorHigh": minorHigh],
                                            .readBLEFilterAMinor)
        case "3a":
            // 读取蓝牙过滤规则 1 过滤的原始数据
            let rule = decimalString(content, 0, 2)
            return dataParserGetDataSuccess(["rule": rule, "filterList": filterRawDataList(content, rule)],
                                            .readBLEFilterARawData)
        case "3b":
            // 读取蓝牙过滤规则 1 过滤的 UUID
            let rule = decimalString(content, 0, 2)
            var uuid = ""
            if (Int(rule) ?? 0) > 0 && content.count > 2 {
                uuid = hexSubstring(content, 2, content.count - 2)
            }
            return dataParserGetDataSuccess(["rule": rule, "uuid": uuid], .readBLEFilterAUUID)
        case "3c":
            // 读取蓝牙过滤规则 1 过滤的 RSSI
            return dataParserGetDataSuccess(["rssi": MKSwiftBleSDKAdopter.signedHexTurnToInt(content)],
                                            .readBLEFilterARssi)
        case "3e":
            // 读取蓝牙过滤规则 2 开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBLEFilterBStatus)
        case "3f":
            // 读取蓝牙过滤规则 2 的过滤广播名称
            let rule = decimalString(content, 0, 2)
            var deviceName = ""
            if (Int(rule) ?? 0) > 0 && content.count > 2 {
                deviceName = utf8String(data, offset: 5)
            }
            if deviceName.isEmpty {
                deviceName = ""
            }
            return dataParserGetDataSuccess(["rule": rule, "deviceName": deviceName], .readBLEFilterBDeviceName)
        case "40":
            // 读取蓝牙过滤规则 2 过滤的 mac 地址
            let rule = decimalString(content, 0, 2)
            var macAddress = ""
            if (Int(rule) ?? 0) > 0 && content.count > 2 {
                macAddress = hexSubstring(content, 2, content.count - 2)
            }
            return dataParserGetDataSuccess(["rule": rule, "macAddress": macAddress], .readBLEFilterBDeviceMac)
        case "41":
            // 读取蓝牙过滤规则 2 过滤的 major 范围
            let rule = decimalString(content, 0, 2)
            var majorLow = ""
            var majorHigh = ""
            if (Int(rule) ?? 0) > 0 && content.count == 10 {
                majorLow = decimalString(content, 2, 4)
                majorHigh = decimalString(content, 6, 4)
            }
            return dataParserGetDataSuccess(["rule": rule, "majorLow": majorLow, "majorHigh": majorHigh],
                                            .readBLEFilterBMajor)
        case "42":
            // 读取蓝牙过滤规则 2 过滤的 minor 范围
            let rule = decimalString(content, 0, 2)
            var minorLow = ""
            var minorHigh = ""
            if (Int(rule) ?? 0) > 0 && content.count == 10 {
                minorLow = decimalString(content, 2, 4)
                minorHigh = decimalString(content, 6, 4)
            }
            return dataParserGetDataSuccess(["rule": rule, "minorLow": minorLow, "minorHigh": minorHigh],
                                            .readBLEFilterBMinor)
        case "43":
            // 读取蓝牙过滤规则 2 过滤的原始数据
            let rule = decimalString(content, 0, 2)
            return dataParserGetDataSuccess(["rule": rule, "filterList": filterRawDataList(content, rule)],
                                            .readBLEFilterBRawData)
        case "44":
            // 读取蓝牙过滤规则 2 过滤的 UUID
            let rule = decimalString(content, 0, 2)
            var uuid = ""
            if (Int(rule) ?? 0) > 0 && content.count > 2 {
                uuid = hexSubstring(content, 2, content.count - 2)
            }
            return dataParserGetDataSuccess(["rule": rule, "uuid": uuid], .readBLEFilterBUUID)
        case "45":
            // 读取蓝牙过滤规则 2 过滤的 RSSI
            return dataParserGetDataSuccess(["rssi": MKSwiftBleSDKAdopter.signedHexTurnToInt(content)],
                                            .readBLEFilterBRssi)
        case "47":
            // 读取 GPS 冷启动超时时间
            return dataParserGetDataSuccess(["time": decimalString(content)], .readGpsColdStardTime)
        case "48":
            // 读取 GPS 粗定位精度
            return dataParserGetDataSuccess(["value": decimalString(content)], .readGpsCoarseAccuracyMask)
        case "49":
            // 读取 GPS 精确定位精度
            return dataParserGetDataSuccess(["value": decimalString(content)], .readGpsFineAccuracyTarget)
        case "4a":
            // 读取 GPS 粗定位超时时间
            return dataParserGetDataSuccess(["time": decimalString(content)], .readGpsCoarseTime)
        case "4b":
            // 读取 GPS 精确定位超时时间
            return dataParserGetDataSuccess(["time": decimalString(content)], .readGpsFineTime)
        case "4c":
            // 读取 GPS 位置精度因子
            return dataParserGetDataSuccess(["value": decimalString(content)], .readGpsPDOPLimit)
        case "4d":
            // 读取 GPS 搜星模式
            return dataParserGetDataSuccess(["type": decimalString(content)], .readGpsFixMode)
        case "4e":
            // 读取 GPS 模式
            return dataParserGetDataSuccess(["type": decimalString(content)], .readGpsMode)
        case "4f":
            // 读取 GPS 定位预算
            return dataParserGetDataSuccess(["time": decimalString(content)], .readGpsTimeBudget)
        case "50":
            // 读取 GPS 辅助定位状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readGpsAutonomousAidingStatus)
        case "51":
            // 读取 GPS 辅助定位精度
            return dataParserGetDataSuccess(["value": decimalString(content)], .readGpsAdingAccuracy)
        case "52":
            // 读取 GPS 辅助定位超时时间
            return dataParserGetDataSuccess(["time": decimalString(content)], .readGpsAidingTime)
        case "53":
            // 读取 GPS 上传数据类型
            return dataParserGetDataSuccess(["extremeMode": content == "01"], .readGpsExtremeModeStatus)
        case "54":
            // 读取 GPS 定位结束机制
            return dataParserGetDataSuccess(["mechanism": decimalString(content)], .readGPSFixMechanism)
        case "55":
            // 读取上报海拔高度开关
            return dataParserGetDataSuccess(["isOn": content == "01"], .readAltitudeDataReportStatus)
        case "60":
            // 读取 LoRaWAN 频段
            return dataParserGetDataSuccess(["region": decimalString(content)], .readLorawanRegion)
        case "61":
            // 读取 LoRaWAN 入网类型
            return dataParserGetDataSuccess(["modem": decimalString(content)], .readLorawanModem)
        case "62":
            // 读取 LoRaWAN 网络状态
            return dataParserGetDataSuccess(["status": decimalString(content)], .readLorawanNetworkStatus)
        case "63":
            // 读取 LoRaWAN DEVEUI
            return dataParserGetDataSuccess(["devEUI": content], .readLorawanDEVEUI)
        case "64":
            // 读取 LoRaWAN APPEUI
            return dataParserGetDataSuccess(["appEUI": content], .readLorawanAPPEUI)
        case "65":
            // 读取 LoRaWAN APPKEY
            return dataParserGetDataSuccess(["appKey": content], .readLorawanAPPKEY)
        case "66":
            // 读取 LoRaWAN DEVADDR
            return dataParserGetDataSuccess(["devAddr": content], .readLorawanDEVADDR)
        case "67":
            // 读取 LoRaWAN APPSKEY
            return dataParserGetDataSuccess(["appSkey": content], .readLorawanAPPSKEY)
        case "68":
            // 读取 LoRaWAN nwkSkey
            return dataParserGetDataSuccess(["nwkSkey": content], .readLorawanNWKSKEY)
        case "69":
            // 读取 LoRaWAN 上行数据类型
            return dataParserGetDataSuccess(["messageType": decimalString(content)], .readLorawanMessageType)
        case "6a":
            // 读取 LoRaWAN CH
            return dataParserGetDataSuccess([
                "CHL": decimalString(content, 0, 2),
                "CHH": decimalString(content, 2, 2),
            ], .readLorawanCH)
        case "6b":
            // 读取 LoRaWAN DR
            return dataParserGetDataSuccess(["DR": decimalString(content)], .readLorawanDR)
        case "6c":
            // 读取 LoRaWAN 数据发送策略
            let isOn = hexSubstring(content, 0, 2) == "01"
            let transmissions = decimalString(content, 2, 2)
            let DRL = decimalString(content, 4, 2)
            let DRH = decimalString(content, 6, 2)
            return dataParserGetDataSuccess([
                "isOn": isOn,
                "transmissions": transmissions,
                "DRL": DRL,
                "DRH": DRH,
            ], .readLorawanUplinkStrategy)
        case "6d":
            // 读取 LoRaWAN duty cycle
            return dataParserGetDataSuccess(["isOn": content == "01"], .readLorawanDutyCycleStatus)
        case "6e":
            // 读取 LoRaWAN devtime 指令同步间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanDevTimeSyncInterval)
        case "6f":
            // 读取 LoRaWAN 定时重连时间
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readLorawanReconnectInterval)
        case "70":
            // 读取 Beacon 模式状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readBeaconModeStatus)
        case "71":
            // 读取 Beacon 广播间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readBeaconAdvInterval)
        case "72":
            // 读取可连接状态
            return dataParserGetDataSuccess(["connectable": content == "01"], .readDeviceConnectable)
        case "73":
            // 读取蓝牙配置模式下广播超时时间
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readDeviceBroadcastTimeout)
        case "74":
            // 读取设备 UUID
            let uuid = [
                hexSubstring(content, 0, 8),
                hexSubstring(content, 8, 4),
                hexSubstring(content, 12, 4),
                hexSubstring(content, 16, 4),
                hexSubstring(content, 20, 12),
            ].joined(separator: "-")
            return dataParserGetDataSuccess(["uuid": uuid], .readBeaconProximityUUID)
        case "75":
            // 读取设备 Major
            return dataParserGetDataSuccess(["major": decimalString(content)], .readBeaconMajor)
        case "76":
            // 读取设备 Minor
            return dataParserGetDataSuccess(["minor": decimalString(content)], .readBeaconMinor)
        case "77":
            // 读取设备 measured power
            let measuredPower = String(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))
            return dataParserGetDataSuccess(["measuredPower": measuredPower], .readMeasuredPower)
        case "78":
            // 读取设备 Tx Power
            let txPower = MKBGSwiftSDKDataAdopter.fetchTxPowerValueString(content)
            return dataParserGetDataSuccess(["txPower": txPower], .readTxPower)
        case "79":
            // 读取设备名称
            let deviceName = utf8String(data, offset: 4)
            return dataParserGetDataSuccess(["deviceName": deviceName.isEmpty ? "" : deviceName], .readDeviceName)
        case "7a":
            // 读取蓝牙扫描 phy 选择
            let value = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 0, length: content.count))
            var phyType = "0"
            if value == 1 {
                phyType = "1"
            } else if value == 2 {
                phyType = "3"
            } else if value == 3 {
                phyType = "2"
            }
            return dataParserGetDataSuccess(["phyType": phyType], .readScanningPHYType)
        case "80":
            // 读取三轴唤醒条件
            return dataParserGetDataSuccess([
                "threshold": decimalString(content, 0, 2),
                "duration": decimalString(content, 2, 2),
            ], .readThreeAxisWakeupConditions)
        case "81":
            // 读取运动检测判断
            return dataParserGetDataSuccess([
                "threshold": decimalString(content, 0, 2),
                "duration": decimalString(content, 2, 2),
            ], .readThreeAxisMotionParameters)
        case "82":
            // 读取震动检测开关状态
            return dataParserGetDataSuccess(["isOn": content == "01"], .readVibrationDetectionStatus)
        case "83":
            // 读取震动检测阈值
            return dataParserGetDataSuccess(["threshold": decimalString(content)], .readVibrationThresholds)
        case "84":
            // 读取震动上发间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readVibrationDetectionReportInterval)
        case "85":
            // 读取震动次数判断间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readVibrationTimeout)
        case "86":
            // 读取闲置功能使能
            return dataParserGetDataSuccess(["isOn": content == "01"], .readManDownDetection)
        case "87":
            // 读取闲置超时时间
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readIdleDetectionTimeout)
        case "88":
            // 读取防拆报警使能
            return dataParserGetDataSuccess(["isOn": content == "01"], .readTamperAlarmStatus)
        case "89":
            // 读取活动记录使能
            return dataParserGetDataSuccess(["isOn": content == "01"], .readActiveStateCountStatus)
        case "8a":
            // 读取活动判定间隔
            return dataParserGetDataSuccess(["interval": decimalString(content)], .readActiveStateTimeout)
        default:
            return dataParserGetDataSuccess(resultDic, operationID)
        }
    }

    /// 解析配置指令返回的数据
    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID = MKBGSwiftTaskOperationID.default
        let success = (content == "01")
        switch cmd {
        case "01":
            // 重启设备
            operationID = .restartDevice
        case "02":
            // 恢复出厂设置
            operationID = .factoryReset
        case "03":
            // 设置时间同步
            operationID = .configDeviceTime
        case "04":
            // 设置时区
            operationID = .configTimeZone
        case "05":
            // 设置连接密码
            operationID = .configPassword
        case "06":
            // 设置工作模式
            operationID = .configWorkMode
        case "07":
            // 设置设备上电后模式
            operationID = .configRepoweredDefaultMode
        case "08":
            // 设置心跳间隔
            operationID = .configHeartbeatInterval
        case "09":
            // 设置磁簧开关关机功能
            operationID = .configOffByMagnetStatus
        case "0a":
            // 设置关机信息上报
            operationID = .configShutdownPayloadStatus
        case "0b":
            // 设置离线定位功能
            operationID = .configOfflineFixStatus
        case "0c":
            // 设置低电模式
            operationID = .configLowPowerPayload
        case "0d":
            // 设置指示灯功能
            operationID = .configIndicatorSettings
        case "15":
            // 设置磁簧开关机方式
            operationID = .configOnOffMethod
        case "16":
            // 清除电池电量数据
            operationID = .batteryReset
        case "1a":
            // 配置低电触发心跳开关状态
            operationID = .configLowPowerPayloadStatus
        case "1b":
            // 配置低电百分比
            operationID = .configLowPowerPrompt
        case "1d":
            // 配置充电自动开机功能
            operationID = .configAutoPowerOnAfterCharging
        case "20":
            // 设置定期模式定位策略
            operationID = .configPeriodicModePositioningStrategy
        case "21":
            // 设置定期模式上报间隔
            operationID = .configPeriodicModeReportInterval
        case "22":
            // 设置定时模式定位策略
            operationID = .configTimingModePositioningStrategy
        case "23":
            // 设置定时模式时间点
            operationID = .configTimingModeReportingTimePoint
        case "24":
            // 设置运动模式事件
            operationID = .configMotionModeEvents
        case "25":
            // 设置运动开始定位上报次数
            operationID = .configMotionModeNumberOfFixOnStart
        case "26":
            // 设置运动开始定位策略
            operationID = .configMotionModePosStrategyOnStart
        case "27":
            // 设置运动中定位间隔
            operationID = .configMotionModeReportIntervalInTrip
        case "28":
            // 设置运动中定位策略
            operationID = .configMotionModePosStrategyInTrip
        case "29":
            // 设置运动结束判断时间
            operationID = .configMotionModeTripEndTimeout
        case "2a":
            // 设置运动结束定位次数
            operationID = .configMotionModeNumberOfFixOnEnd
        case "2b":
            // 设置运动结束定位间隔
            operationID = .configMotionModeReportIntervalOnEnd
        case "2c":
            // 设置运动结束定位策略
            operationID = .configMotionModePosStrategyOnEnd
        case "2d":
            // 设置下行请求定位策略
            operationID = .configDownlinkForPositioningStrategy
        case "30":
            // 设置 WIFI 定位超时时间
            operationID = .configWifiPositioningTimeout
        case "31":
            // 设置 WIFI 定位成功 BSSID 数量
            operationID = .configWifiNumberOfBSSID
        case "32":
            // 设置 BLE 定位超时时间
            operationID = .configBLEPositioningTimeout
        case "33":
            // 设置 BLE 定位成功 Mac 数量
            operationID = .configBLENumberOfMac
        case "34":
            // 配置蓝牙过滤规则开关逻辑
            operationID = .configBLELogicalRelationship
        case "35":
            // 配置过滤规则 1 的开关状态
            operationID = .configBLEFilterAStatus
        case "36":
            // 配置过滤规则 1 的广播名称
            operationID = .configBLEFilterADeviceName
        case "37":
            // 配置过滤规则 1 的 MAC 地址
            operationID = .configBLEFilterAMac
        case "38":
            // 配置过滤规则 1 的 MAJOR 范围
            operationID = .configBLEFilterAMajor
        case "39":
            // 配置过滤规则 1 的 MINOR 范围
            operationID = .configBLEFilterAMinor
        case "3a":
            // 配置过滤规则 1 的 raw data
            operationID = .configBLEFilterARawData
        case "3b":
            // 配置过滤规则 1 的 UUID
            operationID = .configBLEFilterAUUID
        case "3c":
            // 配置过滤规则 1 的 RSSI
            operationID = .configBLEFilterARSSI
        case "3e":
            // 配置过滤规则 2 的开关状态
            operationID = .configBLEFilterBStatus
        case "3f":
            // 配置过滤规则 2 的广播名称
            operationID = .configBLEFilterBDeviceName
        case "40":
            // 配置过滤规则 2 的 MAC 地址
            operationID = .configBLEFilterBMac
        case "41":
            // 配置过滤规则 2 的 MAJOR 范围
            operationID = .configBLEFilterBMajor
        case "42":
            // 配置过滤规则 2 的 MINOR 范围
            operationID = .configBLEFilterBMinor
        case "43":
            // 配置过滤规则 2 的 raw data
            operationID = .configBLEFilterBRawData
        case "44":
            // 配置过滤规则 2 的 UUID
            operationID = .configBLEFilterBUUID
        case "45":
            // 配置过滤规则 2 的 RSSI
            operationID = .configBLEFilterBRSSI
        case "47":
            // 配置 GPS 冷启动超时时间
            operationID = .configGpsColdStardTime
        case "48":
            // 配置 GPS 粗定位精度
            operationID = .configGpsCoarseAccuracyMask
        case "49":
            // 配置 GPS 精确定位精度
            operationID = .configGpsFineAccuracyTarget
        case "4a":
            // 配置 GPS 粗定位超时时间
            operationID = .configGpsCoarseTime
        case "4b":
            // 配置 GPS 精确定位超时时间
            operationID = .configGpsFineTime
        case "4c":
            // 配置 GPS 位置精度因子
            operationID = .configGpsPDOPLimit
        case "4d":
            // 配置 GPS 搜星模式
            operationID = .configGpsFixMode
        case "4e":
            // 配置 GPS 模式
            operationID = .configGpsMode
        case "4f":
            // 配置 GPS 定位预算
            operationID = .configGpsTimeBudget
        case "50":
            // 配置 GPS 辅助定位状态
            operationID = .configGpsAutonomousAidingStatus
        case "51":
            // 配置 GPS 辅助定位精度
            operationID = .configGpsAdingAccuracy
        case "52":
            // 配置 GPS 辅助定位超时时间
            operationID = .configGpsAidingTime
        case "53":
            // 配置 GPS 上传数据类型
            operationID = .configGpsExtremeModeStatus
        case "54":
            // 配置 GPS 定位结束机制
            operationID = .configGPSFixMechanism
        case "55":
            // 配置上报海拔高度开关
            operationID = .configAltitudeDataReportStatus
        case "60":
            // region
            operationID = .configRegion
        case "61":
            // modem
            operationID = .configModem
        case "63":
            // devEUI
            operationID = .configDEVEUI
        case "64":
            // appEUI
            operationID = .configAPPEUI
        case "65":
            // appKey
            operationID = .configAPPKEY
        case "66":
            // devAddr
            operationID = .configDEVADDR
        case "67":
            // appSkey
            operationID = .configAPPSKEY
        case "68":
            // nwkSkey
            operationID = .configNWKSKEY
        case "69":
            // message type
            operationID = .configMessageType
        case "6a":
            // CH
            operationID = .configCHValue
        case "6b":
            // DR
            operationID = .configDRValue
        case "6c":
            // LoRaWAN 数据发送策略
            operationID = .configUplinkStrategy
        case "6d":
            // duty cycle
            operationID = .configDutyCycleStatus
        case "6e":
            // sync time interval
            operationID = .configTimeSyncInterval
        case "6f":
            // LoRaWAN 定时重连时间
            operationID = .configReconnectInterval
        case "70":
            // 配置 Beacon 的开关状态
            operationID = .configBeaconModeStatus
        case "71":
            // 配置 Beacon 广播间隔
            operationID = .configBeaconAdvInterval
        case "72":
            // 配置蓝牙可连接状态
            operationID = .configDeviceConnectable
        case "73":
            // 配置蓝牙配置模式下广播超时时间
            operationID = .configDeviceBroadcastTimeout
        case "74":
            // 配置 UUID
            operationID = .configBeaconProximityUUID
        case "75":
            // 配置 Major
            operationID = .configBeaconMajor
        case "76":
            // 配置 Minor
            operationID = .configBeaconMinor
        case "77":
            // 配置 Measured Power (RSSI@1m)
            operationID = .configMeasuredPower
        case "78":
            // 配置蓝牙 TX power
            operationID = .configTxPower
        case "79":
            // 配置蓝牙广播名称
            operationID = .configDeviceName
        case "7a":
            // 配置 Scanning Type/PHY
            operationID = .configScanningPHYType
        case "80":
            // 配置三轴唤醒条件
            operationID = .configThreeAxisWakeupConditions
        case "81":
            // 配置运动检测判断
            operationID = .configThreeAxisMotionParameters
        case "82":
            // 配置震动检测使能
            operationID = .configVibrationDetectionStatus
        case "83":
            // 配置震动检测阈值
            operationID = .configVibrationThresholds
        case "84":
            // 配置震动上发间隔
            operationID = .configVibrationDetectionReportInterval
        case "85":
            // 配置震动次数判断间隔
            operationID = .configVibrationTimeout
        case "86":
            // 配置闲置功能使能
            operationID = .configManDownDetectionStatus
        case "87":
            // 配置闲置超时时间
            operationID = .configIdleDetectionTimeout
        case "88":
            // 配置防拆报警使能
            operationID = .configTamperAlarmStatus
        case "89":
            // 配置活动记录使能
            operationID = .configActiveStateCountStatus
        case "8a":
            // 配置活动判定间隔
            operationID = .configActiveStateTimeout
        case "8b":
            // 闲置清除
            operationID = .configIdleStutasReset
        case "a0":
            // 读取多少天本地存储的数据
            operationID = .readNumberOfDaysStoredData
        case "a1":
            // 清除存储的所有数据
            operationID = .clearAllDatas
        case "a2":
            // 暂停/恢复数据传输
            operationID = .pauseSendLocalData
        default:
            break
        }
        return dataParserGetDataSuccess(["success": success], operationID)
    }

    // MARK: - Private method

    /// 组装最终返回结果（对应 OC `dataParserGetDataSuccess:operationID:`）
    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 _ operationID: MKBGSwiftTaskOperationID) -> [String: Any] {
        if returnData.isEmpty {
            return [:]
        }
        return [
            "returnData": returnData,
            "operationID": operationID.rawValue,
        ]
    }

    /// 电池信息（对应 OC `parseCustomReadData:` 中 cmd 17/18/19 的解析）
    private static func batteryInformation(_ content: String) -> [String: Any] {
        [
            "workTimes": decimalString(content, 0, 8),
            "advCount": decimalString(content, 8, 8),
            "axisWakeupTimes": decimalString(content, 16, 8),
            "blePostionTimes": decimalString(content, 24, 8),
            "wifiPostionTimes": decimalString(content, 32, 8),
            "gpsPostionTimes": decimalString(content, 40, 8),
            "loraSendCount": decimalString(content, 48, 8),
            "loraPowerConsumption": decimalString(content, 56, 8),
            "batteryPower": decimalString(content, 64, 8),
            "staticReportCount": decimalString(content, 72, 8),
            "moveReportCount": decimalString(content, 80, 8),
        ]
    }

    /// 过滤原始数据列表（最多五条过滤数据）
    private static func filterRawDataList(_ content: String, _ rule: String) -> [[String: Any]] {
        var filterList: [[String: Any]] = []
        guard (Int(rule) ?? 0) > 0 else {
            return filterList
        }
        var subIndex = 2
        for i in 0..<5 {
            let index0Len = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                  range: NSRange(location: subIndex, length: 2))
            let index0Data = hexSubstring(content, subIndex + 2, index0Len * 2)
            let index0Dic: [String: Any] = [
                "dataType": hexSubstring(index0Data, 0, 2),
                "minIndex": decimalString(index0Data, 2, 2),
                "maxIndex": decimalString(index0Data, 4, 2),
                "rawData": (index0Data as NSString).substring(from: 6),
                "index": i,
            ]
            filterList.append(index0Dic)
            subIndex += (index0Data.count + 2)
            if subIndex >= content.count {
                break
            }
        }
        return filterList
    }

    /// 取十六进制字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func hexSubstring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }

    /// 整个十六进制字符串转十进制字符串（对应 OC `getDecimalStringWithHex:range:`）
    private static func decimalString(_ content: String) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: 0, length: content.count))
    }

    /// 指定范围的十六进制字符串转十进制字符串
    private static func decimalString(_ content: String, _ location: Int, _ length: Int) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: location, length: length))
    }

    /// Data 转 UTF8 字符串（对应 OC `initWithData:encoding:`）
    private static func utf8String(_ data: Data, offset: Int = 0) -> String {
        guard offset >= 0, offset <= data.count else {
            return ""
        }
        let subData = data.subdata(in: offset..<data.count)
        guard let string = String(data: subData, encoding: .utf8), !string.isEmpty else {
            return ""
        }
        return string
    }
}

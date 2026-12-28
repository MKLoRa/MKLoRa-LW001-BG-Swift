//
//  MKBGSwiftSDKDataAdopter.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation

import MKSwiftBleModule

/// 数据转换工具（对应 OC `MKBGSDKDataAdopter`）
public enum MKBGSwiftSDKDataAdopter {

    // MARK: - 枚举转换

    /// 定位策略对应的指令值
    public static func fetchPositioningStrategyCommand(_ strategy: MKBGSwiftPositioningStrategy) -> String {
        switch strategy {
        case .wifi:
            return "01"
        case .ble:
            return "02"
        case .gps:
            return "04"
        case .wifiAndGps:
            return "05"
        case .bleAndGps:
            return "06"
        case .wifiAndBle:
            return "03"
        case .wifiAndBleAndGps:
            return "07"
        }
    }

    /// 工作模式对应的指令值
    public static func fetchDeviceModeValue(_ deviceMode: MKBGSwiftDeviceMode) -> String {
        switch deviceMode {
        case .offMode:
            return "00"
        case .standbyMode:
            return "01"
        case .periodicMode:
            return "02"
        case .timingMode:
            return "03"
        case .motionMode:
            return "04"
        }
    }

    /// GPS 搜星模式对应的指令值
    public static func fetchGpsFixModeValue(_ mode: MKBGSwiftGpsFixMode) -> String {
        switch mode {
        case .twoD:
            return "00"
        case .threeD:
            return "01"
        case .auto:
            return "02"
        }
    }

    /// GPS 模式对应的指令值
    public static func fetchGpsModeValue(_ mode: MKBGSwiftGpsMode) -> String {
        switch mode {
        case .portable:
            return "00"
        case .stationary:
            return "01"
        case .pedestrian:
            return "02"
        case .automotive:
            return "03"
        case .atSea:
            return "04"
        case .airborneLessThan1g:
            return "05"
        case .airborneLessThan2g:
            return "06"
        case .airborneLessThan4g:
            return "07"
        case .wrist:
            return "08"
        case .bike:
            return "09"
        }
    }

    /// LoRaWAN 频段对应的指令值
    public static func lorawanRegionString(_ region: MKBGSwiftLoRaWANRegion) -> String {
        switch region {
        case .as923:
            return "00"
        case .au915:
            return "01"
        case .cn470:
            return "02"
        case .cn779:
            return "03"
        case .eu433:
            return "04"
        case .eu868:
            return "05"
        case .kr920:
            return "06"
        case .in865:
            return "07"
        case .us915:
            return "08"
        case .ru864:
            return "09"
        }
    }

    /// 校验 BLE 过滤原始数据（对应 OC `isConfirmRawFilterProtocol:`）
    public static func isConfirmRawFilterProtocol(_ filterProtocol: MKBGSwiftBLEFilterRawDataProtocol) -> Bool {
        let dataType = filterProtocol.dataType
        guard !dataType.isEmpty, dataType.count == 2,
              MKSwiftBleSDKAdopter.checkHexCharacter(dataType) else {
            return false
        }
        let rawData = filterProtocol.rawData
        if filterProtocol.minIndex == 0 && filterProtocol.maxIndex == 0 {
            if rawData.isEmpty || rawData.count > 58
                || !MKSwiftBleSDKAdopter.checkHexCharacter(rawData) || (rawData.count % 2 != 0) {
                return false
            }
            return true
        }
        if filterProtocol.minIndex < 0 || filterProtocol.minIndex > 62
            || filterProtocol.maxIndex < 0 || filterProtocol.maxIndex > 62 {
            return false
        }
        if filterProtocol.maxIndex < filterProtocol.minIndex {
            return false
        }
        if rawData.isEmpty || rawData.count > 58 || !MKSwiftBleSDKAdopter.checkHexCharacter(rawData) {
            return false
        }
        let totalLen = (filterProtocol.maxIndex - filterProtocol.minIndex + 1) * 2
        if rawData.count != totalLen {
            return false
        }
        return true
    }

    /// 定时模式上报时间点指令内容（对应 OC `fetchTimingModeReportingTimePoint:`）
    public static func fetchTimingModeReportingTimePoint(_ dataList: [MKBGSwiftTimingModeReportingTimePointProtocol]) -> String {
        if dataList.count > 10 {
            return ""
        }
        if dataList.isEmpty {
            return "00"
        }
        var resultString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataList.count), byteLen: 1)
        for data in dataList {
            if data.hour < 0 || data.hour > 23 || data.minuteGear < 0 || data.minuteGear > 3 {
                return ""
            }
            var timeValue = 0
            if data.hour == 0 && data.minuteGear == 0 {
                timeValue = 96
            } else {
                timeValue = 4 * data.hour + data.minuteGear
            }
            resultString += MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 1)
        }
        return resultString
    }

    /// 解析定时模式上报时间点（对应 OC `parseTimingModeReportingTimePoint:`）
    public static func parseTimingModeReportingTimePoint(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 2 {
            return []
        }
        if content == "00" {
            return []
        }
        let totalByte = content.count / 2
        var tempList: [[String: Any]] = []
        for i in 0..<totalByte {
            let tempString = (content as NSString).substring(with: NSRange(location: i * 2, length: 2))
            let tempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                  range: NSRange(location: 0, length: tempString.count))
            var hour = 0
            var minuteGear = 0
            if tempValue < 96 {
                // 如果是 96，表示 00:00
                hour = tempValue / 4
                minuteGear = tempValue % 4
            }
            tempList.append([
                "hour": hour,
                "minuteGear": minuteGear,
            ])
        }
        return tempList
    }

    /// 蓝牙发射功率对应的指令值
    public static func fetchTxPower(_ txPower: MKBGSwiftTxPower) -> String {
        switch txPower {
        case .eight8dBm:
            return "08"
        case .seven7dBm:
            return "07"
        case .six6dBm:
            return "06"
        case .five5dBm:
            return "05"
        case .four4dBm:
            return "04"
        case .three3dBm:
            return "03"
        case .two2dBm:
            return "02"
        case .zero0dBm:
            return "00"
        case .neg4dBm:
            return "fc"
        case .neg8dBm:
            return "f8"
        case .neg12dBm:
            return "f4"
        case .neg16dBm:
            return "f0"
        case .neg20dBm:
            return "ec"
        case .neg40dBm:
            return "d8"
        }
    }

    /// 解析指示灯开关状态（对应 OC `fetchIndicatorSettings:`）
    public static func fetchIndicatorSettings(_ content: String) -> [String: Any] {
        let hex = content as NSString
        let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hex.substring(with: NSRange(location: 0, length: 2))) as NSString
        let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hex.substring(with: NSRange(location: 2, length: 2))) as NSString
        let tamper = binaryLow.substring(with: NSRange(location: 7, length: 1)) == "1"
        let lowPower = binaryLow.substring(with: NSRange(location: 6, length: 1)) == "1"
        let inBluetoothFix = binaryLow.substring(with: NSRange(location: 5, length: 1)) == "1"
        let btFixSuccessful = binaryLow.substring(with: NSRange(location: 4, length: 1)) == "1"
        let failToBTFix = binaryLow.substring(with: NSRange(location: 3, length: 1)) == "1"
        let inGPSFix = binaryLow.substring(with: NSRange(location: 2, length: 1)) == "1"
        let gpsFixSuccessful = binaryLow.substring(with: NSRange(location: 1, length: 1)) == "1"
        let failToGPSFix = binaryLow.substring(with: NSRange(location: 0, length: 1)) == "1"
        let inWIFIFix = binaryHigh.substring(with: NSRange(location: 7, length: 1)) == "1"
        let wifiFixSuccessful = binaryHigh.substring(with: NSRange(location: 6, length: 1)) == "1"
        let failToWIFIFix = binaryHigh.substring(with: NSRange(location: 5, length: 1)) == "1"
        return [
            "Tamper": tamper,
            "LowPower": lowPower,
            "InBluetoothFix": inBluetoothFix,
            "BTFixSuccessful": btFixSuccessful,
            "FailToBTFix": failToBTFix,
            "InGPSFix": inGPSFix,
            "GPSFixsuccessful": gpsFixSuccessful,
            "FailToGPSFix": failToGPSFix,
            "InWIFIFix": inWIFIFix,
            "WIFIFixSuccessful": wifiFixSuccessful,
            "FailToWIFIFix": failToWIFIFix,
        ]
    }

    /// 蓝牙扫描 PHY 模式对应的指令值
    public static func fetchPHYTypeString(_ mode: MKBGSwiftPHYMode) -> String {
        switch mode {
        case .ble4:
            return "00"
        case .ble5:
            return "01"
        case .codedBle5:
            return "02"
        case .ble4AndBle5:
            return "03"
        }
    }

    /// 磁簧开关机方式对应的指令值
    public static func fetchOnOffMethodString(_ method: MKBGSwiftOnOffMethod) -> String {
        switch method {
        case .multipleApproaches:
            return "00"
        case .continuousApproach:
            return "01"
        }
    }

    /// 蓝牙发射功率指令值对应的文案（对应 OC `MKBGTaskAdopter fetchTxPower:`）
    public static func fetchTxPowerValueString(_ content: String) -> String {
        switch content {
        case "08":
            return "8dBm"
        case "07":
            return "7dBm"
        case "06":
            return "6dBm"
        case "05":
            return "5dBm"
        case "04":
            return "4dBm"
        case "03":
            return "3dBm"
        case "02":
            return "2dBm"
        case "00":
            return "0dBm"
        case "fc":
            return "-4dBm"
        case "f8":
            return "-8dBm"
        case "f4":
            return "-12dBm"
        case "f0":
            return "-16dBm"
        case "ec":
            return "-20dBm"
        case "d8":
            return "-40dBm"
        default:
            return "0dBm"
        }
    }
}

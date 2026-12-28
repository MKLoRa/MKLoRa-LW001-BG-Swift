//
//  MKBGSwiftInterface+Config.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - 设备配置接口（对应 OC `MKBGInterface (MKBGConfig)`）

public extension MKBGSwiftInterface {

    // MARK: - 设备系统应用信息配置

    /// Restart the device.
    static func bg_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice,
                   data: "ed010100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reset.
    static func bg_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset,
                   data: "ed010200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Sync device time.
    /// - Parameter timestamp: UTC
    static func bg_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        let commandString = "ed010304" + value
        configData(withTaskID: .configDeviceTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the time zone of the device.
    /// - Parameter timeZone: -12~12
    static func bg_configTimeZone(_ timeZone: Int,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if timeZone < -12 || timeZone > 12 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let zoneValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        let commandString = "ed010401" + zoneValue
        configData(withTaskID: .configTimeZone,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the connection password.
    /// - Parameter password: 8 characters long ascii code
    static func bg_configPassword(_ password: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if password.isEmpty || password.count != 8 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        var commandData = ""
        for char in password {
            commandData += String(format: "%1lx", char.asciiValue ?? 0)
        }
        let commandString = "ed010508" + commandData
        configData(withTaskID: .configPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the working mode of the device.
    static func bg_configWorkMode(_ deviceMode: MKBGSwiftDeviceMode,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        let mode = MKBGSwiftSDKDataAdopter.fetchDeviceModeValue(deviceMode)
        let commandString = "ed010601" + mode
        configData(withTaskID: .configWorkMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Default Operating mode after the device is repowered.
    static func bg_configRepoweredDefaultMode(_ mode: MKBGSwiftRepoweredDefaultMode,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        var modeString = "00"
        if mode == .revertToLastMode {
            modeString = "01"
        }
        let commandString = "ed010701" + modeString
        configData(withTaskID: .configRepoweredDefaultMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the heartbeat packet interval of the device.
    /// - Parameter interval: 300S~86400S
    static func bg_configHeartbeatInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 300 || interval > 86400 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed010804" + timeString
        configData(withTaskID: .configHeartbeatInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Off By Magnet Status.
    static func bg_configOffByMagnetStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01090101" : "ed01090100")
        configData(withTaskID: .configOffByMagnetStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Shutdown Payload Status.
    static func bg_configShutdownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed010a0101" : "ed010a0100")
        configData(withTaskID: .configShutdownPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Whether to enable positioning when the device fails to connect to the Lorawan network.
    static func bg_configOfflineFix(_ isOn: Bool,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed010b0101" : "ed010b0100")
        configData(withTaskID: .configOfflineFixStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure low battery related parameters.
    static func bg_configLowPowerPayload(_ isOn: Bool,
                                         prompt: MKBGSwiftLowPowerPrompt,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let payload = (isOn ? "1" : "0")
        let promptString = (prompt == .fivePercent) ? "0" : "1"
        let binary = "000000" + payload + promptString
        let hex = MKSwiftBleSDKAdopter.getHexByBinary(binary)
        let commandString = "ed010c01" + hex
        configData(withTaskID: .configLowPowerPayload,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Indicator Settings.
    static func bg_configIndicatorSettings(_ settingsProtocol: MKBGSwiftIndicatorSettingsProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let tamper = (settingsProtocol.tamper ? "1" : "0")
        let lowPower = (settingsProtocol.lowPower ? "1" : "0")
        let inBluetoothFix = (settingsProtocol.inBluetoothFix ? "1" : "0")
        let btFixSuccessful = (settingsProtocol.btFixSuccessful ? "1" : "0")
        let failToBTFix = (settingsProtocol.failToBTFix ? "1" : "0")
        let inGPSFix = (settingsProtocol.inGPSFix ? "1" : "0")
        let gpsFixSuccessful = (settingsProtocol.gpsFixSuccessful ? "1" : "0")
        let failToGPSFix = (settingsProtocol.failToGPSFix ? "1" : "0")

        let binaryLow = failToGPSFix + gpsFixSuccessful + inGPSFix
            + failToBTFix + btFixSuccessful + inBluetoothFix + lowPower + tamper

        let inWIFIFix = (settingsProtocol.inWIFIFix ? "1" : "0")
        let wifiFixSuccessful = (settingsProtocol.wifiFixSuccessful ? "1" : "0")
        let failToWIFIFix = (settingsProtocol.failToWIFIFix ? "1" : "0")

        let binaryHigh = "11111" + failToWIFIFix + wifiFixSuccessful + inWIFIFix
        let commandString = "ed010d02"
            + MKSwiftBleSDKAdopter.getHexByBinary(binaryHigh)
            + MKSwiftBleSDKAdopter.getHexByBinary(binaryLow)

        configData(withTaskID: .configIndicatorSettings,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Choice of how to power on using magnets.
    static func bg_configOnOffMethod(_ method: MKBGSwiftOnOffMethod,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        let methodValue = MKBGSwiftSDKDataAdopter.fetchOnOffMethodString(method)
        let commandString = "ed011501" + methodValue
        configData(withTaskID: .configOnOffMethod,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Clear the battery information.
    static func bg_batteryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryReset,
                   data: "ed011600",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Whether to trigger a heartbeat when the device is low on battery.
    static func bg_configLowPowerPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed011a0101" : "ed011a0100")
        configData(withTaskID: .configLowPowerPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// When the power of the device is lower than how much, it is judged as a low power state.
    static func bg_configLowPowerPrompt(_ prompt: MKBGSwiftV2LowPowerPrompt,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let promptValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt.rawValue), byteLen: 1)
        let commandString = "ed011b01" + promptValue
        configData(withTaskID: .configLowPowerPrompt,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Automatically power on after charging.
    static func bg_configAutoPowerOnAfterCharging(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed011d0101" : "ed011d0100")
        configData(withTaskID: .configAutoPowerOnAfterCharging,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// Configure Periodic Mode positioning strategy.
    static func bg_configPeriodicModePositioningStrategy(_ strategy: MKBGSwiftPositioningStrategy,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKBGSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed012001" + strategyString
        configData(withTaskID: .configPeriodicModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Periodic Mode reporting interval.
    /// - Parameter interval: 30S~86400S
    static func bg_configPeriodicModeReportInterval(_ interval: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 30 || interval > 86400 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed012104" + value
        configData(withTaskID: .configPeriodicModeReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Timing Mode positioning strategy.
    static func bg_configTimingModePositioningStrategy(_ strategy: MKBGSwiftPositioningStrategy,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKBGSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed012201" + strategyString
        configData(withTaskID: .configTimingModePositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Timing Mode Reporting Time Point.
    static func bg_configTimingModeReportingTimePoint(_ dataList: [MKBGSwiftTimingModeReportingTimePointProtocol],
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let dataString = MKBGSwiftSDKDataAdopter.fetchTimingModeReportingTimePoint(dataList)
        if dataString.isEmpty {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed0123" + dataString
        configData(withTaskID: .configTimingModeReportingTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Events.
    static func bg_configMotionModeEvents(_ eventsProtocol: MKBGSwiftMotionModeEventsProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let notifyEventOnStartValue = (eventsProtocol.notifyEventOnStart ? "1" : "0")
        let fixOnStartValue = (eventsProtocol.fixOnStart ? "1" : "0")
        let notifyEventInTripValue = (eventsProtocol.notifyEventInTrip ? "1" : "0")
        let fixInTripValue = (eventsProtocol.fixInTrip ? "1" : "0")
        let notifyEventOnEndValue = (eventsProtocol.notifyEventOnEnd ? "1" : "0")
        let fixOnEndValue = (eventsProtocol.fixOnEnd ? "1" : "0")
        let resultValue = "00" + fixOnEndValue + notifyEventOnEndValue + fixInTripValue
            + notifyEventInTripValue + fixOnStartValue + notifyEventOnStartValue
        let cmdValue = MKSwiftBleSDKAdopter.getHexByBinary(resultValue)
        let commandString = "ed012401" + cmdValue
        configData(withTaskID: .configMotionModeEvents,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Number Of Fix On Start.
    /// - Parameter number: 1~255
    static func bg_configMotionModeNumberOfFixOnStart(_ number: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 255 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed012501" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy On Start.
    static func bg_configMotionModePosStrategyOnStart(_ strategy: MKBGSwiftPositioningStrategy,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKBGSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed012601" + strategyString
        configData(withTaskID: .configMotionModePosStrategyOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Report Interval In Trip.
    /// - Parameter interval: 10S~86400S
    static func bg_configMotionModeReportIntervalInTrip(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 86400 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed012704" + value
        configData(withTaskID: .configMotionModeReportIntervalInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy In Trip.
    static func bg_configMotionModePosStrategyInTrip(_ strategy: MKBGSwiftPositioningStrategy,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKBGSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed012801" + strategyString
        configData(withTaskID: .configMotionModePosStrategyInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Trip End Timeout.
    /// - Parameter time: 3~180
    static func bg_configMotionModeTripEndTimeout(_ time: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if time < 3 || time > 180 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed012901" + value
        configData(withTaskID: .configMotionModeTripEndTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Number Of Fix On End.
    /// - Parameter number: 1~255
    static func bg_configMotionModeNumberOfFixOnEnd(_ number: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 255 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed012a01" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Report Interval On End.
    /// - Parameter interval: 10S~300S
    static func bg_configMotionModeReportIntervalOnEnd(_ interval: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 300 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed012b02" + value
        configData(withTaskID: .configMotionModeReportIntervalOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Pos-Strategy On End.
    static func bg_configMotionModePosStrategyOnEnd(_ strategy: MKBGSwiftPositioningStrategy,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKBGSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed012c01" + strategyString
        configData(withTaskID: .configMotionModePosStrategyOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Downlink For Positioning Pos-Strategy.
    static func bg_configDownlinkForPositioningStrategy(_ strategy: MKBGSwiftPositioningStrategy,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let strategyString = MKBGSwiftSDKDataAdopter.fetchPositioningStrategyCommand(strategy)
        let commandString = "ed012d01" + strategyString
        configData(withTaskID: .configDownlinkForPositioningStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 定位参数

    /// Configure the WIFI positioning timeout.
    /// - Parameter interval: 1~5
    static func bg_configWifiPositioningTimeout(_ interval: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 5 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed013001" + value
        configData(withTaskID: .configWifiPositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the number of BSSIDs with successful WIFI positioning.
    /// - Parameter number: 1~5
    static func bg_configWifiNumberOfBSSID(_ number: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 5 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed013101" + value
        configData(withTaskID: .configWifiNumberOfBSSID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the BLE positioning timeout.
    /// - Parameter interval: 1~10
    static func bg_configBLEPositioningTimeout(_ interval: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 10 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed013201" + value
        configData(withTaskID: .configBLEPositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the number of mac address with successful BLE positioning.
    /// - Parameter number: 1~5
    static func bg_configBLENumberOfMac(_ number: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 5 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed013301" + value
        configData(withTaskID: .configBLENumberOfMac,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 蓝牙过滤规则

    /// Configure the logical relationship between the two filter rules.
    static func bg_configBLELogicalRelationship(_ ship: MKBGSwiftBLELogicalRelationship,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (ship == .and ? "ed01340101" : "ed01340100")
        configData(withTaskID: .configBLELogicalRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the switch status of the filter rule.
    static func bg_configBLEFilterStatus(_ type: MKBGSwiftFilterRulesType,
                                         isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let typeString = (type == .classA ? "35" : "3e")
        let state = (isOn ? "01" : "00")
        let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAStatus : .configBLEFilterBStatus)
        let commandString = "ed01" + typeString + "01" + state
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the filter device name of the filter rule.
    static func bg_configBLEFilterDeviceName(_ type: MKBGSwiftFilterRulesType,
                                             rules: MKBGSwiftFilterRules,
                                             deviceName: String,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if rules == .off {
            // 关闭，不需要校验
            let commandString = (type == .classA ? "ed01360100" : "ed013f0100")
            let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterADeviceName : .configBLEFilterBDeviceName)
            configData(withTaskID: taskID,
                       data: commandString,
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        if deviceName.isEmpty || deviceName.count > 29 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for char in deviceName {
            tempString += String(format: "%1lx", char.asciiValue ?? 0)
        }
        let typeString = (type == .classA ? "36" : "3f")
        let rulesString = (rules == .forward ? "01" : "02")
        let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterADeviceName : .configBLEFilterBDeviceName)
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(deviceName.count + 1), byteLen: 1)
        let commandString = "ed01" + typeString + lenString + rulesString + tempString
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the filter mac address of the filter rule.
    static func bg_configBLEFilterDeviceMac(_ type: MKBGSwiftFilterRulesType,
                                            rules: MKBGSwiftFilterRules,
                                            mac: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if rules == .off {
            // 关闭，不需要校验
            let commandString = (type == .classA ? "ed01370100" : "ed01400100")
            let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAMac : .configBLEFilterBMac)
            configData(withTaskID: taskID,
                       data: commandString,
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var mac = mac
        mac = mac.replacingOccurrences(of: ":", with: "")
        mac = mac.replacingOccurrences(of: "-", with: "")
        if mac.isEmpty || mac.count > 12 || !MKSwiftBleSDKAdopter.checkHexCharacter(mac) || mac.count % 2 != 0 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let typeString = (type == .classA ? "37" : "40")
        let rulesString = (rules == .forward ? "01" : "02")
        let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAMac : .configBLEFilterBMac)
        var lenString = String(format: "%1lx", (mac.count / 2) + 1)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed01" + typeString + lenString + rulesString + mac
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the filter major range of the filter rule.
    static func bg_configBLEFilterDeviceMajor(_ type: MKBGSwiftFilterRulesType,
                                              rules: MKBGSwiftFilterRules,
                                              majorMin: Int,
                                              majorMax: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if rules == .off {
            // 关闭，不需要校验
            let commandString = (type == .classA ? "ed01380100" : "ed01410100")
            let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAMajor : .configBLEFilterBMajor)
            configData(withTaskID: taskID,
                       data: commandString,
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        if majorMin < 0 || majorMin > 65535 || majorMax < majorMin || majorMax > 65535 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(majorMin), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(majorMax), byteLen: 2)
        let typeString = (type == .classA ? "38" : "41")
        let rulesString = (rules == .forward ? "01" : "02")
        let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAMajor : .configBLEFilterBMajor)
        let commandString = "ed01" + typeString + "05" + rulesString + minString + maxString
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the filter minor range of the filter rule.
    static func bg_configBLEFilterDeviceMinor(_ type: MKBGSwiftFilterRulesType,
                                              rules: MKBGSwiftFilterRules,
                                              minorMin: Int,
                                              minorMax: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if rules == .off {
            // 关闭，不需要校验
            let commandString = (type == .classA ? "ed01390100" : "ed01420100")
            let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAMinor : .configBLEFilterBMinor)
            configData(withTaskID: taskID,
                       data: commandString,
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        if minorMin < 0 || minorMin > 65535 || minorMax < minorMin || minorMax > 65535 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minorMin), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minorMax), byteLen: 2)
        let typeString = (type == .classA ? "39" : "42")
        let rulesString = (rules == .forward ? "01" : "02")
        let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAMinor : .configBLEFilterBMinor)
        let commandString = "ed01" + typeString + "05" + rulesString + minString + maxString
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the filter raw data of the filter rule.
    static func bg_configBLEFilterDeviceRawData(_ type: MKBGSwiftFilterRulesType,
                                                rules: MKBGSwiftFilterRules,
                                                rawDataList: [MKBGSwiftBLEFilterRawDataProtocol],
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if rules == .off {
            // 关闭，不需要校验
            let commandString = (type == .classA ? "ed013a0100" : "ed01430100")
            let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterARawData : .configBLEFilterBRawData)
            configData(withTaskID: taskID,
                       data: commandString,
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        if rawDataList.isEmpty || rawDataList.count > 5 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        var contentData = ""
        for rawFilter in rawDataList {
            if !MKBGSwiftSDKDataAdopter.isConfirmRawFilterProtocol(rawFilter) {
                failedBlock(MKBGSwiftError.operation("Params error"))
                return
            }
            let minIndex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(rawFilter.minIndex), byteLen: 1)
            let maxIndex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(rawFilter.maxIndex), byteLen: 1)
            let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(rawFilter.rawData.count / 2 + 3), byteLen: 1)
            let conditionString = lenString + rawFilter.dataType + minIndex + maxIndex + rawFilter.rawData
            contentData += conditionString
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(contentData.count / 2 + 1), byteLen: 1)
        let typeString = (type == .classA ? "3a" : "43")
        let rulesString = (rules == .forward ? "01" : "02")
        let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterARawData : .configBLEFilterBRawData)
        let commandString = "ed01" + typeString + lenString + rulesString + contentData
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the filter uuid of the filter rule.
    static func bg_configBLEFilterDeviceUUID(_ type: MKBGSwiftFilterRulesType,
                                             rules: MKBGSwiftFilterRules,
                                             uuid: String,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if rules == .off {
            // 关闭，不需要校验
            let commandString = (type == .classA ? "ed013b0100" : "ed01440100")
            let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAUUID : .configBLEFilterBUUID)
            configData(withTaskID: taskID,
                       data: commandString,
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.count > 32 || uuid.count % 2 != 0 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.count / 2 + 1), byteLen: 1)
        let typeString = (type == .classA ? "3b" : "44")
        let rulesString = (rules == .forward ? "01" : "02")
        let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterAUUID : .configBLEFilterBUUID)
        let commandString = "ed01" + typeString + lenString + rulesString + uuid
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the filter rssi of the filter rule.
    static func bg_configBLEFilterDeviceRSSI(_ type: MKBGSwiftFilterRulesType,
                                             rssi: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if rssi < -127 || rssi > 0 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        let typeString = (type == .classA ? "3c" : "45")
        let taskID: MKBGSwiftTaskOperationID = (type == .classA ? .configBLEFilterARSSI : .configBLEFilterBRSSI)
        let commandString = "ed01" + typeString + "01" + rssiValue
        configData(withTaskID: taskID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - GPS 定位参数

    /// Configure the GPS cold start timeout.
    /// - Parameter time: 3~15
    static func bg_configGpsColdStardTime(_ time: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if time < 3 || time > 15 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed014701" + timeString
        configData(withTaskID: .configGpsColdStardTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS coarse accuracy mask.
    /// - Parameter value: 5~100
    static func bg_configGpsCoarseAccuracyMask(_ value: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if value < 5 || value > 100 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed014801" + valueString
        configData(withTaskID: .configGpsCoarseAccuracyMask,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS fine accuracy target.
    /// - Parameter value: 5~100
    static func bg_configGpsFineAccuracyTarget(_ value: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if value < 5 || value > 100 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed014901" + valueString
        configData(withTaskID: .configGpsFineAccuracyTarget,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS coarse time.
    /// - Parameter time: 1~7620
    static func bg_configGpsCoarseTime(_ time: Int,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        if time < 1 || time > 7620 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 2)
        let commandString = "ed014a02" + timeString
        configData(withTaskID: .configGpsCoarseTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS fine time.
    /// - Parameter time: 0~76200
    static func bg_configGpsFineTime(_ time: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        if time < 0 || time > 76200 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 4)
        let commandString = "ed014b04" + timeString
        configData(withTaskID: .configGpsFineTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS position dilution of precision limit.
    /// - Parameter value: 25~100
    static func bg_configGpsPDOPLimit(_ value: Int,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        if value < 25 || value > 100 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed014c01" + valueString
        configData(withTaskID: .configGpsPDOPLimit,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS fix mode.
    static func bg_configGpsFixMode(_ mode: MKBGSwiftGpsFixMode,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let type = MKBGSwiftSDKDataAdopter.fetchGpsFixModeValue(mode)
        let commandString = "ed014d01" + type
        configData(withTaskID: .configGpsFixMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS mode.
    static func bg_configGpsMode(_ mode: MKBGSwiftGpsMode,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let type = MKBGSwiftSDKDataAdopter.fetchGpsModeValue(mode)
        let commandString = "ed014e01" + type
        configData(withTaskID: .configGpsMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS time budget.
    /// - Parameter time: 0~76200
    static func bg_configGpsTimeBudget(_ time: Int,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        if time < 0 || time > 76200 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 4)
        let commandString = "ed014f04" + timeString
        configData(withTaskID: .configGpsTimeBudget,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS autonomous aiding status.
    static func bg_configGpsAutonomousAidingStatus(_ isOn: Bool,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01500101" : "ed01500100")
        configData(withTaskID: .configGpsAutonomousAidingStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS aiding accuracy.
    /// - Parameter value: 5~1000
    static func bg_configGpsAdingAccuracy(_ value: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if value < 5 || value > 1000 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 2)
        let commandString = "ed015102" + valueString
        configData(withTaskID: .configGpsAdingAccuracy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS aiding time.
    /// - Parameter time: 1~7620
    static func bg_configGpsAidingTime(_ time: Int,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        if time < 1 || time > 7620 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 2)
        let commandString = "ed015202" + timeString
        configData(withTaskID: .configGpsAidingTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS uplink data type.
    static func bg_configGpsExtremeModeStatus(_ extremeMode: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (extremeMode ? "ed01530101" : "ed01530100")
        configData(withTaskID: .configGpsExtremeModeStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the GPS fix mechanism.
    static func bg_configGPSFixMechanism(_ mechanism: MKBGSwiftGPSFixMechanism,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mechanism.rawValue), byteLen: 1)
        let commandString = "ed015401" + value
        configData(withTaskID: .configGPSFixMechanism,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the altitude data report status.
    static func bg_configAltitudeDataReportStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01550101" : "ed01550100")
        configData(withTaskID: .configAltitudeDataReportStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 设备 LoRa 参数配置

    /// Configure the LoRaWAN region.
    static func bg_configRegion(_ region: MKBGSwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed016001" + MKBGSwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN modem.
    static func bg_configModem(_ modem: MKBGSwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed01610101" : "ed01610102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN DevEUI.
    static func bg_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if devEUI.isEmpty || devEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed016308" + devEUI
        configData(withTaskID: .configDEVEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN AppEUI.
    static func bg_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appEUI.isEmpty || appEUI.count != 16 || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed016408" + appEUI
        configData(withTaskID: .configAPPEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN AppKey.
    static func bg_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if appKey.isEmpty || appKey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed016510" + appKey
        configData(withTaskID: .configAPPKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN DevAddr.
    static func bg_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if devAddr.isEmpty || devAddr.count != 8 || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed016604" + devAddr
        configData(withTaskID: .configDEVADDR,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN AppSkey.
    static func bg_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if appSkey.isEmpty || appSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed016710" + appSkey
        configData(withTaskID: .configAPPSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN NwkSkey.
    static func bg_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if nwkSkey.isEmpty || nwkSkey.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed016810" + nwkSkey
        configData(withTaskID: .configNWKSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN message type.
    static func bg_configMessageType(_ messageType: MKBGSwiftLoRaWANMessageType,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (messageType == .unconfirmMessage) ? "ed01690100" : "ed01690101"
        configData(withTaskID: .configMessageType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN CH value.
    /// - Parameters:
    ///   - chlValue: 0~95
    ///   - chhValue: chlValue~95
    static func bg_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        let commandString = "ed016a02" + lowValue + highValue
        configData(withTaskID: .configCHValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN DR value.
    /// - Parameter drValue: 0~15
    static func bg_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 15 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        let commandString = "ed016b01" + value
        configData(withTaskID: .configDRValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN uplink strategy.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - twice: twice
    ///   - DRL: 0~15
    ///   - DRH: DRL~15
    static func bg_configUplinkStrategy(_ isOn: Bool,
                                        twice: Bool,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if DRL < 0 || DRL > 15 || DRH < DRL || DRH > 15 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let commandString = "ed016c04" + (isOn ? "01" : "00") + (twice ? "02" : "01") + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the duty cycle status.
    static func bg_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed016d0101" : "ed016d0100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the devtime command sync interval.
    /// - Parameter interval: 0~255
    static func bg_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed016e01" + value
        configData(withTaskID: .configTimeSyncInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the LoRaWAN reconnect interval.
    /// - Parameter interval: 0~30
    static func bg_configReconnectInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 30 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed016f01" + value
        configData(withTaskID: .configReconnectInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 蓝牙参数配置

    /// Configure the Beacon mode status.
    static func bg_configBeaconModeStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01700101" : "ed01700100")
        configData(withTaskID: .configBeaconModeStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the Beacon advertising interval.
    /// - Parameter interval: 1~100
    static func bg_configBeaconAdvInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed017101" + value
        configData(withTaskID: .configBeaconAdvInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the BLE connectable status.
    static func bg_configDeviceConnectable(_ connectable: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (connectable ? "ed01720101" : "ed01720100")
        configData(withTaskID: .configDeviceConnectable,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the BLE broadcast timeout in config mode.
    /// - Parameter time: 1~60
    static func bg_configDeviceBroadcastTimeout(_ time: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if time < 1 || time > 60 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed017301" + value
        configData(withTaskID: .configDeviceBroadcastTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the iBeacon proximity UUID.
    static func bg_configBeaconProximityUUID(_ uuid: String,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if uuid.isEmpty || uuid.count != 32 || !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let commandString = "ed017410" + uuid
        configData(withTaskID: .configBeaconProximityUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the iBeacon major.
    /// - Parameter major: 0~65535
    static func bg_configMajor(_ major: Int,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        if major < 0 || major > 65535 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(major), byteLen: 2)
        let commandString = "ed017502" + value
        configData(withTaskID: .configBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the iBeacon minor.
    /// - Parameter minor: 0~65535
    static func bg_configMinor(_ minor: Int,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        if minor < 0 || minor > 65535 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minor), byteLen: 2)
        let commandString = "ed017602" + value
        configData(withTaskID: .configBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the measured power (RSSI@1m).
    /// - Parameter measuredPower: -127~0
    static func bg_configMeasuredPower(_ measuredPower: Int,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        if measuredPower > 0 || measuredPower < -127 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let power = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(measuredPower)
        let commandString = "ed017701" + power
        configData(withTaskID: .configMeasuredPower,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the BLE tx power.
    static func bg_configTxPower(_ txPower: MKBGSwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let value = MKBGSwiftSDKDataAdopter.fetchTxPower(txPower)
        let commandString = "ed017801" + value
        configData(withTaskID: .configTxPower,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the BLE broadcast name.
    /// - Parameter deviceName: at most 13 characters
    static func bg_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.count > 13 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        var tempString = ""
        for char in deviceName {
            tempString += String(format: "%1lx", char.asciiValue ?? 0)
        }
        var lenString = String(format: "%1lx", deviceName.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed0179" + lenString + tempString
        configData(withTaskID: .configDeviceName,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the Scanning Type/PHY.
    static func bg_configScanningPHYType(_ mode: MKBGSwiftPHYMode,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let type = MKBGSwiftSDKDataAdopter.fetchPHYTypeString(mode)
        let commandString = "ed017a01" + type
        configData(withTaskID: .configScanningPHYType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 辅助功能参数配置

    /// Configure the three-axis wakeup conditions.
    /// - Parameters:
    ///   - threshold: 1~20
    ///   - duration: 1~10
    static func bg_configThreeAxisWakeupConditions(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 1 || threshold > 20 || duration < 1 || duration > 10 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed018002" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisWakeupConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the three-axis motion parameters.
    /// - Parameters:
    ///   - threshold: 10~250
    ///   - duration: 1~50
    static func bg_configThreeAxisMotionParameters(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 250 || duration < 1 || duration > 50 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed018102" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisMotionParameters,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the vibration detection status.
    static func bg_configVibrationDetectionStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01820101" : "ed01820100")
        configData(withTaskID: .configVibrationDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the vibration thresholds.
    /// - Parameter threshold: 10~255
    static func bg_configVibrationThresholds(_ threshold: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 255 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed018301" + thresholdString
        configData(withTaskID: .configVibrationThresholds,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the vibration detection report interval.
    /// - Parameter interval: 3~255
    static func bg_configVibrationDetectionReportInterval(_ interval: Int,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 3 || interval > 255 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed018401" + intervalString
        configData(withTaskID: .configVibrationDetectionReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the vibration timeout.
    /// - Parameter interval: 1~20
    static func bg_configVibrationTimeout(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 20 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed018501" + intervalString
        configData(withTaskID: .configVibrationTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the man down detection status.
    static func bg_configManDownDetectionStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01860101" : "ed01860100")
        configData(withTaskID: .configManDownDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the idle detection timeout.
    /// - Parameter interval: 1~8760
    static func bg_configIdleDetectionTimeout(_ interval: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 8760 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed018702" + intervalString
        configData(withTaskID: .configIdleDetectionTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the tamper alarm status.
    static func bg_configTamperAlarm(_ isOn: Bool,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01880101" : "ed01880100")
        configData(withTaskID: .configTamperAlarmStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the active state count status.
    static func bg_configActiveStateCountStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01890101" : "ed01890100")
        configData(withTaskID: .configActiveStateCountStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the active state timeout.
    /// - Parameter interval: 1~86400
    static func bg_configActiveStateTimeout(_ interval: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 86400 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let intervalString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed018a04" + intervalString
        configData(withTaskID: .configActiveStateTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reset the idle state.
    static func bg_configIdleStutasReset(sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .configIdleStutasReset,
                   data: "ed018b00",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 存储数据协议

    /// Read the data stored by the device every day.
    /// - Parameter days: 1~65535
    static func bg_readNumberOfDaysStoredData(_ days: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if days < 1 || days > 65535 {
            failedBlock(MKBGSwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(days), byteLen: 2)
        let commandString = "ed01a002" + value
        configData(withTaskID: .readNumberOfDaysStoredData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Clear all data stored in the device.
    static func bg_clearAllDatas(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .clearAllDatas,
                   data: "ed01a100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Pause/resume data transmission of local data.
    /// - Parameter pause: true:pause, false:resume
    static func bg_pauseSendLocalData(_ pause: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (pause ? "ed01a20100" : "ed01a20101")
        configData(withTaskID: .pauseSendLocalData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }
}

// MARK: - Private method

private extension MKBGSwiftInterface {

    /// 下发写指令并处理设备返回结果
    static func configData(withTaskID taskID: MKBGSwiftTaskOperationID,
                           data: String,
                           sucBlock: (() -> Void)?,
                           failedBlock: @escaping (Error) -> Void) {
        let characteristic = MKBGSwiftCentralManager.shared.peripheral()?.bg_custom
        MKBGSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: characteristic,
                                                         commandData: data,
                                                         successBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            let successValue = result?["success"]
            var success = false
            if let flag = successValue as? Bool {
                success = flag
            } else if let flag = successValue as? NSNumber {
                success = flag.boolValue
            } else if let flag = successValue as? String {
                success = (flag == "1" || flag == "01" || flag.lowercased() == "true")
            }
            if !success {
                failedBlock(MKBGSwiftError.operation("Set params error"))
                return
            }
            sucBlock?()
        }, failureBlock: failedBlock)
    }
}

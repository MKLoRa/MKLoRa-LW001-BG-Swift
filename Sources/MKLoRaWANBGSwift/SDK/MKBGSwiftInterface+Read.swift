//
//  MKBGSwiftInterface+Read.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - 读接口（对应 OC `MKBGInterface` 的读取方法）

public extension MKBGSwiftInterface {

    /// Read the battery level of the device.(%)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBatteryPower(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        MKBGSwiftCentralManager.shared.addReadTaskWithTaskID(.readBatteryPower,
                                                                characteristic: MKBGSwiftCentralManager.shared.peripheral()?.bg_batteryPower,
                                                                successBlock: { sucBlock($0) },
                                                                failureBlock: failedBlock)
    }

    /// Read product model
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readDeviceModel(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKBGSwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                                characteristic: MKBGSwiftCentralManager.shared.peripheral()?.bg_deviceModel,
                                                                successBlock: { sucBlock($0) },
                                                                failureBlock: failedBlock)
    }

    /// Read device firmware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readFirmware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKBGSwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                                characteristic: MKBGSwiftCentralManager.shared.peripheral()?.bg_firmware,
                                                                successBlock: { sucBlock($0) },
                                                                failureBlock: failedBlock)
    }

    /// Read device hardware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readHardware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKBGSwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                                characteristic: MKBGSwiftCentralManager.shared.peripheral()?.bg_hardware,
                                                                successBlock: { sucBlock($0) },
                                                                failureBlock: failedBlock)
    }

    /// Read device software information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readSoftware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKBGSwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                                characteristic: MKBGSwiftCentralManager.shared.peripheral()?.bg_sofeware,
                                                                successBlock: { sucBlock($0) },
                                                                failureBlock: failedBlock)
    }

    /// Read device manufacturer information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readManufacturer(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        MKBGSwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                                characteristic: MKBGSwiftCentralManager.shared.peripheral()?.bg_manufacturer,
                                                                successBlock: { sucBlock($0) },
                                                                failureBlock: failedBlock)
    }

    /// Read the current time zone to the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readTimeZone(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeZone,
                 cmdFlag: "04",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the connection password of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readPassword(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPassword,
                 cmdFlag: "05",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readWorkMode(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWorkMode,
                 cmdFlag: "06",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readRepoweredDefaultMode(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readRepoweredDefaultMode,
                 cmdFlag: "07",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the heartbeat packet interval of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readDeviceHeartbeatInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceHeartbeatInterval,
                 cmdFlag: "08",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Off By Magnet Status.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readOffByMagnetStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOffByMagnetStatus,
                 cmdFlag: "09",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Shutdown Payload Status.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readShutdownPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShutdownPayloadStatus,
                 cmdFlag: "0a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Whether to enable positioning when the device fails to connect to the Lorawan network.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readOfflineFixStatus(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOfflineFixStatus,
                 cmdFlag: "0b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read low battery related parameters.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLowPowerParams(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerParams,
                 cmdFlag: "0c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Indicator Settings.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readIndicatorSettings(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIndicatorSettings,
                 cmdFlag: "0d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the current temperature of the chip.(Unit:℃)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readTemperatureOfChip(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTemperatureOfChip,
                 cmdFlag: "0e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the current system time zone time.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readCurrentSystemTimeZoneTime(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readCurrentSystemTimeZoneTime,
                 cmdFlag: "0f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read battery level.(Unit:mV)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBatteryLevel(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryLevel,
                 cmdFlag: "11",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the mac address of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMacAddress(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMacAddress,
                 cmdFlag: "12",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the PCBA Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readPCBAStatus(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPCBAStatus,
                 cmdFlag: "13",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Selftest Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readSelftestStatus(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSelftestStatus,
                 cmdFlag: "14",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// ON/Off Method.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readOnOffMethod(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOnOffMethod,
                 cmdFlag: "15",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryInformation,
                 cmdFlag: "17",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLastCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLastCycleBatteryInformation,
                 cmdFlag: "18",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readAllCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAllCycleBatteryInformation,
                 cmdFlag: "19",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLowPowerPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadStatus,
                 cmdFlag: "1a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLowPowerPrompt(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPrompt,
                 cmdFlag: "1b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readAutoPowerOnAfterCharging(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAutoPowerOnAfterCharging,
                 cmdFlag: "1d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readPeriodicModePositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModePositioningStrategy,
                 cmdFlag: "20",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Periodic Mode reporting interval.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readPeriodicModeReportInterval(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModeReportInterval,
                 cmdFlag: "21",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readTimingModePositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModePositioningStrategy,
                 cmdFlag: "22",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readTimingModeReportingTimePoint(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModeReportingTimePoint,
                 cmdFlag: "23",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Events.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModeEvents(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEvents,
                 cmdFlag: "24",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On Start.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModeNumberOfFixOnStart(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnStart,
                 cmdFlag: "25",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModePosStrategyOnStart(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyOnStart,
                 cmdFlag: "26",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval In Trip.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModeReportIntervalInTrip(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalInTrip,
                 cmdFlag: "27",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModePosStrategyInTrip(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyInTrip,
                 cmdFlag: "28",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Trip End Timeout.(Unit:10s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModeTripEndTimeout(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeTripEndTimeout,
                 cmdFlag: "29",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On End.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModeNumberOfFixOnEnd(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnEnd,
                 cmdFlag: "2a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval On End.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModeReportIntervalOnEnd(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalOnEnd,
                 cmdFlag: "2b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMotionModePosStrategyOnEnd(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModePosStrategyOnEnd,
                 cmdFlag: "2c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readDownlinkForPositioningStrategy(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDownlinkForPositioningStrategy,
                 cmdFlag: "2d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the WIFI positioning timeout.The current value multiplied by 2 is the actual time (unit: s).
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readWifiPositioningTimeout(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWifiPositioningTimeout,
                 cmdFlag: "30",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the number of BSSIDs with successful WIFI positioning.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readWifiNumberOfBSSID(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readWifiNumberOfBSSID,
                 cmdFlag: "31",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the BLE positioning timeout.(unit : s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEPositioningTimeout(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBLEPositioningTimeout,
                 cmdFlag: "32",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the number of mac address with successful BLE positioning.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLENumberOfMac(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBLENumberOfMac,
                 cmdFlag: "33",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the logical relationship between the two sets of filtering rules, the two sets of rules can be OR and and.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLELogicalRelationship(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBLELogicalRelationship,
                 cmdFlag: "34",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS cold start time.(Unit:Min)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsColdStardTime(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsColdStardTime,
                 cmdFlag: "47",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS coarse positioning accuracy.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsCoarseAccuracyMask(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsCoarseAccuracyMask,
                 cmdFlag: "48",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS precise positioning accuracy.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsFineAccuracyTarget(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsFineAccuracyTarget,
                 cmdFlag: "49",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS coarse positioning timeout time.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsCoarseTime(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsCoarseTime,
                 cmdFlag: "4a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS precise positioning timeout time.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsFineTime(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsFineTime,
                 cmdFlag: "4b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS PDOP Limit.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsPDOPLimit(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsPDOPLimit,
                 cmdFlag: "4c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS Fix Mode.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsFixMode(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsFixMode,
                 cmdFlag: "4d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS Mode.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsMode(sucBlock: @escaping (Any) -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsMode,
                 cmdFlag: "4e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS Time Budget.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsTimeBudget(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsTimeBudget,
                 cmdFlag: "4f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS Autonomous Aiding Switch Status.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsAutonomousAidingStatus(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsAutonomousAidingStatus,
                 cmdFlag: "50",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS Ading Accuracy.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsAdingAccuracy(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsAdingAccuracy,
                 cmdFlag: "51",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS Aiding Timeout.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsAidingTime(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsAidingTime,
                 cmdFlag: "52",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS Extreme mode Switch Status.When Extrme Mode is on, the reported GPS data  will be shortened to achieve the maximum transmission distance.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGpsExtremeModeStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsExtremeModeStatus,
                 cmdFlag: "53",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read GPS Fix Mechanism.(V2.0.16 Or later)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readGPSFixMechanism(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGPSFixMechanism,
                 cmdFlag: "54",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Altitude Data Report.(V2.0.16 Or later)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readAltitudeDataReportStatus(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAltitudeDataReportStatus,
                 cmdFlag: "55",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanRegion(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanRegion,
                 cmdFlag: "60",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanModem(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanModem,
                 cmdFlag: "61",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanNetworkStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkStatus,
                 cmdFlag: "62",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanDEVEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVEUI,
                 cmdFlag: "63",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanAPPEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPEUI,
                 cmdFlag: "64",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanAPPKEY(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPKEY,
                 cmdFlag: "65",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanDEVADDR(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVADDR,
                 cmdFlag: "66",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanAPPSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPSKEY,
                 cmdFlag: "67",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanNWKSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNWKSKEY,
                 cmdFlag: "68",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanMessageType(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanMessageType,
                 cmdFlag: "69",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanCH(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanCH,
                 cmdFlag: "6a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanDR(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDR,
                 cmdFlag: "6b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanUplinkStrategy(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanUplinkStrategy,
                 cmdFlag: "6c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan duty cycle status.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanDutyCycleStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDutyCycleStatus,
                 cmdFlag: "6d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan devtime command synchronization interval.(Hour)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanTimeSyncInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDevTimeSyncInterval,
                 cmdFlag: "6e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read LoRaWAN timing reconnection Interval.(Day)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readLorawanReconnectInterval(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanReconnectInterval,
                 cmdFlag: "6f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read whether the device has the Beacon broadcast function turned on.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBeaconModeStatus(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconModeStatus,
                 cmdFlag: "70",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read beacon broadcast time interval.(Unit:100ms)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBeaconAdvInterval(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconAdvInterval,
                 cmdFlag: "71",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Bluetooth connection status of the device.When the device is set to be unconnectable, 3min is allowed to connect after the beacon mode is turned on.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readDeviceConnectable(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceConnectable,
                 cmdFlag: "72",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast timeout time in Bluetooth configuration mode.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readDeviceBroadcastTimeout(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceBroadcastTimeout,
                 cmdFlag: "73",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the UUID of iBeacon.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBeaconProximityUUID(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconProximityUUID,
                 cmdFlag: "74",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the major of iBeacon.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBeaconMajor(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconMajor,
                 cmdFlag: "75",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the minor of iBeacon.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBeaconMinor(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconMinor,
                 cmdFlag: "76",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the measured power(RSSI@1M) of device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readMeasuredPower(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMeasuredPower,
                 cmdFlag: "77",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the txPower of device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readTxPower(sucBlock: @escaping (Any) -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTxPower,
                 cmdFlag: "78",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast name of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readDeviceName(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceName,
                 cmdFlag: "79",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Scanning Type/PHY.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readScanningPHYType(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readScanningPHYType,
                 cmdFlag: "7a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readThreeAxisWakeupConditions(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisWakeupConditions,
                 cmdFlag: "80",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readThreeAxisMotionParameters(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisMotionParameters,
                 cmdFlag: "81",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the state of the vibration detection switch.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readVibrationDetectionStatus(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readVibrationDetectionStatus,
                 cmdFlag: "82",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// 
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readVibrationThresholds(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readVibrationThresholds,
                 cmdFlag: "83",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the report interval of the vibration detection.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readVibrationDetectionReportInterval(sucBlock: @escaping (Any) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readVibrationDetectionReportInterval,
                 cmdFlag: "84",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Vibration Timeout.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readVibrationTimeout(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readVibrationTimeout,
                 cmdFlag: "85",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read  Man Down Detection.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readManDownDetection(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readManDownDetection,
                 cmdFlag: "86",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Idle Detection Timeout.(Unit:h)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readIdleDetectionTimeout(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIdleDetectionTimeout,
                 cmdFlag: "87",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the alarm switch status to prevent the device from being disassembled.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readTamperAlarmStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTamperAlarmStatus,
                 cmdFlag: "88",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Active State Count.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readActiveStateCountStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readActiveStateCountStatus,
                 cmdFlag: "89",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Active State Timeout.(Unit:s)
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readActiveStateTimeout(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readActiveStateTimeout,
                 cmdFlag: "8a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 蓝牙过滤规则（带 A/B 类型）

    /// Read the switch status of the BLE filter.
    /// - Parameters:
    ///   - type: A/B
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEFilterStatus(_ type: MKBGSwiftFilterRulesType,
                                       sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        var cmd = "35"
        var taskID = MKBGSwiftTaskOperationID.readBLEFilterAStatus
        if type == .classB {
            cmd = "3e"
            taskID = .readBLEFilterBStatus
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter broadcast name of the BLE filter.
    /// - Parameters:
    ///   - type: A/B
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEFilterDeviceName(_ type: MKBGSwiftFilterRulesType,
                                           sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        var cmd = "36"
        var taskID = MKBGSwiftTaskOperationID.readBLEFilterADeviceName
        if type == .classB {
            cmd = "3f"
            taskID = .readBLEFilterBDeviceName
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter mac address of the BLE filter.
    /// - Parameters:
    ///   - type: A/B
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEFilterDeviceMac(_ type: MKBGSwiftFilterRulesType,
                                          sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        var cmd = "37"
        var taskID = MKBGSwiftTaskOperationID.readBLEFilterADeviceMac
        if type == .classB {
            cmd = "40"
            taskID = .readBLEFilterBDeviceMac
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter major range of the BLE filter.
    /// - Parameters:
    ///   - type: A/B
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEFilterDeviceMajor(_ type: MKBGSwiftFilterRulesType,
                                            sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        var cmd = "38"
        var taskID = MKBGSwiftTaskOperationID.readBLEFilterAMajor
        if type == .classB {
            cmd = "41"
            taskID = .readBLEFilterBMajor
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter minor range of the BLE filter.
    /// - Parameters:
    ///   - type: A/B
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEFilterDeviceMinor(_ type: MKBGSwiftFilterRulesType,
                                            sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        var cmd = "39"
        var taskID = MKBGSwiftTaskOperationID.readBLEFilterAMinor
        if type == .classB {
            cmd = "42"
            taskID = .readBLEFilterBMinor
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter raw data of the BLE filter.
    /// - Parameters:
    ///   - type: A/B
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEFilterDeviceRawData(_ type: MKBGSwiftFilterRulesType,
                                              sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        var cmd = "3a"
        var taskID = MKBGSwiftTaskOperationID.readBLEFilterARawData
        if type == .classB {
            cmd = "43"
            taskID = .readBLEFilterBRawData
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter UUID of the BLE filter.
    /// - Parameters:
    ///   - type: A/B
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEFilterDeviceUUID(_ type: MKBGSwiftFilterRulesType,
                                           sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        var cmd = "3b"
        var taskID = MKBGSwiftTaskOperationID.readBLEFilterAUUID
        if type == .classB {
            cmd = "44"
            taskID = .readBLEFilterBUUID
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter rssi of the BLE filter.
    /// - Parameters:
    ///   - type: A/B
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func bg_readBLEFilterDeviceRSSI(_ type: MKBGSwiftFilterRulesType,
                                           sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        var cmd = "3c"
        var taskID = MKBGSwiftTaskOperationID.readBLEFilterARssi
        if type == .classB {
            cmd = "45"
            taskID = .readBLEFilterBRssi
        }
        readData(withTaskID: taskID,
                 cmdFlag: cmd,
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }
}

// MARK: - Private method

extension MKBGSwiftInterface {

    /// 通过自定义特征下发读命令：`ed00 + cmdFlag + 00`
    private static func readData(withTaskID taskID: MKBGSwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKBGSwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKBGSwiftCentralManager.shared.peripheral()?.bg_custom,
                                                         commandData: commandString,
                                                         successBlock: { sucBlock($0) },
                                                         failureBlock: failedBlock)
    }
}

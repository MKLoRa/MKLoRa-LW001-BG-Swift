//
//  MKBGSwiftDefines.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_bg_peripheralConnectStateChangedNotification =
        Notification.Name("mk_bg_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_bg_centralManagerStateChangedNotification =
        Notification.Name("mk_bg_centralManagerStateChangedNotification")

    /// 设备断开连接的类型通知
    ///
    /// After connecting the device, if no password is entered within one minute, it returns 0x01.
    /// After successful password change, it returns 0x02, the device has no data communication
    /// for three consecutive minutes, it returns 0x03, and the shutdown protocol is sent to make
    /// the device shut down and return 0x04.
    static let mk_bg_deviceDisconnectTypeNotification =
        Notification.Name("mk_bg_deviceDisconnectTypeNotification")
}

// MARK: - 枚举

/// 设备连接状态（对应 OC `mk_bg_centralConnectStatus`）
public enum MKBGSwiftCentralConnectStatus: Int, Sendable {
    /// 未知状态
    case unknow = 0
    /// 正在连接
    case connecting
    /// 连接成功
    case connected
    /// 连接失败
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_bg_centralManagerStatus`）
public enum MKBGSwiftCentralManagerStatus: Int, Sendable {
    /// 不可用
    case unable = 0
    /// 可用状态
    case enable
}

/// 过滤规则类型（对应 OC `mk_bg_filterRulesType`）
public enum MKBGSwiftFilterRulesType: Int, Sendable {
    case classA = 0
    case classB
}

/// 设备工作模式（对应 OC `mk_bg_deviceMode`）
public enum MKBGSwiftDeviceMode: Int, Sendable {
    /// Off mode
    case offMode = 0
    /// Standby mode
    case standbyMode
    /// Periodic mode
    case periodicMode
    /// Timing mode
    case timingMode
    /// Motion Mode
    case motionMode
}

/// 设备上电后默认模式（对应 OC `mk_bg_repoweredDefaultMode`）
public enum MKBGSwiftRepoweredDefaultMode: Int, Sendable {
    /// Off mode
    case offMode = 0
    /// Revert To Last Mode
    case revertToLastMode
}

/// 低电百分比（对应 OC `mk_bg_lowPowerPrompt`）
public enum MKBGSwiftLowPowerPrompt: Int, Sendable {
    case fivePercent = 0
    case tenPercent
}

/// 低电百分比 V2（对应 OC `mk_bg_v2LowPowerPrompt`）
public enum MKBGSwiftV2LowPowerPrompt: Int, Sendable {
    case tenPercent = 0
    case twentyPercent
    case thirtyPercent
    case fortyPercent
    case fiftyPercent
    case sixtyPercent
}

/// 定位策略（对应 OC `mk_bg_positioningStrategy`）
public enum MKBGSwiftPositioningStrategy: Int, Sendable {
    case wifi = 0
    case ble
    case gps
    case wifiAndGps
    case bleAndGps
    case wifiAndBle
    case wifiAndBleAndGps
}

/// 两种蓝牙过滤规则之间的关系（对应 OC `mk_bg_BLELogicalRelationship`）
public enum MKBGSwiftBLELogicalRelationship: Int, Sendable {
    case `or` = 0
    case `and`
}

/// 过滤规则（对应 OC `mk_bg_filterRules`）
public enum MKBGSwiftFilterRules: Int, Sendable {
    case off = 0
    /// Filter data forward
    case forward
    /// Filter data in reverse
    case reverse
}

/// GPS 搜星模式（对应 OC `mk_bg_gpsFixMode`）
public enum MKBGSwiftGpsFixMode: Int, Sendable {
    case twoD = 0
    case threeD
    case auto
}

/// GPS 模式（对应 OC `mk_bg_gpsMode`）
public enum MKBGSwiftGpsMode: Int, Sendable {
    case portable = 0
    case stationary
    case pedestrian
    case automotive
    case atSea
    case airborneLessThan1g
    case airborneLessThan2g
    case airborneLessThan4g
    case wrist
    case bike
}

/// LoRaWAN 频段（对应 OC `mk_bg_loraWanRegion`）
public enum MKBGSwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case cn470
    case cn779
    case eu433
    case eu868
    case kr920
    case in865
    case us915
    case ru864
}

/// LoRaWAN 入网方式（对应 OC `mk_bg_loraWanModem`）
public enum MKBGSwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN 消息类型（对应 OC `mk_bg_loraWanMessageType`）
public enum MKBGSwiftLoRaWANMessageType: Int, Sendable {
    /// Non-acknowledgement frame.
    case unconfirmMessage = 0
    /// Confirm the frame.
    case confirmMessage
}

/// 蓝牙发射功率（对应 OC `mk_bg_txPower`）
public enum MKBGSwiftTxPower: Int, Sendable {
    /// -40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 2dBm
    case two2dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
    /// 5dBm
    case five5dBm
    /// 6dBm
    case six6dBm
    /// 7dBm
    case seven7dBm
    /// 8dBm
    case eight8dBm
}

/// 蓝牙扫描 PHY 模式（对应 OC `mk_bg_PHYMode`）
public enum MKBGSwiftPHYMode: Int, Sendable {
    /// 1M PHY (BLE 4.x)
    case ble4 = 0
    /// 1M PHY (BLE 5)
    case ble5
    /// 1M PHY (BLE 4.x + BLE 5)
    case ble4AndBle5
    /// Coded PHY(BLE 5)
    case codedBle5
}

/// 磁簧开关机方式（对应 OC `mk_bg_OnOffMethod`）
public enum MKBGSwiftOnOffMethod: Int, Sendable {
    case multipleApproaches = 0
    case continuousApproach
}

/// GPS 定位结束机制（对应 OC `mk_bg_GPSFixMechanism`）
public enum MKBGSwiftGPSFixMechanism: Int, Sendable {
    case timePriority = 0
    case accuracyPriority
}

// MARK: - 协议

/// BLE 过滤原始数据（对应 OC `mk_bg_BLEFilterRawDataProtocol`）
public protocol MKBGSwiftBLEFilterRawDataProtocol: AnyObject {
    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the
    /// International Bluetooth Organization, 1 byte of hexadecimal data
    var dataType: String { get set }
    /// Data location to start filtering.0~62
    var minIndex: Int { get set }
    /// Data location to end filtering.minIndex~62
    var maxIndex: Int { get set }
    /// The currently filtered content. The data length should be maxIndex-minIndex, if maxIndex=0&&minIndex=0,
    /// the item length is not checked whether it meets the requirements.MAX length:29 Bytes
    var rawData: String { get set }
}

/// 定时模式上报时间点（对应 OC `mk_bg_timingModeReportingTimePointProtocol`）
public protocol MKBGSwiftTimingModeReportingTimePointProtocol: AnyObject {
    /// 0~23
    var hour: Int { get set }
    /// 0:00   1:15   2:30   3:45
    var minuteGear: Int { get set }
}

/// 运动模式事件（对应 OC `mk_bg_motionModeEventsProtocol`）
public protocol MKBGSwiftMotionModeEventsProtocol: AnyObject {
    var notifyEventOnStart: Bool { get set }
    var fixOnStart: Bool { get set }
    var notifyEventInTrip: Bool { get set }
    var fixInTrip: Bool { get set }
    var notifyEventOnEnd: Bool { get set }
    var fixOnEnd: Bool { get set }
}

/// 指示灯开关状态（对应 OC `mk_bg_indicatorSettingsProtocol`）
public protocol MKBGSwiftIndicatorSettingsProtocol: AnyObject {
    var tamper: Bool { get set }
    var lowPower: Bool { get set }
    var inBluetoothFix: Bool { get set }
    var btFixSuccessful: Bool { get set }
    var failToBTFix: Bool { get set }
    var inGPSFix: Bool { get set }
    var gpsFixSuccessful: Bool { get set }
    var failToGPSFix: Bool { get set }
    var inWIFIFix: Bool { get set }
    var wifiFixSuccessful: Bool { get set }
    var failToWIFIFix: Bool { get set }
}

// MARK: - Delegate

/// 扫描代理（对应 OC `mk_bg_centralManagerScanDelegate`）
public protocol MKBGSwiftCentralManagerScanDelegate: AnyObject {

    /// 扫描到新设备
    ///
    /// ```
    /// [
    ///   "rssi": -55,
    ///   "peripheral": CBPeripheral,
    ///   "deviceName": "LW001-BG",
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "deviceType": "00",
    ///   "txPower": -4,            // dBm
    ///   "moved": false,
    ///   "idle": false,
    ///   "disassembled": false,
    ///   "lowBattery": false,
    ///   "workState": "0",
    ///   "voltage": "3.333",       // V
    ///   "connectable": true
    /// ]
    /// ```
    func mk_bg_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKBGSwiftCentralManagerScanDelegate {

    /// 开始扫描
    func mk_bg_startScan() {}

    /// 停止扫描
    func mk_bg_stopScan() {}
}

/// 设备存储数据代理（对应 OC `mk_bg_storageDataDelegate`）
public protocol MKBGSwiftStorageDataDelegate: AnyObject {
    func mk_bg_receiveStorageData(_ content: String)
}

/// 日志代理（对应 OC `mk_bg_centralManagerLogDelegate`）
public protocol MKBGSwiftCentralManagerLogDelegate: AnyObject {
    func mk_bg_receiveLog(_ deviceLog: String)
}

// MARK: - 错误构造

public enum MKBGSwiftError {

    /// 中心管理器错误（domain: com.moko.BGCentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.BGCentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务超时错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}

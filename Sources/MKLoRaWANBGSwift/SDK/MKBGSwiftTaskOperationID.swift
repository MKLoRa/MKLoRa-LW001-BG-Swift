//
//  MKBGSwiftTaskOperationID.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation

/// 通信任务 ID（对应 OC `mk_bg_taskOperationID`）
public enum MKBGSwiftTaskOperationID: Int, CaseIterable, Sendable {
    /// mk_bg_defaultTaskOperationID
    case `default` = 0

    // MARK: - Read
    /// 电池电量
    case readBatteryPower = 1
    /// 读取产品型号
    case readDeviceModel = 2
    /// 读取固件版本
    case readFirmware = 3
    /// 读取硬件类型
    case readHardware = 4
    /// 读取软件版本
    case readSoftware = 5
    /// 读取厂商信息
    case readManufacturer = 6
    /// 读取产品类型
    case readDeviceType = 7

    // MARK: - 密码特征
    /// 连接设备时候发送密码
    case connectPassword = 8

    // MARK: - 设备系统应用信息读取
    /// 读取时区
    case readTimeZone = 9
    /// 读取密码
    case readPassword = 10
    /// 读取设备工作模式
    case readWorkMode = 11
    /// 读取设备上电后模式
    case readRepoweredDefaultMode = 12
    /// 读取设备心跳间隔
    case readDeviceHeartbeatInterval = 13
    /// 读取磁簧开关关机功能
    case readOffByMagnetStatus = 14
    /// 读取关机信息上报
    case readShutdownPayloadStatus = 15
    /// 读取设备离线定位状态
    case readOfflineFixStatus = 16
    /// 读取低电参数
    case readLowPowerParams = 17
    /// 读取指示灯功能
    case readIndicatorSettings = 18
    /// 读取芯片温度
    case readTemperatureOfChip = 19
    /// 读取当前系统时区时间
    case readCurrentSystemTimeZoneTime = 20
    /// 读取电池电量
    case readBatteryLevel = 21
    /// 读取设备Mac地址
    case readMacAddress = 22
    /// 读取产测标志
    case readPCBAStatus = 23
    /// 读取自检故障
    case readSelftestStatus = 24
    /// 读取磁簧开关机方式
    case readOnOffMethod = 25
    /// 读取电池电量消耗
    case readBatteryInformation = 26
    /// 读取上一周期电池电量消耗
    case readLastCycleBatteryInformation = 27
    /// 读取所有周期电池电量消耗
    case readAllCycleBatteryInformation = 28
    /// 读取低电触发心跳开关状态
    case readLowPowerPayloadStatus = 29
    /// 读取低电百分比
    case readLowPowerPrompt = 30
    /// 读取充电自动开机功能
    case readAutoPowerOnAfterCharging = 31

    // MARK: - 模式相关参数
    /// 读取定期模式定位策略
    case readPeriodicModePositioningStrategy = 32
    /// 读取定期模式上报间隔
    case readPeriodicModeReportInterval = 33
    /// 读取定时模式定位策略
    case readTimingModePositioningStrategy = 34
    /// 读取定时模式时间点
    case readTimingModeReportingTimePoint = 35
    /// 读取运动模式事件
    case readMotionModeEvents = 36
    /// 读取运动开始定位上报次数
    case readMotionModeNumberOfFixOnStart = 37
    /// 读取运动开始定位策略
    case readMotionModePosStrategyOnStart = 38
    /// 读取运动中定位间隔
    case readMotionModeReportIntervalInTrip = 39
    /// 读取运动中定位策略
    case readMotionModePosStrategyInTrip = 40
    /// 读取运动结束判断时间
    case readMotionModeTripEndTimeout = 41
    /// 读取运动结束定位次数
    case readMotionModeNumberOfFixOnEnd = 42
    /// 读取运动结束定位间隔
    case readMotionModeReportIntervalOnEnd = 43
    /// 读取运动结束定位策略
    case readMotionModePosStrategyOnEnd = 44
    /// 读取下行请求定位策略
    case readDownlinkForPositioningStrategy = 45

    // MARK: - 定位参数
    /// 读取WIFI定位超时时间
    case readWifiPositioningTimeout = 46
    /// 读取WIFI定位成功BSSID数量
    case readWifiNumberOfBSSID = 47
    /// 读取BLE定位超时时间
    case readBLEPositioningTimeout = 48
    /// 读取蓝牙定位成功MAC数量
    case readBLENumberOfMac = 49

    // MARK: - 蓝牙过滤规则
    /// 读取两种蓝牙过滤规则关系
    case readBLELogicalRelationship = 50
    /// 读取蓝牙过滤规则1的开关状态
    case readBLEFilterAStatus = 51
    /// 读取蓝牙过滤规则1的过滤设备名字
    case readBLEFilterADeviceName = 52
    /// 读取蓝牙过滤规则1的过滤设备MAC地址
    case readBLEFilterADeviceMac = 53
    /// 读取蓝牙过滤规则1的过滤major范围
    case readBLEFilterAMajor = 54
    /// 读取蓝牙过滤规则1的过滤minor范围
    case readBLEFilterAMinor = 55
    /// 读取蓝牙过滤规则1的过滤原始数据信息
    case readBLEFilterARawData = 56
    /// 读取蓝牙过滤规则1的过滤UUID信息
    case readBLEFilterAUUID = 57
    /// 读取蓝牙过滤规则1的过滤rssi
    case readBLEFilterARssi = 58
    /// 读取蓝牙过滤规则2的开关状态
    case readBLEFilterBStatus = 59
    /// 读取蓝牙过滤规则2的过滤设备名字
    case readBLEFilterBDeviceName = 60
    /// 读取蓝牙过滤规则2的过滤设备MAC地址
    case readBLEFilterBDeviceMac = 61
    /// 读取蓝牙过滤规则2的过滤major范围
    case readBLEFilterBMajor = 62
    /// 读取蓝牙过滤规则2的过滤minor范围
    case readBLEFilterBMinor = 63
    /// 读取蓝牙过滤规则2的过滤原始数据信息
    case readBLEFilterBRawData = 64
    /// 读取蓝牙过滤规则2的过滤UUID信息
    case readBLEFilterBUUID = 65
    /// 读取蓝牙过滤规则2的过滤rssi
    case readBLEFilterBRssi = 66

    // MARK: - GPS定位参数读取
    /// 读取GPS冷启动超时时间
    case readGpsColdStardTime = 67
    /// 读取GPS粗定位精度
    case readGpsCoarseAccuracyMask = 68
    /// 读取GPS精确定位精度
    case readGpsFineAccuracyTarget = 69
    /// 读取GPS粗定位超时时间
    case readGpsCoarseTime = 70
    /// 读取GPS精确定位超时时间
    case readGpsFineTime = 71
    /// 读取GPS位置精度因子
    case readGpsPDOPLimit = 72
    /// 读取GPS搜星模式
    case readGpsFixMode = 73
    /// 读取GPS模式
    case readGpsMode = 74
    /// 读取GPS定位预算
    case readGpsTimeBudget = 75
    /// 读取GPS辅助定位状态
    case readGpsAutonomousAidingStatus = 76
    /// 读取GPS辅助定位精度
    case readGpsAdingAccuracy = 77
    /// 读取GPS辅助定位超时时间
    case readGpsAidingTime = 78
    /// 读取GPS上传数据类型
    case readGpsExtremeModeStatus = 79
    /// 读取GPS定位结束机制
    case readGPSFixMechanism = 80
    /// 读取上报海拔高度开关
    case readAltitudeDataReportStatus = 81

    // MARK: - 设备LoRa参数读取
    /// 读取LoRaWAN频段
    case readLorawanRegion = 82
    /// 读取LoRaWAN入网类型
    case readLorawanModem = 83
    /// 读取LoRaWAN网络状态
    case readLorawanNetworkStatus = 84
    /// 读取LoRaWAN DEVEUI
    case readLorawanDEVEUI = 85
    /// 读取LoRaWAN APPEUI
    case readLorawanAPPEUI = 86
    /// 读取LoRaWAN APPKEY
    case readLorawanAPPKEY = 87
    /// 读取LoRaWAN DEVADDR
    case readLorawanDEVADDR = 88
    /// 读取LoRaWAN APPSKEY
    case readLorawanAPPSKEY = 89
    /// 读取LoRaWAN NWKSKEY
    case readLorawanNWKSKEY = 90
    /// 读取上行数据类型
    case readLorawanMessageType = 91
    /// 读取LoRaWAN CH
    case readLorawanCH = 92
    /// 读取LoRaWAN DR
    case readLorawanDR = 93
    /// 读取LoRaWAN数据发送策略
    case readLorawanUplinkStrategy = 94
    /// 读取dutycyle
    case readLorawanDutyCycleStatus = 95
    /// 读取devtime指令同步间隔
    case readLorawanDevTimeSyncInterval = 96
    /// 读取定时重连时间
    case readLorawanReconnectInterval = 97

    // MARK: - 读取蓝牙配置参数
    /// 读取Beacon开关使能状态
    case readBeaconModeStatus = 98
    /// 读取Beacon广播间隔
    case readBeaconAdvInterval = 99
    /// 读取蓝牙可连接状态
    case readDeviceConnectable = 100
    /// 读取蓝牙配置模式下广播超时时间
    case readDeviceBroadcastTimeout = 101
    /// 读取UUID
    case readBeaconProximityUUID = 102
    /// 读取Major
    case readBeaconMajor = 103
    /// 读取Minor
    case readBeaconMinor = 104
    /// 读取Measured Power (RSSI@1m)
    case readMeasuredPower = 105
    /// 读取蓝牙TX power
    case readTxPower = 106
    /// 读取广播名称
    case readDeviceName = 107
    /// 读取蓝牙扫描phy选择
    case readScanningPHYType = 108

    // MARK: - 辅助功能参数读取
    /// 读取三轴唤醒条件
    case readThreeAxisWakeupConditions = 109
    /// 读取运动检测判断
    case readThreeAxisMotionParameters = 110
    /// 读取震动检测使能
    case readVibrationDetectionStatus = 111
    /// 读取震动检测阈值
    case readVibrationThresholds = 112
    /// 读取震动上发间隔
    case readVibrationDetectionReportInterval = 113
    /// 读取震动次数判断间隔
    case readVibrationTimeout = 114
    /// 读取闲置功能使能
    case readManDownDetection = 115
    /// 读取闲置超时时间
    case readIdleDetectionTimeout = 116
    /// 读取防拆报警使能
    case readTamperAlarmStatus = 117
    /// 读取活动记录使能
    case readActiveStateCountStatus = 118
    /// 读取活动判定间隔
    case readActiveStateTimeout = 119

    // MARK: - 设备系统应用信息配置
    /// 重启设备
    case restartDevice = 120
    /// 恢复出厂设置
    case factoryReset = 121
    /// 同步设备时间
    case configDeviceTime = 122
    /// 同步时区
    case configTimeZone = 123
    /// 配置密码
    case configPassword = 124
    /// 配置工作模式
    case configWorkMode = 125
    /// 配置设备上电后模式
    case configRepoweredDefaultMode = 126
    /// 配置设备心跳间隔
    case configHeartbeatInterval = 127
    /// 配置磁簧开关关机功能
    case configOffByMagnetStatus = 128
    /// 配置关机信息上报
    case configShutdownPayloadStatus = 129
    /// 配置离线定位功能
    case configOfflineFixStatus = 130
    /// 配置低电参数
    case configLowPowerPayload = 131
    /// 配置指示灯功能
    case configIndicatorSettings = 132
    /// 配置磁簧开关机方式
    case configOnOffMethod = 133
    /// 清除电池电量数据
    case batteryReset = 134
    /// 配置低电触发心跳开关状态
    case configLowPowerPayloadStatus = 135
    /// 配置低电百分比
    case configLowPowerPrompt = 136
    /// 配置充电自动开机功能
    case configAutoPowerOnAfterCharging = 137

    // MARK: - 配置模式相关参数
    /// 配置定期模式定位策略
    case configPeriodicModePositioningStrategy = 138
    /// 配置定期模式上报间隔
    case configPeriodicModeReportInterval = 139
    /// 配置定时模式定位策略
    case configTimingModePositioningStrategy = 140
    /// 配置定时模式时间点
    case configTimingModeReportingTimePoint = 141
    /// 配置运动模式事件
    case configMotionModeEvents = 142
    /// 配置运动开始定位上报次数
    case configMotionModeNumberOfFixOnStart = 143
    /// 配置运动开始定位策略
    case configMotionModePosStrategyOnStart = 144
    /// 配置运动中定位间隔
    case configMotionModeReportIntervalInTrip = 145
    /// 配置运动中定位策略
    case configMotionModePosStrategyInTrip = 146
    /// 配置运动结束判断时间
    case configMotionModeTripEndTimeout = 147
    /// 配置运动结束定位次数
    case configMotionModeNumberOfFixOnEnd = 148
    /// 配置运动结束定位间隔
    case configMotionModeReportIntervalOnEnd = 149
    /// 配置运动结束定位策略
    case configMotionModePosStrategyOnEnd = 150
    /// 配置下行请求定位策略
    case configDownlinkForPositioningStrategy = 151

    // MARK: - 配置定位参数
    /// 配置WIFI定位超时时间
    case configWifiPositioningTimeout = 152
    /// 配置WIFI定位成功BSSID数量
    case configWifiNumberOfBSSID = 153
    /// 配置WIFI定位超时时间
    case configBLEPositioningTimeout = 154
    /// 配置蓝牙定位成功MAC数量
    case configBLENumberOfMac = 155

    // MARK: - 配置蓝牙过滤规则
    /// 配置蓝牙过滤规则开关逻辑
    case configBLELogicalRelationship = 156
    /// 配置过滤规则1的开关状态
    case configBLEFilterAStatus = 157
    /// 配置过滤规则1的广播名称
    case configBLEFilterADeviceName = 158
    /// 配置过滤规则1的MAC地址
    case configBLEFilterAMac = 159
    /// 配置过滤规则1的MAJOR范围
    case configBLEFilterAMajor = 160
    /// 配置过滤规则1的MINOR范围
    case configBLEFilterAMinor = 161
    /// 配置过滤规则1的raw data
    case configBLEFilterARawData = 162
    /// 配置过滤规则1的UUID
    case configBLEFilterAUUID = 163
    /// 配置过滤规则1的RSSI
    case configBLEFilterARSSI = 164
    /// 配置过滤规则2的开关状态
    case configBLEFilterBStatus = 165
    /// 配置过滤规则2的广播名称
    case configBLEFilterBDeviceName = 166
    /// 配置过滤规则2的MAC地址
    case configBLEFilterBMac = 167
    /// 配置过滤规则2的MAJOR范围
    case configBLEFilterBMajor = 168
    /// 配置过滤规则2的MINOR范围
    case configBLEFilterBMinor = 169
    /// 配置过滤规则2的raw data
    case configBLEFilterBRawData = 170
    /// 配置过滤规则2的UUID
    case configBLEFilterBUUID = 171
    /// 配置过滤规则2的RSSI
    case configBLEFilterBRSSI = 172

    // MARK: - GPS定位参数设置
    /// 配置GPS冷启动超时时间
    case configGpsColdStardTime = 173
    /// 配置GPS粗定位精度
    case configGpsCoarseAccuracyMask = 174
    /// 配置GPS精确定位精度
    case configGpsFineAccuracyTarget = 175
    /// 配置GPS粗定位超时时间
    case configGpsCoarseTime = 176
    /// 配置GPS精确定位超时时间
    case configGpsFineTime = 177
    /// 配置GPS位置精度因子
    case configGpsPDOPLimit = 178
    /// 配置GPS搜星模式
    case configGpsFixMode = 179
    /// 配置GPS模式
    case configGpsMode = 180
    /// 配置GPS定位预算
    case configGpsTimeBudget = 181
    /// 配置GPS辅助定位状态
    case configGpsAutonomousAidingStatus = 182
    /// 配置GPS辅助定位精度
    case configGpsAdingAccuracy = 183
    /// 配置GPS辅助定位超时时间
    case configGpsAidingTime = 184
    /// 配置GPS上传数据类型
    case configGpsExtremeModeStatus = 185
    /// 配置GPS定位结束机制
    case configGPSFixMechanism = 186
    /// 配置上报海拔高度开关
    case configAltitudeDataReportStatus = 187

    // MARK: - 设备LoRa参数配置
    /// 配置LoRaWAN的region
    case configRegion = 188
    /// 配置LoRaWAN的入网类型
    case configModem = 189
    /// 配置LoRaWAN的devEUI
    case configDEVEUI = 190
    /// 配置LoRaWAN的appEUI
    case configAPPEUI = 191
    /// 配置LoRaWAN的appKey
    case configAPPKEY = 192
    /// 配置LoRaWAN的DevAddr
    case configDEVADDR = 193
    /// 配置LoRaWAN的APPSKEY
    case configAPPSKEY = 194
    /// 配置LoRaWAN的NwkSKey
    case configNWKSKEY = 195
    /// 配置LoRaWAN的message type
    case configMessageType = 196
    /// 配置LoRaWAN的CH值
    case configCHValue = 197
    /// 配置LoRaWAN的DR值
    case configDRValue = 198
    /// 配置LoRaWAN数据发送策略
    case configUplinkStrategy = 199
    /// 配置LoRaWAN的duty cycle
    case configDutyCycleStatus = 200
    /// 配置LoRaWAN的同步指令间隔
    case configTimeSyncInterval = 201
    /// 配置LoRaWAN定时重连时间
    case configReconnectInterval = 202

    // MARK: - 配置蓝牙参数
    /// 配置Beacon开关状态
    case configBeaconModeStatus = 203
    /// 配置Beacon广播间隔
    case configBeaconAdvInterval = 204
    /// 配置蓝牙可连接状态
    case configDeviceConnectable = 205
    /// 配置蓝牙配置模式下广播超时时间
    case configDeviceBroadcastTimeout = 206
    /// 配置UUID
    case configBeaconProximityUUID = 207
    /// 配置Beacon的Major
    case configBeaconMajor = 208
    /// 配置Beacon的Minor
    case configBeaconMinor = 209
    /// 配置Measured Power (RSSI@1m)
    case configMeasuredPower = 210
    /// 配置蓝牙TX power
    case configTxPower = 211
    /// 配置广播名称
    case configDeviceName = 212
    /// 配置Scanning Type/PHY
    case configScanningPHYType = 213

    // MARK: - 辅助功能参数设置
    /// 配置三轴唤醒条件
    case configThreeAxisWakeupConditions = 214
    /// 配置运动检测判断
    case configThreeAxisMotionParameters = 215
    /// 配置震动检测使能
    case configVibrationDetectionStatus = 216
    /// 配置震动检测阈值
    case configVibrationThresholds = 217
    /// 配置震动上发间隔
    case configVibrationDetectionReportInterval = 218
    /// 配置震动次数判断间隔
    case configVibrationTimeout = 219
    /// 配置闲置功能使能
    case configManDownDetectionStatus = 220
    /// 配置闲置超时时间
    case configIdleDetectionTimeout = 221
    /// 配置防拆报警使能
    case configTamperAlarmStatus = 222
    /// 配置活动记录使能
    case configActiveStateCountStatus = 223
    /// 配置活动判定间隔
    case configActiveStateTimeout = 224
    /// 配置闲置清除
    case configIdleStutasReset = 225

    // MARK: - 存储数据协议
    /// 读取多少天本地存储的数据
    case readNumberOfDaysStoredData = 226
    /// 清除存储的所有数据
    case clearAllDatas = 227
    /// 暂停/恢复数据传输
    case pauseSendLocalData = 228
}

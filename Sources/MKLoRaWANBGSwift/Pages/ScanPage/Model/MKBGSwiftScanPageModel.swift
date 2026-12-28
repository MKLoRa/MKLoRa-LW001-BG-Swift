//
//  MKBGSwiftScanPageModel.swift
//  MKLoRaWANBGSwift
//

import UIKit
@preconcurrency import CoreBluetooth

import MKBaseSwiftModule

/// 扫描页设备模型（对应 OC `MKBGScanPageModel`）
public class MKBGSwiftScanPageModel {

    /// 设备类型    00: V1版本    20:V2非充电版   21:V2充电版
    public var deviceType: String = ""

    public var peripheral: CBPeripheral?

    /// Current rssi of the device
    public var rssi: Int = 0

    /// Device name
    public var deviceName: String = ""

    public var macAddress: String = ""

    public var voltage: String = ""

    /// cell上面显示的时间
    public var scanTime: String = ""

    /// 上一次扫描到的时间
    public var lastScanDate: String = ""

    /// 当前 model 所在的 row
    public var index: Int = 0

    /// 设备可连接状态
    public var connectable: Bool = false

    public var txPower: NSNumber = 0

    /// 上一条lora payload到当前广播时刻这个时间段内是否有移动（比如0表示未移动，1表示有移动）。
    public var moved: Bool = false

    /// 闲置状态：指示产品是否处于闲置
    public var idle: Bool = false

    /// 产品物理防拆开关的状态，指示设备此时是否被拆卸。
    public var disassembled: Bool = false

    /// 低电状态：如果此时产品电压低于设定的低电电压值，则认为产品处于低电状态
    public var lowBattery: Bool = false

    /// 工作模式:0(待机)，1(定期)，2(定时)，3(运动)。
    public var workState: Bool = false

    public init() {}

    /// 对齐 OC `mk_modelWithJSON:`
    public class func model(withJSON json: [String: Any]) -> MKBGSwiftScanPageModel {
        let model = MKBGSwiftScanPageModel()
        model.peripheral = json["peripheral"] as? CBPeripheral
        model.deviceType = MKBGSwiftPageValue.string(json["deviceType"])
        model.rssi = MKBGSwiftPageValue.int(json["rssi"])
        model.deviceName = MKBGSwiftPageValue.string(json["deviceName"])
        model.macAddress = MKBGSwiftPageValue.string(json["macAddress"])
        model.voltage = MKBGSwiftPageValue.string(json["voltage"])
        model.connectable = MKBGSwiftPageValue.bool(json["connectable"])
        model.txPower = (json["txPower"] as? NSNumber) ?? 0
        model.moved = MKBGSwiftPageValue.bool(json["moved"])
        model.idle = MKBGSwiftPageValue.bool(json["idle"])
        model.disassembled = MKBGSwiftPageValue.bool(json["disassembled"])
        model.lowBattery = MKBGSwiftPageValue.bool(json["lowBattery"])
        model.workState = MKBGSwiftPageValue.bool(json["workState"])
        return model
    }
}

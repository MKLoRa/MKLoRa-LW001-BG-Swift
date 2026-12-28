//
//  MKBGSwiftCentralManager+BLE.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - MKSwiftBleScanProtocol
extension MKBGSwiftCentralManager {

    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        let serviceDataDesc = advertisementData.serviceData?.map {
            "\($0.key.uuidString)=\(MKSwiftBleSDKAdopter.hexStringFromData($0.value))"
        } ?? []
        let manufacturer = advertisementData.manufacturerData.map { MKSwiftBleSDKAdopter.hexStringFromData($0) } ?? ""
        print("[BGSwift] 收到广播 rssi=\(advertisementData.rssi) name=\(advertisementData.localName ?? "") serviceData=\(serviceDataDesc) manufacturer=\(manufacturer)")
        logToLocal("收到广播 name=\(advertisementData.localName ?? "") serviceData=\(serviceDataDesc)")
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            let dataModel = self.parseModel(with: advertisementData, peripheral: peripheral)
            guard !dataModel.isEmpty else {
                return
            }
            DispatchQueue.main.async {
                self.delegate?.mk_bg_receiveDevice(dataModel)
            }
        }
    }

    public func centralManagerStartScan() {
        logToLocal("开始扫描")
        delegate?.mk_bg_startScan()
    }

    public func centralManagerStopScan() {
        logToLocal("停止扫描")
        delegate?.mk_bg_stopScan()
    }

    private func parseModel(with advertisementData: MKBleAdvInfo,
                            peripheral: CBPeripheral) -> [String: Any] {
        guard advertisementData.rssi.intValue != 127 else {
            print("[BGSwift] 丢弃:rssi=127")
            return [:]
        }
        guard let serviceData = advertisementData.serviceData?[CBUUID(string: "AA02")] else {
            print("[BGSwift] 丢弃:没有 AA02 的 serviceData")
            return [:]
        }
        guard serviceData.count == 11 else {
            print("[BGSwift] 丢弃:AA02 长度=\(serviceData.count)（OC 要求 11）")
            return [:]
        }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(serviceData)
        let hex = content as NSString

        let deviceType = hex.substring(with: NSRange(location: 0, length: 2))
        print("[BGSwift] AA02=\(content) deviceType=\(deviceType) needCharging=\(needCharging)")
        if !needCharging && deviceType == "21" {
            print("[BGSwift] 丢弃:充电版设备(21) 且 needCharging=false")
            return [:]
        }

        let txPower = MKSwiftBleSDKAdopter.signedHexTurnToInt(hex.substring(with: NSRange(location: 2, length: 2)))

        let binaryHex = MKSwiftBleSDKAdopter.binaryByhex(hex.substring(with: NSRange(location: 4, length: 2))) as NSString
        let moved = binaryHex.substring(with: NSRange(location: 2, length: 1)) == "1"
        let idle = binaryHex.substring(with: NSRange(location: 3, length: 1)) == "1"
        let disassembled = binaryHex.substring(with: NSRange(location: 4, length: 1)) == "1"
        let lowBattery = binaryHex.substring(with: NSRange(location: 5, length: 1)) == "1"
        let workStateString = binaryHex.substring(with: NSRange(location: 6, length: 2))
        var workState = "0"
        if workStateString == "01" {
            workState = "1"
        } else if workStateString == "10" {
            workState = "2"
        } else if workStateString == "11" {
            workState = "3"
        }

        let voltage = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                   range: NSRange(location: 6, length: 4))

        let tempMac = hex.substring(with: NSRange(location: 10, length: 12)).uppercased() as NSString
        let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                tempMac.substring(with: NSRange(location: 0, length: 2)),
                                tempMac.substring(with: NSRange(location: 2, length: 2)),
                                tempMac.substring(with: NSRange(location: 4, length: 2)),
                                tempMac.substring(with: NSRange(location: 6, length: 2)),
                                tempMac.substring(with: NSRange(location: 8, length: 2)),
                                tempMac.substring(with: NSRange(location: 10, length: 2)))

        logToLocal("扫描到设备:" + content)

        var model: [String: Any] = [
            "rssi": advertisementData.rssi,
            "peripheral": peripheral,
            "deviceName": advertisementData.localName ?? "",
            "macAddress": macAddress,
            "deviceType": deviceType,
            "txPower": txPower,
            "moved": moved,
            "idle": idle,
            "disassembled": disassembled,
            "lowBattery": lowBattery,
            "workState": workState,
            "voltage": voltage,
        ]
        if let connectable = advertisementData.isConnectable {
            model["connectable"] = connectable
        }
        return model
    }
}

// MARK: - MKSwiftBleCentralManagerStateProtocol
extension MKBGSwiftCentralManager {

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        print("[BGSwift] 蓝牙中心改变:\(state)")
        logToLocal("蓝牙中心改变:\(state == .enable ? 1 : 0)")
        NotificationCenter.default.post(name: .mk_bg_centralManagerStateChangedNotification, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // 连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknow
        case .connecting:
            connectStatus = .connecting
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .disconnect:
            connectStatus = .disconnect
        case .connected:
            break
        }
        logToLocal("连接状态发生改变:\(connectStatus.rawValue)")
        NotificationCenter.default.post(name: .mk_bg_peripheralConnectStateChangedNotification, object: nil)
    }
}

// MARK: - 数据收发回调
extension MKBGSwiftCentralManager {

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        if characteristic.uuid != CBUUID(string: "AA05") {
            // 非日志
            saveToLogData(MKSwiftBleSDKAdopter.hexStringFromData(value), appToDevice: false)
        }
        if characteristic.uuid == CBUUID(string: "AA01") {
            // 引起设备断开连接的类型
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            NotificationCenter.default.post(name: .mk_bg_deviceDisconnectTypeNotification,
                                            object: nil,
                                            userInfo: ["type": (content as NSString).substring(with: NSRange(location: 8, length: 2))])
            return
        }
        if characteristic.uuid == CBUUID(string: "AA03") {
            // 设备存储的数据
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            guard !content.isEmpty else { return }
            dataDelegate?.mk_bg_receiveStorageData(content)
            return
        }
        if characteristic.uuid == CBUUID(string: "AA05") {
            // 日志
            guard let content = String(data: value, encoding: .utf8), !content.isEmpty else { return }
            saveToLogData(content, appToDevice: false)
            logDelegate?.mk_bg_receiveLog(content)
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("发送数据出错")
        }
    }
}

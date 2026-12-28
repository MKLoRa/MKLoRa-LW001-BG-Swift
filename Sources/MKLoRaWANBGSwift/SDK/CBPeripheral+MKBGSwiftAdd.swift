//
//  CBPeripheral+MKBGSwiftAdd.swift
//  MKLoRaWANBGSwiftSDK
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var bg_batteryPowerKey: UInt8 = 0
private var bg_manufacturerKey: UInt8 = 0
private var bg_deviceModelKey: UInt8 = 0
private var bg_hardwareKey: UInt8 = 0
private var bg_softwareKey: UInt8 = 0
private var bg_firmwareKey: UInt8 = 0

private var bg_passwordKey: UInt8 = 0
private var bg_disconnectTypeKey: UInt8 = 0
private var bg_customKey: UInt8 = 0
private var bg_storageDataKey: UInt8 = 0
private var bg_logDataKey: UInt8 = 0

private var bg_passwordNotifySuccessKey: UInt8 = 0
private var bg_disconnectTypeNotifySuccessKey: UInt8 = 0
private var bg_customNotifySuccessKey: UInt8 = 0
private var bg_storageDataNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral 特征管理

public extension CBPeripheral {

    // MARK: - 特征读取

    /// 电池电量
    var bg_batteryPower: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_batteryPowerKey) as? CBCharacteristic
    }

    /// 厂商信息
    var bg_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_manufacturerKey) as? CBCharacteristic
    }

    /// 产品型号
    var bg_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_deviceModelKey) as? CBCharacteristic
    }

    /// 硬件版本
    var bg_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_hardwareKey) as? CBCharacteristic
    }

    /// 软件版本（OC 拼写为 bg_sofeware，此处保持一致）
    var bg_sofeware: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_softwareKey) as? CBCharacteristic
    }

    /// 固件版本
    var bg_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_firmwareKey) as? CBCharacteristic
    }

    /// 密码特征（W/N）
    var bg_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_passwordKey) as? CBCharacteristic
    }

    /// 设备断开连接类型（N）
    var bg_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_disconnectTypeKey) as? CBCharacteristic
    }

    /// 自定义数据（W/N）
    var bg_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_customKey) as? CBCharacteristic
    }

    /// 设备存储数据（N）
    var bg_storageData: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_storageDataKey) as? CBCharacteristic
    }

    /// 日志特征（N）
    var bg_logData: CBCharacteristic? {
        objc_getAssociatedObject(self, &bg_logDataKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func bg_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180F") {
            // 电池电量
            for characteristic in characteristicList where characteristic.uuid == CBUUID(string: "2A19") {
                objc_setAssociatedObject(self, &bg_batteryPowerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                break
            }
            return
        }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &bg_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &bg_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &bg_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &bg_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &bg_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &bg_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &bg_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &bg_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA03"):
                    objc_setAssociatedObject(self, &bg_storageDataKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA05"):
                    objc_setAssociatedObject(self, &bg_logDataKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
    }

    /// 监听通知成功的回调
    func bg_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &bg_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &bg_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA02"):
            objc_setAssociatedObject(self, &bg_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA03"):
            objc_setAssociatedObject(self, &bg_storageDataNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func bg_connectSuccess() -> Bool {
        let customSuccess = (objc_getAssociatedObject(self, &bg_customNotifySuccessKey) as? Bool) ?? false
        let passwordSuccess = (objc_getAssociatedObject(self, &bg_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &bg_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        let storageDataSuccess = (objc_getAssociatedObject(self, &bg_storageDataNotifySuccessKey) as? Bool) ?? false
        guard customSuccess, passwordSuccess, disconnectTypeSuccess, storageDataSuccess else {
            return false
        }
        guard bg_batteryPower != nil,
              bg_manufacturer != nil,
              bg_deviceModel != nil,
              bg_hardware != nil,
              bg_sofeware != nil,
              bg_firmware != nil else {
            return false
        }
        guard bg_password != nil,
              bg_disconnectType != nil,
              bg_custom != nil,
              bg_storageData != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func bg_setNil() {
        objc_setAssociatedObject(self, &bg_batteryPowerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &bg_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_storageDataKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_logDataKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &bg_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bg_storageDataNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}

//
//  MKBGSwiftUpdateModel.swift
//  MKLoRaWANBGSwift
//

import Foundation
import CoreBluetooth

import MKLoRaSwiftCommonModule

/// OTA 升级页数据模型（对应 OC `MKBGUpdateModel`）
public class MKBGSwiftUpdateModel: NSObject, MKLoRaSwiftUpdatePageProtocol {

    // MARK: - MKLoRaSwiftUpdatePageProtocol

    public func mk_lora_update_useDFUWapper() -> Bool {
        false
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKBGSwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        "mk_bg_startDfuProcessNotification"
    }

    public func mk_lora_update_centralManagerDealloc() {
        MKBGSwiftCentralManager.sharedDealloc()
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKBGSwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_bg_centralDeallocNotification, object: nil)
    }
}

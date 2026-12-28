//
//  MKBGSwiftDownlinkModel.swift
//  MKLoRaWANBGSwift
//

import Foundation

import MKLoRaSwiftCommonModule

public class MKBGSwiftDownlinkModel: NSObject, MKLoRaSwiftDownlinkPageProtocol {

    public var positioningStrategy: Int = 0

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKBGSwiftInterface.bg_readDownlinkForPositioningStrategy(sucBlock: { returnData in
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.positioningStrategy = self.getPositioningStrategy(MKBGSwiftPageValue.int(result?["strategy"]))
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        MKBGSwiftInterface.bg_configDownlinkForPositioningStrategy(MKBGSwiftPositioningStrategy(rawValue: positioningStrategy) ?? .wifi, sucBlock: {
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    private func getPositioningStrategy(_ deviceValue: Int) -> Int {
        if deviceValue == 1 {
            return 0
        }
        if deviceValue == 2 {
            return 1
        }
        if deviceValue == 3 {
            return 5
        }
        if deviceValue == 4 {
            return 2
        }
        if deviceValue == 5 {
            return 3
        }
        if deviceValue == 6 {
            return 4
        }
        if deviceValue == 7 {
            return 6
        }
        return 0
    }
}

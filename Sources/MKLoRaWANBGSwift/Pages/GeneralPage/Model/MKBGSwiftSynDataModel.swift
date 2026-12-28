//
//  MKBGSwiftSynDataModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

public class MKBGSwiftSynDataModel: NSObject, MKLoRaSwiftSynDataPageProtocol, MKBGSwiftStorageDataDelegate {

    private var receiveHandler: ((String) -> Void)?

    private lazy var formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "YYYY/MM/dd hh:mm:ss"
        return formatter
    }()

    // MARK: - 设备通信

    public func readNumberOfDaysStoredData(days: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (NSError) -> Void) {
        MKBGSwiftInterface.bg_readNumberOfDaysStoredData(days, sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func pauseSendLocalData(_ pause: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKBGSwiftInterface.bg_pauseSendLocalData(pause, sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func clearAllDatas(sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        MKBGSwiftInterface.bg_clearAllDatas(sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func startReceiveStorageData(handler: @escaping (String) -> Void) {
        receiveHandler = handler
        _ = MKBGSwiftCentralManager.shared.notifyStorageData(true)
        MKBGSwiftCentralManager.shared.dataDelegate = self
    }

    public func stopReceiveStorageData() {
        _ = MKBGSwiftCentralManager.shared.notifyStorageData(false)
    }

    public func keepAlive() {
        MKBGSwiftInterface.bg_readThreeAxisWakeupConditions(sucBlock: { _ in
        }, failedBlock: { _ in
        })
    }

    // MARK: - 数据解析

    public func parseSynDataSummary(_ content: String) -> [String: Any] {
        let number = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 8, length: 2))
        let totalSum = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 10, length: 4))
        return [
            "dataNumber": number,
            "totalSum": MKValid.safeString(totalSum),
        ]
    }

    public func parseSynDataContent(_ content: String) -> [[String: Any]] {
        guard content.count > 10 else { return [] }
        let contentString = String(content[content.index(content.startIndex, offsetBy: 10)...])

        var index = 0
        var dataList: [[String: Any]] = []
        let date = formatter.string(from: Date())
        for _ in 0 ..< contentString.count {
            if index >= contentString.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(contentString, range: NSRange(location: index, length: 2))
            index += 2
            if contentString.count < (index + subLen * 2) {
                break
            }
            let subContent = (contentString as NSString).substring(with: NSRange(location: index, length: subLen * 2))
            index += subLen * 2
            let dic: [String: Any] = [
                "date": date,
                "rawData": subContent,
            ]
            dataList.append(dic)
        }
        return dataList
    }

    // MARK: - 页面配置

    public var synDataPageTitle: String {
        "Local Data Sync"
    }

    public var synDataPageExportFileName: String {
        "LoRaWAN-BG Data.txt"
    }

    public var synDataPageDaysKey: String {
        "bg_readRecordDataDayNumKey"
    }

    public var synDataPageTotalSumKey: String {
        ""
    }

    public var synDataPageShowMacAddress: Bool {
        false
    }

    public var synDataPageShowRSSI: Bool {
        false
    }

    public var synDataPageShowDeviceType: Bool {
        false
    }

    public var synDataPageExportDetail: Bool {
        false
    }

    public var synDataPagePauseOnBack: Bool {
        false
    }

    public func synDataPageIcon(type: MKLoRaSwiftSynDataPageIconType) -> UIImage? {
        switch type {
        case .syncEnable:
            return MKBGSwiftResource.icon(name: "bg_sync_enableIcon")
        case .syncDisable:
            return MKBGSwiftResource.icon(name: "bg_sync_disableIcon")
        case .deleteEnable:
            return MKBGSwiftResource.icon(name: "bg_delete_enableIcon")
        case .deleteDisable:
            return MKBGSwiftResource.icon(name: "bg_delete_disableIcon")
        case .exportEnable:
            return MKBGSwiftResource.icon(name: "bg_export_enableIcon")
        case .exportDisable:
            return MKBGSwiftResource.icon(name: "bg_export_disableIcon")
        }
    }

    // MARK: - MKBGSwiftStorageDataDelegate

    public func mk_bg_receiveStorageData(_ content: String) {
        receiveHandler?(content)
    }
}

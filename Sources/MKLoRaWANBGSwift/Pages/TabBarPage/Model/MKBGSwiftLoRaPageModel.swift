//
//  MKBGSwiftLoRaPageModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// LoRa 页数据模型（对应 OC `MKBGLoRaPageModel`）
public class MKBGSwiftLoRaPageModel: NSObject, MKLoRaSwiftPageProtocol {

    public var modem: String = ""

    public var region: String = ""

    public var classType: String = ""

    /// 网络连接状态
    public var networkStatus: String = ""

    private let readQueue = DispatchQueue(label: "LoRaQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlock(with: "Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlock(with: "Read Region Error", block: failedBlock)
                return
            }
            if !self.readClassType() {
                self.operationFailedBlock(with: "Read Class Type Error", block: failedBlock)
                return
            }
            if !self.readNetworkStatus() {
                self.operationFailedBlock(with: "Read Network Status Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func loraPagePushToLoRaSetting(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftFullSettingController(pageProtocol: MKBGSwiftLoRaSettingModel())
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPagePushToLoRaApplication(from controller: UIViewController) -> Bool {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftApplicationController()
            vc.pageProtocol = MKBGSwiftLoRaAppSettingModel()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
        return true
    }

    public func loraPageHandleLeftButtonTap(from controller: UIViewController) -> Bool {
        NotificationCenter.default.post(name: .mk_bg_popToRootViewControllerNotification, object: nil)
        return true
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanModem(sucBlock: { returnData in
            success = true
            let modem = MKBGSwiftPageValue.int(self.resultDic(returnData)["modem"])
            self.modem = (modem == 1) ? "ABP" : "OTAA"
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanRegion(sucBlock: { returnData in
            success = true
            let value = MKBGSwiftPageValue.int(self.resultDic(returnData)["region"])
            self.region = self.regionDic[value] ?? "AS923"
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readClassType() -> Bool {
        classType = "ClassA"
        return true
    }

    private func readNetworkStatus() -> Bool {
        var success = false
        MKBGSwiftInterface.bg_readLorawanNetworkStatus(sucBlock: { returnData in
            success = true
            let status = MKBGSwiftPageValue.int(self.resultDic(returnData)["status"])
            self.networkStatus = (status == 0) ? "Connecting" : "Connected"
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private var regionDic: [Int: String] {
        [0: "AS923", 1: "AU915", 2: "CN470", 3: "CN779", 4: "EU433",
         5: "EU868", 6: "KR920", 7: "IN865", 8: "US915", 9: "RU864"]
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

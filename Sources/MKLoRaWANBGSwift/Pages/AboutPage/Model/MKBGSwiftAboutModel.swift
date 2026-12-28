//
//  MKBGSwiftAboutModel.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKBGAboutModel`）
public class MKBGSwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW001-BG PRO"
        appVersionLabel = "APP Version:1.0.2"
        firmwareLabel = "FW Version:V2.0"
    }

    public var aboutIcon: UIImage? {
        MKBGSwiftResource.icon(name: "bg_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKBGSwiftResource.icon(name: "bg_aboutBottomIcon")
    }
}

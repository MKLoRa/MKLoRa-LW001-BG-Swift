//
//  MKBGSwiftModuleRouter.swift
//  MKLoRaWANBGSwift
//

import UIKit

import MKLoRaSwiftCommonModule

/// 模块页面路由（替代 OC CTMediator 的 `Target_LoRaWANBG_Module`）
///
/// OC 通过 `Action_LoRaWANBG_Module_OptionsController:` / `Action_LoRaWANBG_Module_ScanController:`
/// / `Action_LoRaWANBG_Module_AboutController:` 对外提供页面，Swift 直接用静态方法返回控制器。
@MainActor
public enum MKBGSwiftModuleRouter {

    /// 设备类型选择页面
    public static func optionsController() -> UIViewController {
        MKBGSwiftOptionsController()
    }

    /// 扫描页面
    public static func scanController(needCharging: Bool) -> UIViewController {
        let vc = MKBGSwiftScanController()
        vc.needCharging = needCharging
        vc.proType = (needCharging ? 1 : 0)
        return vc
    }

    /// 关于页面
    public static func aboutController() -> UIViewController {
        let vc = MKLoRaSwiftAboutController()
        vc.pageProtocol = MKBGSwiftAboutModel()
        return vc
    }
}

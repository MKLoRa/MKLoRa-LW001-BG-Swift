//
//  MKBGSwiftModuleNotification.swift
//  MKLoRaWANBGSwift
//

import Foundation

/// BG 模块内部使用的通知名（SDK 层的通知名见 `MKBGSwiftDefines.swift`）
public extension Notification.Name {

    /// 返回扫描页面
    static let mk_bg_popToRootViewControllerNotification =
        Notification.Name("mk_bg_popToRootViewControllerNotification")

    /// 中央管理器被销毁
    static let mk_bg_centralDeallocNotification =
        Notification.Name("mk_bg_centralDeallocNotification")

    /// 进入 Debugger 模式
    static let mk_bg_startDebuggerMode = Notification.Name("mk_bg_startDebuggerMode")

    /// 退出 Debugger 模式
    static let mk_bg_stopDebuggerMode = Notification.Name("mk_bg_stopDebuggerMode")

    /// 需要关闭当前弹窗
    static let mk_bg_needDismissAlert = Notification.Name("mk_bg_needDismissAlert")
}

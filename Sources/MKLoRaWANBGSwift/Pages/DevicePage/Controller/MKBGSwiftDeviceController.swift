//
//  MKBGSwiftDeviceController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Device Settings 页（对应 OC `MKBGDeviceController`）
public class MKBGSwiftDeviceController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftNormalTextCellModel] = []

    private var section5List: [MKSwiftTextButtonCellModel] = []

    private var section6List: [MKSwiftNormalTextCellModel] = []

    private var section7List: [MKSwiftNormalTextCellModel] = []

    private var section8List: [MKSwiftTextSwitchCellModel] = []

    private lazy var headerList: [MKSwiftTableSectionLineHeaderModel] = {
        var list: [MKSwiftTableSectionLineHeaderModel] = []
        for _ in 0 ..< 9 {
            list.append(MKSwiftTableSectionLineHeaderModel())
        }
        return list
    }()

    private let dataModel = MKBGSwiftDevicePageModel()

    private var passwordAsciiStr: String = ""

    private var confirmAsciiStr: String = ""

    private lazy var timeZoneList: [String] = {
        ["UTC-12", "UTC-11", "UTC-10", "UTC-9",
         "UTC-8", "UTC-7", "UTC-6", "UTC-5",
         "UTC-4", "UTC-3", "UTC-2", "UTC-1",
         "UTC", "UTC+1", "UTC+2", "UTC+3",
         "UTC+4", "UTC+5", "UTC+6", "UTC+7",
         "UTC+8", "UTC+9", "UTC+10", "UTC+11",
         "UTC+12"]
    }()

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_bg_popToRootViewControllerNotification, object: nil)
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellStates()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configCurrentTimeZone(_ index: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configTimeZone(index - 12, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section2List[0]
            cellModel.dataListIndex = index
            self.dataModel.currentTimeZone = index
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadSection(2, with: .none)
        })
    }

    private func configShutdownPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configShutdownPayloadStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section3List[0]
            cellModel.isOn = isOn
            self.dataModel.shutdownPayload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadSection(2, with: .none)
        })
    }

    private func configLowPowerPrompt(_ prompt: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)

        if MKBGSwiftConnectModel.shared.deviceType == .v221 {
            //V2充电版
            let promptValue = MKBGSwiftV2LowPowerPrompt(rawValue: prompt) ?? .tenPercent
            MKBGSwiftInterface.bg_configLowPowerPrompt(promptValue, sucBlock: { [weak self] in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                let cellModel = self.section5List[0]
                cellModel.dataListIndex = prompt
                cellModel.noteMsg = "*When the battery is less than or equal to \(cellModel.dataList[prompt]), the green LED will flashe once every 10 seconds."
                self.dataModel.prompt = prompt
                self.tableView.mk_reloadRow(0, inSection: 5, with: .none)
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(0, inSection: 5, with: .none)
            })
            return
        }

        let promptValue = MKBGSwiftLowPowerPrompt(rawValue: prompt) ?? .fivePercent
        MKBGSwiftInterface.bg_configLowPowerPayload(dataModel.lowPowerPayload, prompt: promptValue, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section5List[0]
            cellModel.dataListIndex = prompt
            cellModel.noteMsg = "*When the battery is less than or equal to \(cellModel.dataList[prompt]), the green LED will flashe once every 10 seconds."
            self.dataModel.prompt = prompt
            self.tableView.mk_reloadRow(0, inSection: 5, with: .none)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(0, inSection: 5, with: .none)
        })
    }

    private func configLowPowerPayload(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)

        if MKBGSwiftConnectModel.shared.deviceType == .v221 {
            //V2充电版
            MKBGSwiftInterface.bg_configLowPowerPayloadStatus(isOn, sucBlock: { [weak self] in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                let cellModel = self.section3List[1]
                cellModel.isOn = isOn
                self.dataModel.lowPowerPayload = isOn
            }, failedBlock: { [weak self] error in
                guard let self = self else { return }
                MKSwiftHudManager.shared.hide()
                self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                self.tableView.mk_reloadRow(1, inSection: 3, with: .none)
            })
        }

        let promptValue = MKBGSwiftLowPowerPrompt(rawValue: dataModel.prompt) ?? .fivePercent
        MKBGSwiftInterface.bg_configLowPowerPayload(isOn, prompt: promptValue, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section3List[1]
            cellModel.isOn = isOn
            self.dataModel.lowPowerPayload = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadRow(1, inSection: 3, with: .none)
        })
    }

    private func updateCellStates() {
        let timeZoneModel = section2List[0]
        timeZoneModel.dataListIndex = dataModel.currentTimeZone

        let shutdownModel = section3List[0]
        shutdownModel.isOn = dataModel.shutdownPayload

        let lowPowerPayloadModel = section3List[1]
        lowPowerPayloadModel.isOn = dataModel.lowPowerPayload

        let promptModel = section5List[0]
        promptModel.dataListIndex = dataModel.prompt
        promptModel.noteMsg = "*When the battery is less than or equal to \(promptModel.dataList[dataModel.prompt]), the green LED will flashe once every 10 seconds."

        tableView.reloadData()

        //让 MKPickView 消失
        NotificationCenter.default.post(name: Notification.Name("mk_swift_dismissPickView"), object: nil)
    }

    // MARK: - 恢复出厂设置

    private func factoryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {})

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendResetCommandToDevice()
        })
        let msg = "After factory reset,all the data will be reseted to the factory values."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Factory Reset", message: msg, notificationName: "mk_bg_needDismissAlert")
    }

    private func sendResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_factoryReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Factory reset successfully!Please reconnect the device.")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - 设置密码

    private func configPassword() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {})

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.setPasswordToDevice()
        })

        let passwordField = MKSwiftAlertViewTextField(textValue: "",
                                                      placeholder: "Enter new password",
                                                      textFieldType: .normal,
                                                      maxLength: 8,
                                                      handler: { [weak self] text in
                                                          guard let self = self else { return }
                                                          self.passwordAsciiStr = text
                                                      })

        let confirmField = MKSwiftAlertViewTextField(textValue: "",
                                                     placeholder: "Enter new password again",
                                                     textFieldType: .normal,
                                                     maxLength: 8,
                                                     handler: { [weak self] text in
                                                         guard let self = self else { return }
                                                         self.confirmAsciiStr = text
                                                     })

        let msg = "Note:The password should be 8 characters."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(title: "Change Password", message: msg, notificationName: "mk_bg_needDismissAlert")
    }

    private func setPasswordToDevice() {
        let password = passwordAsciiStr
        let confirmpassword = confirmAsciiStr
        if !MKValid.isStringValid(password) || !MKValid.isStringValid(confirmpassword)
            || password.count != 8 || confirmpassword.count != 8 {
            view.showCentralToast("The password should be 8 characters.Please try again.")
            return
        }
        if password != confirmpassword {
            view.showCentralToast("Password do not match! Please try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configPassword(password, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - 开关机

    private func powerOff() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            self.tableView.mk_reloadSection(8, with: .none)
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.commandPowerOff()
        })
        let msg = "Are you sure to turn off the device? Please make sure the device has a button to turn on!"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!", message: msg, notificationName: "mk_mt_needDismissAlert")
    }

    private func commandPowerOff() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configWorkMode(.offMode, sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.mk_reloadSection(8, with: .none)
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()
        loadSection8Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Local Data Sync"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Indicator Settings"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Current Time Zone"
        cellModel.dataList = timeZoneList
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Shutdown Payload"
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Low-power Payload"
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "On/Off"
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Low Power Prompt"
        if MKBGSwiftConnectModel.shared.deviceType == .v221 {
            //V2充电版
            cellModel.dataList = ["10%", "20%", "30%", "40%", "50%"]
        } else {
            //V1+V2非充电版
            cellModel.dataList = ["5%", "10%"]
        }

        cellModel.noteMsg = "*When the battery is less than or equal to 10%, the green LED will flashe once every 10 seconds."
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel.dataListIndex = 1
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Device Information"
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.showRightIcon = true
        cellModel1.leftMsg = "Factory Reset"
        section7List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "Change Password"
        section7List.append(cellModel2)
    }

    private func loadSection8Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 2
        cellModel.msg = "Power Off"
        section8List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKBGSwiftDeviceController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 5 {
            let cellModel = section5List[0]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 8 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            //Local Data Sync
            let vc = MKLoRaSwiftSynDataController()
            vc.pageProtocol = MKBGSwiftSynDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            //Indicator Settings
            let vc = MKBGSwiftIndicatorSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 4 && indexPath.row == 0 {
            //On/Off
            let vc = MKBGSwiftOnOffSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 6 && indexPath.row == 0 {
            //Device Info
            let vc = MKLoRaSwiftDeviceInfoController()
            vc.hideBatteryConsumption = true
            let model = MKBGSwiftDeviceInfoModel()
            model.deviceInfoController = vc
            vc.pageProtocol = model
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 7 && indexPath.row == 0 {
            //恢复出厂设置
            factoryReset()
            return
        }
        if indexPath.section == 7 && indexPath.row == 1 {
            //修改密码
            configPassword()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftDeviceController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        9
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        if section == 3 {
            return section3List.count
        }
        if section == 4 {
            return section4List.count
        }
        if section == 5 {
            return section5List.count
        }
        if section == 6 {
            return section6List.count
        }
        if section == 7 {
            return section7List.count
        }
        return section8List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            return cell
        }
        if indexPath.section == 7 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section8List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKBGSwiftDeviceController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前 cell 所在的 index
    ///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            //Current Time Zone
            configCurrentTimeZone(dataListIndex)
            return
        }
        if index == 1 {
            //Low Power Prompt
            configLowPowerPrompt(dataListIndex)
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKBGSwiftDeviceController: MKSwiftTextSwitchCellDelegate {

    /// 开关状态发生改变了
    /// - Parameters:
    ///   - isOn: 当前开关状态
    ///   - index: 当前 cell 所在的 index
    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Shutdown Payload
            configShutdownPayload(isOn)
            return
        }
        if index == 1 {
            //Low-power Payload
            configLowPowerPayload(isOn)
            return
        }
        if index == 2 {
            //Power Off
            powerOff()
            return
        }
    }
}

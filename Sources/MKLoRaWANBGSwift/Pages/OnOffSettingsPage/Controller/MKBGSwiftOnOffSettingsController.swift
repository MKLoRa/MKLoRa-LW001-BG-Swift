//
//  MKBGSwiftOnOffSettingsController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKBGSwiftOnOffSettingsController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private let dataModel = MKBGSwiftOnOffDataModel()

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.read(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configOnOffMethod(_ method: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configOnOffMethod(MKBGSwiftOnOffMethod(rawValue: method) ?? .multipleApproaches, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section0List[0]
            cellModel.dataListIndex = method
            self.dataModel.method = method
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadSections(IndexSet(integer: 0), with: .none)
        })
    }

    private func configOffByMagnet(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configOffByMagnetStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section1List[0]
            cellModel.isOn = isOn
            self.dataModel.isOn = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadSections(IndexSet(integer: 1), with: .none)
        })
    }

    private func configDefaultMode(_ mode: Int) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configRepoweredDefaultMode(MKBGSwiftRepoweredDefaultMode(rawValue: mode) ?? .offMode, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section2List[0]
            cellModel.dataListIndex = mode
            self.dataModel.mode = (mode != 0)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadSections(IndexSet(integer: 2), with: .none)
        })
    }

    private func configAutoPowerOn(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configAutoPowerOnAfterCharging(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section3List[0]
            cellModel.isOn = isOn
            self.dataModel.autoPowerOn = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
        })
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "ON/Off Method"
        cellModel.dataList = ["Multiple approaches", "Continuous approach"]
        cellModel.buttonLabelFont = MKFont.font(13)
        cellModel.dataListIndex = dataModel.method
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Off By Magnet"
        cellModel.isOn = dataModel.isOn
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Default  Mode"
        cellModel.dataList = ["OFF", "Revert to last mode"]
        cellModel.dataListIndex = (dataModel.mode ? 1 : 0)
        cellModel.buttonLabelFont = MKFont.font(13)
        cellModel.noteMsg = "*Default Operating mode after the device is repowered."
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 1
        cellModel.msg = "Auto Power On"
        cellModel.isOn = dataModel.autoPowerOn
        cellModel.noteMsg = "*When the battery run out, the device will be turned on when the device is in charged."
        section3List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "On/off Settings"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKBGSwiftOnOffSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 2 {
            let cellModel = section2List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 3 {
            let cellModel = section3List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftOnOffSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        4
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return (MKBGSwiftConnectModel.shared.firmwareVersion107() ? section0List.count : 0)
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        if section == 3 {
            return (MKBGSwiftConnectModel.shared.deviceType == .v221 ? section3List.count : 0)
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section3List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - mk_textSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKBGSwiftOnOffSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Off By Magnet
            configOffByMagnet(isOn)
            return
        }
        if index == 1 {
            //Auto Power On
            configAutoPowerOn(isOn)
            return
        }
    }
}

// MARK: - MKTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
///   - value: dataList[dataListIndex]
extension MKBGSwiftOnOffSettingsController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            //ON/Off Method
            configOnOffMethod(dataListIndex)
            return
        }
        if index == 1 {
            //Default  Mode
            configDefaultMode(dataListIndex)
            return
        }
    }
}

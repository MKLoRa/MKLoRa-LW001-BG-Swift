//
//  MKBGSwiftAuxiliaryController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKBGSwiftAuxiliaryController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
        readDataFromDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_readTamperAlarmStatus(sucBlock: { [weak self] returnData in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let cellModel = self.section1List[0]
            cellModel.isOn = MKBGSwiftPageValue.bool(result?["isOn"])
            self.tableView.reloadSections(IndexSet(integer: 1), with: .none)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configTamperAlarm(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        MKBGSwiftInterface.bg_configTamperAlarm(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            let cellModel = self.section1List[0]
            cellModel.isOn = isOn
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.tableView.reloadSections(IndexSet(integer: 1), with: .none)
        })
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.showRightIcon = true
        cellModel1.leftMsg = "Downlink For Position"
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "Shock Detection"
        section0List.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.showRightIcon = true
        cellModel3.leftMsg = "ManDown Detection"
        section0List.append(cellModel3)

        let cellModel4 = MKSwiftNormalTextCellModel()
        cellModel4.showRightIcon = true
        cellModel4.leftMsg = "Active State Count"
        section0List.append(cellModel4)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Tamper Alarm"
        section1List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Auxiliary Operation"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKBGSwiftAuxiliaryController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            //Downlink  For Position
            let vc = MKLoRaSwiftDownlinkController()
            vc.pageProtocol = MKBGSwiftDownlinkModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 0 && indexPath.row == 1 {
            //Vibration Detection
            let vc = MKLoRaSwiftVibrationController()
            vc.pageProtocol = MKBGSwiftVibrationDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 0 && indexPath.row == 2 {
            //ManDown Detection
            let vc = MKLoRaSwiftManDownController()
            vc.pageProtocol = MKBGSwiftManDownDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 0 && indexPath.row == 3 {
            //Active State Count
            let vc = MKBGSwiftActiveStateController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftAuxiliaryController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        2
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        return section1List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - mk_textSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKBGSwiftAuxiliaryController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Tamper Alarm
            configTamperAlarm(isOn)
            return
        }
    }
}

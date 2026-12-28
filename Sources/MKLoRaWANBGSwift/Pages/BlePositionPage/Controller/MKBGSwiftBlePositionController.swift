//
//  MKBGSwiftBlePositionController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKBGSwiftBlePositionController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    private var section2List: [MKBGSwiftFilterConditionCellModel] = []

    private var sectionHeaderList: [MKSwiftTableSectionLineHeaderModel] = []

    private let dataModel = MKBGSwiftBlePositionDataModel()

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        loadSectionDatas()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.read(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellValues()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.config(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellValues() {
        let cellModel1 = section0List[0]
        cellModel1.textFieldValue = dataModel.interval

        let cellModel2 = section0List[1]
        cellModel2.textFieldValue = dataModel.numberOfMac

        let cellModel3 = section1List[0]
        cellModel3.rightMsg = (dataModel.conditionAIsOn ? "ON" : "OFF")

        let cellModel4 = section1List[1]
        cellModel4.rightMsg = (dataModel.conditionBIsOn ? "ON" : "OFF")

        let cellModel5 = section2List[0]
        cellModel5.enable = (dataModel.conditionAIsOn && dataModel.conditionBIsOn)
        cellModel5.conditionIndex = (dataModel.ABIsOr ? 1 : 0)

        tableView.reloadData()
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        for _ in 0 ..< 3 {
            sectionHeaderList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Positioning Timeout"
        cellModel1.textPlaceholder = "1~10"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 2
        cellModel1.unit = "S"
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Number Of MAC"
        cellModel2.textPlaceholder = "1~5"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 1
        cellModel2.unit = " "
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.showRightIcon = true
        cellModel1.leftMsg = "Filter Condition  A"
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "Filter Condition  B"
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel = MKBGSwiftFilterConditionCellModel()
        section2List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Bluetooth Fix"
        rightButton.setImage(MKBGSwiftResource.icon(name: "bg_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKBGSwiftBlePositionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 10
        }
        if section == 1 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = sectionHeaderList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 1 {
            let vc = MKBGSwiftFilterConditionController()
            vc.conditionType = (indexPath.row == 0 ? .a : .b)
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftBlePositionController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        3
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        return section2List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        let cell = MKBGSwiftFilterConditionCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - textValue: 当前 textField 的值
extension MKBGSwiftBlePositionController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            //Positioning Timeout
            let cellModel = section0List[0]
            cellModel.textFieldValue = textValue
            dataModel.interval = textValue
            return
        }
        if index == 1 {
            //Number Of MAC
            let cellModel = section0List[1]
            cellModel.textFieldValue = textValue
            dataModel.numberOfMac = textValue
            return
        }
    }
}

// MARK: - MKFilterConditionCellDelegate
/// 关于发生改变
/// - Parameter conditionIndex: 0:And,1:Or
extension MKBGSwiftBlePositionController: MKBGSwiftFilterConditionCellDelegate {

    public func bg_filterConditionsChanged(_ conditionIndex: Int) {
        dataModel.ABIsOr = (conditionIndex == 1)
        let cellModel = section2List[0]
        cellModel.conditionIndex = conditionIndex
    }
}

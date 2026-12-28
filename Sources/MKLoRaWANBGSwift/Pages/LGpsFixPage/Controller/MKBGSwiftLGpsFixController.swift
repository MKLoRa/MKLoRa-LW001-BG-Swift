//
//  MKBGSwiftLGpsFixController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKBGSwiftLGpsFixController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var sectionHeaderList: [MKSwiftTableSectionLineHeaderModel] = []

    private let dataModel = MKBGSwiftLGpsFixModel()

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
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
            self.loadSectionDatas()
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

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Coarse Timeout"
        cellModel1.textPlaceholder = "1~7620"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 4
        cellModel1.unit = "s"
        cellModel1.textFieldValue = dataModel.timeout
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "PDOP Limit"
        cellModel2.textPlaceholder = "25~100"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = "x 0.1"
        cellModel2.textFieldValue = dataModel.pdop
        section0List.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Time Budget"
        cellModel3.textPlaceholder = "0~76200"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.maxLength = 5
        cellModel3.unit = "s"
        cellModel3.textFieldValue = dataModel.timeBudget
        section0List.append(cellModel3)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Extreme Mode"
        cellModel.noteMsg = "*When Extrme Mode is on, the reported GPS data  will be shortened to achieve the maximum transmission distance"
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel.isOn = dataModel.extremeMode
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "GPS Fix Mechanism"
        cellModel.dataList = ["Time Priority", "Accuracy Priority"]
        cellModel.dataListIndex = dataModel.mechanism
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 1
        cellModel.msg = "Altitude Data Report"
        cellModel.isOn = dataModel.altitudeDataReport
        section3List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "GPS Fix"
        rightButton.setImage(MKBGSwiftResource.icon(name: "bg_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
        for _ in 0 ..< 4 {
            sectionHeaderList.append(MKSwiftTableSectionLineHeaderModel())
        }
    }
}

// MARK: - UITableViewDelegate
extension MKBGSwiftLGpsFixController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1 {
            let cellModel = section1List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = sectionHeaderList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftLGpsFixController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        sectionHeaderList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return (MKBGSwiftConnectModel.shared.firmwareVersion2016() ? section2List.count : 0)
        }
        if section == 3 {
            return (MKBGSwiftConnectModel.shared.firmwareVersion2016() ? section3List.count : 0)
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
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

// MARK: - MKTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - textValue: 当前 textField 的值
extension MKBGSwiftLGpsFixController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            //Cold Timeout
            let cellModel = section0List[0]
            cellModel.textFieldValue = textValue
            dataModel.timeout = textValue
            return
        }

        if index == 1 {
            //PDOP Limit
            let cellModel = section0List[1]
            cellModel.textFieldValue = textValue
            dataModel.pdop = textValue
            return
        }

        if index == 2 {
            //Time Budget
            let cellModel = section0List[2]
            cellModel.textFieldValue = textValue
            dataModel.timeBudget = textValue
            return
        }
    }
}

// MARK: - mk_textSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKBGSwiftLGpsFixController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Extreme Mode
            let cellModel = section1List[0]
            cellModel.isOn = isOn
            dataModel.extremeMode = isOn
            return
        }
        if index == 1 {
            //Altitude Data Report
            let cellModel = section3List[0]
            cellModel.isOn = isOn
            dataModel.altitudeDataReport = isOn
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
extension MKBGSwiftLGpsFixController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            //GPS Fix Mechanism
            dataModel.mechanism = dataListIndex
            let cellModel = section2List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}

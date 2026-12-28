//
//  MKBGSwiftGpsPositionController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// GPS Fix 页（对应 OC `MKBGGpsPositionController`）
public class MKBGSwiftGpsPositionController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []

    private var section1List: [MKSwiftTextFieldCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var section3List: [MKSwiftTextFieldCellModel] = []

    private var section4List: [MKSwiftTextButtonCellModel] = []

    private var section5List: [MKSwiftTextButtonCellModel] = []

    private var section6List: [MKSwiftTextFieldCellModel] = []

    private var section7List: [MKSwiftTextSwitchCellModel] = []

    private var section8List: [MKSwiftTextButtonCellModel] = []

    private var section9List: [MKSwiftTextSwitchCellModel] = []

    private lazy var headerList: [MKSwiftTableSectionLineHeaderModel] = {
        var list: [MKSwiftTableSectionLineHeaderModel] = []
        for _ in 0 ..< 10 {
            list.append(MKSwiftTableSectionLineHeaderModel())
        }
        return list
    }()

    private let dataModel = MKBGSwiftGpsPositionDataModel()

    private var debugMode: Bool = false

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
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
        dataModel.readData(sucBlock: { [weak self] in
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
        dataModel.configData(sucBlock: { [weak self] in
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
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()
        loadSection8Datas()
        loadSection9Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Cold Stard Timeout"
        cellModel.textPlaceholder = "3~15"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 2
        cellModel.unit = "Mins"
        cellModel.textFieldValue = dataModel.coldStardTime
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 1
        cellModel1.msg = "Coarse Accuracy Mask"
        cellModel1.textPlaceholder = "5~100"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 3
        cellModel1.unit = "m"
        cellModel1.textFieldValue = dataModel.coarseAccuracyMask
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 2
        cellModel2.msg = "Coarse Timeout"
        cellModel2.textPlaceholder = "1~7620"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 4
        cellModel2.unit = "s"
        cellModel2.textFieldValue = dataModel.coarseTime
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 3
        cellModel3.msg = "Fine Accuracy Target"
        cellModel3.textPlaceholder = "5~100"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.maxLength = 3
        cellModel3.unit = "m"
        cellModel3.textFieldValue = dataModel.fineAccuracyTarget
        section1List.append(cellModel3)

        let cellModel4 = MKSwiftTextFieldCellModel()
        cellModel4.index = 4
        cellModel4.msg = "Fine Timeout"
        cellModel4.textPlaceholder = "0~76200"
        cellModel4.textFieldType = .realNumberOnly
        cellModel4.maxLength = 5
        cellModel4.unit = "s"
        cellModel4.textFieldValue = dataModel.fineTime
        section1List.append(cellModel4)

        let cellModel5 = MKSwiftTextFieldCellModel()
        cellModel5.index = 5
        cellModel5.msg = "PDOP Limit"
        cellModel5.textPlaceholder = "25~100"
        cellModel5.textFieldType = .realNumberOnly
        cellModel5.maxLength = 3
        cellModel5.unit = "x 0.1"
        cellModel5.textFieldValue = dataModel.PDOPLimit
        section1List.append(cellModel5)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Autonomous Aiding"
        cellModel.isOn = dataModel.autonomousAiding
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 6
        cellModel1.msg = "Aiding Accuracy"
        cellModel1.textPlaceholder = "5~1000"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 4
        cellModel1.unit = "m"
        cellModel1.textFieldValue = dataModel.adingAccuracy
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 7
        cellModel2.msg = "Aiding Timeout"
        cellModel2.textPlaceholder = "1~7620"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 4
        cellModel2.unit = "s"
        cellModel2.textFieldValue = dataModel.aidingTime
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Fix Mode"
        cellModel.dataList = ["2D", "3D", "Auto"]
        cellModel.dataListIndex = dataModel.fixMode
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "GPS Model"
        cellModel.dataList = ["Portable", "Stationary", "Pedestrian",
                              "Automotive", "At sea", "Airborne<1g",
                              "Airborne<2g", "Airborne<4g", "Wrist",
                              "Bike"]
        cellModel.dataListIndex = dataModel.gpsMode
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 8
        cellModel.msg = "Time Budget"
        cellModel.textPlaceholder = "0~76200"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 5
        cellModel.unit = "s"
        cellModel.textFieldValue = dataModel.timeBudget
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 1
        cellModel.msg = "Extreme Mode"
        cellModel.noteMsg = "*When Extrme Mode is on, the reported GPS data  will be shortened to achieve the maximum transmission distance"
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel.isOn = dataModel.extremeMode
        section7List.append(cellModel)
    }

    private func loadSection8Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 2
        cellModel.msg = "GPS Fix Mechanism"
        cellModel.dataList = ["Time Priority", "Accuracy Priority"]
        cellModel.dataListIndex = dataModel.mechanism
        section8List.append(cellModel)
    }

    private func loadSection9Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 2
        cellModel.msg = "Altitude Data Report"
        cellModel.isOn = dataModel.altitudeDataReport
        section9List.append(cellModel)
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
    }
}

// MARK: - UITableViewDelegate
extension MKBGSwiftGpsPositionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 7 {
            let cellModel = section7List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 9 {
            let cellModel = section9List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 1 || section == 3 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftGpsPositionController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        10
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return (debugMode ? section0List.count : 0)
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
        if section == 8 {
            return (MKBGSwiftConnectModel.shared.firmwareVersion2016() ? section8List.count : 0)
        }
        if section == 9 {
            return (MKBGSwiftConnectModel.shared.firmwareVersion2016() ? section9List.count : 0)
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
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 7 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 8 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section8List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section9List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKBGSwiftGpsPositionController: MKSwiftTextFieldCellDelegate {

    /// textField内容发送改变时的回调事件
    /// - Parameters:
    ///   - index: 当前 cell 所在的 index
    ///   - textValue: 当前 textField 的值
    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            //Cold Stard Timeout
            section0List[0].textFieldValue = textValue
            dataModel.coldStardTime = textValue
            return
        }
        if index == 1 {
            //Coarse Accuracy Mask
            section1List[0].textFieldValue = textValue
            dataModel.coarseAccuracyMask = textValue
            return
        }
        if index == 2 {
            //Coarse Timeout
            section1List[1].textFieldValue = textValue
            dataModel.coarseTime = textValue
            return
        }
        if index == 3 {
            //Fine Accuracy Target
            section1List[2].textFieldValue = textValue
            dataModel.fineAccuracyTarget = textValue
            return
        }
        if index == 4 {
            //Fine Timeout
            section1List[3].textFieldValue = textValue
            dataModel.fineTime = textValue
            return
        }
        if index == 5 {
            //PDOP Limit
            section1List[4].textFieldValue = textValue
            dataModel.PDOPLimit = textValue
            return
        }
        if index == 6 {
            //Ading Accuracy
            section3List[0].textFieldValue = textValue
            dataModel.adingAccuracy = textValue
            return
        }
        if index == 7 {
            //Aiding Timeout
            section3List[1].textFieldValue = textValue
            dataModel.aidingTime = textValue
            return
        }
        if index == 8 {
            //Time Budget
            section6List[0].textFieldValue = textValue
            dataModel.timeBudget = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKBGSwiftGpsPositionController: MKSwiftTextSwitchCellDelegate {

    /// 开关状态发生改变了
    /// - Parameters:
    ///   - isOn: 当前开关状态
    ///   - index: 当前 cell 所在的 index
    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Autonomous Aiding
            section2List[0].isOn = isOn
            dataModel.autonomousAiding = isOn
            return
        }
        if index == 1 {
            //Extreme Mode
            section7List[0].isOn = isOn
            dataModel.extremeMode = isOn
            return
        }
        if index == 2 {
            //Altitude Data Report
            section9List[0].isOn = isOn
            dataModel.altitudeDataReport = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKBGSwiftGpsPositionController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前 cell 所在的 index
    ///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            //Fix Mode
            section4List[0].dataListIndex = dataListIndex
            dataModel.fixMode = dataListIndex
            return
        }
        if index == 1 {
            //GPS Model
            section5List[0].dataListIndex = dataListIndex
            dataModel.gpsMode = dataListIndex
            return
        }
        if index == 2 {
            //GPS Fix Mechanism
            section8List[0].dataListIndex = dataListIndex
            dataModel.mechanism = dataListIndex
            return
        }
    }
}

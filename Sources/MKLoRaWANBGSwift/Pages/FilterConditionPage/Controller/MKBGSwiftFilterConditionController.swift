//
//  MKBGSwiftFilterConditionController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// 过滤条件类型（对应 OC `mk_bg_conditionType`）
public enum MKBGSwiftConditionType: Int {
    case a
    case b
}

/// Filter Condition A/B 页（对应 OC `MKBGFilterConditionController`）
public class MKBGSwiftFilterConditionController: MKSwiftBaseViewController {

    public var conditionType: MKBGSwiftConditionType = .a

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalSliderCellModel] = []

    private var section1List: [MKBGSwiftFilterDataCellModel] = []

    private var section2List: [MKBGSwiftRawAdvDataOperationCellModel] = []

    private var section3List: [MKSwiftFilterByRawDataCellModel] = []

    private var section4List: [MKSwiftTextSwitchCellModel] = []

    private lazy var dataModel: MKBGSwiftFilterConditionModel = {
        let dataModel = MKBGSwiftFilterConditionModel()
        dataModel.isConditionA = (conditionType == .a)
        return dataModel
    }()

    private let statusOnHeight: CGFloat = 145

    private let statusOffHeight: CGFloat = 60

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 本页面禁止右划退出手势
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        var list: [MKBGSwiftFilterRawAdvDataModel] = []
        if dataModel.rawDataIson {
            for cellModel in section3List {
                if !cellModel.validParamsSuccess() {
                    view.showCentralToast("Filter by Raw Adv Data Params Error")
                    return
                }
                let model = MKBGSwiftFilterRawAdvDataModel()
                model.dataType = cellModel.dataType
                model.maxIndex = (cellModel.maxIndex as NSString).integerValue
                model.minIndex = (cellModel.minIndex as NSString).integerValue
                model.rawData = cellModel.rawData
                list.append(model)
            }
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.config(withRawDataList: list, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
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

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalSliderCellModel()
        cellModel.index = 0
        cellModel.msg = MKSwiftUIAdaptor.createAttributedString(strings: ["RSSI Filter", "   (-127dBm ~ 0dBm)"],
                                                                fonts: [MKFont.font(15), MKFont.font(13)],
                                                                colors: [MKColor.defaultText, MKColor.fromHex(0x353535)])
        cellModel.sliderValue = dataModel.rssiValue
        cellModel.sliderMaxValue = 0
        cellModel.sliderMinValue = -127
        cellModel.changed = true
        cellModel.leftNoteMsg = "*The device will uplink valid ADV data with RSSI no less than"
        cellModel.unit = "dBm"
        cellModel.rightNoteMsg = "."
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let macModel = MKBGSwiftFilterDataCellModel()
        macModel.index = 0
        macModel.msg = "Filter by MAC Address"
        macModel.textFieldPlaceholder = "1 ~ 6 Bytes"
        macModel.textFieldType = .hexCharOnly
        macModel.maxLength = 12
        macModel.isOn = dataModel.macIson
        macModel.selected = dataModel.macWhiteListIson
        macModel.textFieldValue = dataModel.macValue
        section1List.append(macModel)

        let advNameModel = MKBGSwiftFilterDataCellModel()
        advNameModel.index = 1
        advNameModel.msg = "Filter by ADV Name"
        advNameModel.textFieldPlaceholder = "1 ~ 29 Characters"
        advNameModel.textFieldType = .normal
        advNameModel.maxLength = 29
        advNameModel.isOn = dataModel.advNameIson
        advNameModel.selected = dataModel.advNameWhiteListIson
        advNameModel.textFieldValue = dataModel.advNameValue
        section1List.append(advNameModel)

        let uuidModel = MKBGSwiftFilterDataCellModel()
        uuidModel.index = 2
        uuidModel.msg = "Filter by iBeacon Proximity UUID"
        uuidModel.textFieldPlaceholder = "1 ~ 16 Bytes"
        uuidModel.textFieldType = .hexCharOnly
        uuidModel.isOn = dataModel.uuidIson
        uuidModel.maxLength = 32
        uuidModel.selected = dataModel.uuidWhiteListIson
        uuidModel.textFieldValue = dataModel.uuidValue
        section1List.append(uuidModel)

        let majorModel = MKBGSwiftFilterDataCellModel()
        majorModel.index = 3
        majorModel.msg = "Filter by iBeacon Major"
        majorModel.cellType = .double
        majorModel.isOn = dataModel.majorIson
        majorModel.selected = dataModel.majorWhiteListIson
        majorModel.leftTextFieldValue = dataModel.majorMinValue
        majorModel.rightTextFieldValue = dataModel.majorMaxValue
        section1List.append(majorModel)

        let minorModel = MKBGSwiftFilterDataCellModel()
        minorModel.index = 4
        minorModel.msg = "Filter by iBeacon Minor"
        minorModel.cellType = .double
        minorModel.isOn = dataModel.minorIson
        minorModel.selected = dataModel.minorWhiteListIson
        minorModel.leftTextFieldValue = dataModel.minorMinValue
        minorModel.rightTextFieldValue = dataModel.minorMaxValue
        section1List.append(minorModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKBGSwiftRawAdvDataOperationCellModel()
        cellModel.msg = "Filter by Raw Adv Data"
        cellModel.isOn = dataModel.rawDataIson
        cellModel.selected = dataModel.rawDataWhiteListIson
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        for dic in dataModel.rawDataList {
            let cellModel = MKSwiftFilterByRawDataCellModel()
            cellModel.index = section3List.count
            cellModel.dataType = MKBGSwiftPageValue.string(dic["dataType"])
            cellModel.minIndex = MKBGSwiftPageValue.string(dic["minIndex"])
            cellModel.maxIndex = MKBGSwiftPageValue.string(dic["maxIndex"])
            cellModel.rawData = MKBGSwiftPageValue.string(dic["rawData"])
            section3List.append(cellModel)
        }
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        let conditionType = (conditionType == .a) ? "A" : "B"
        cellModel.msg = "Enable Filter Condition " + conditionType
        cellModel.noteMsg = "*Turn on the Filter Condition \(conditionType) ,all filtration of this page will take effect.Turn off the Filter Condition \(conditionType), all filtration of this page will not take effect."
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel.isOn = dataModel.enableFilterConditions
        section4List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = (conditionType == .a) ? "Filter Condition A" : "Filter Condition B"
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
extension MKBGSwiftFilterConditionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 95
        }
        if indexPath.section == 1 {
            if indexPath.row == 0 {
                // mac
                return dataModel.macIson ? statusOnHeight : statusOffHeight
            }
            if indexPath.row == 1 {
                // adv name
                return dataModel.advNameIson ? statusOnHeight : statusOffHeight
            }
            if indexPath.row == 2 {
                // uuid
                return dataModel.uuidIson ? statusOnHeight : statusOffHeight
            }
            if indexPath.row == 3 {
                // major
                return dataModel.majorIson ? statusOnHeight : statusOffHeight
            }
            if indexPath.row == 4 {
                // minor
                return dataModel.minorIson ? statusOnHeight : statusOffHeight
            }
        }
        if indexPath.section == 2 {
            return dataModel.rawDataIson ? 80 : 44
        }
        if indexPath.section == 3 {
            return 95
        }
        if indexPath.section == 4 {
            let cellModel = section4List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 0
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftFilterConditionController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        5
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
            return (dataModel.rawDataIson ? section3List.count : 0)
        }
        if section == 4 {
            return section4List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftNormalSliderCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKBGSwiftFilterDataCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKBGSwiftRawAdvDataOperationCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftFilterByRawDataCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section4List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftNormalSliderCellDelegate
extension MKBGSwiftFilterConditionController: MKSwiftNormalSliderCellDelegate {

    public func mk_normalSliderValueChanged(_ value: Int, index: Int) {
        if index == 0 {
            // RSSI
            dataModel.rssiValue = value
            section0List[0].sliderValue = value
            return
        }
    }
}

// MARK: - MKBGSwiftFilterDataCellDelegate
extension MKBGSwiftFilterConditionController: MKBGSwiftFilterDataCellDelegate {

    public func bg_filterSwitchStatusChanged(_ isOn: Bool, index: Int) {
        if index == 0 {
            dataModel.macIson = isOn
        } else if index == 1 {
            dataModel.advNameIson = isOn
        } else if index == 2 {
            dataModel.uuidIson = isOn
        } else if index == 3 {
            dataModel.majorIson = isOn
        } else if index == 4 {
            dataModel.minorIson = isOn
        }
        section1List[index].isOn = isOn
        let indexPath = IndexPath(row: index, section: 1)
        tableView.reloadRows(at: [indexPath], with: .none)
    }

    public func bg_listButtonStateChanged(_ selected: Bool, index: Int) {
        if index == 0 {
            dataModel.macWhiteListIson = selected
        } else if index == 1 {
            dataModel.advNameWhiteListIson = selected
        } else if index == 2 {
            dataModel.uuidWhiteListIson = selected
        } else if index == 3 {
            dataModel.majorWhiteListIson = selected
        } else if index == 4 {
            dataModel.minorWhiteListIson = selected
        }
        section1List[index].selected = selected
    }

    public func bg_filterTextFieldValueChanged(_ value: String, index: Int) {
        if index == 0 {
            dataModel.macValue = value
        } else if index == 1 {
            dataModel.advNameValue = value
        } else if index == 2 {
            dataModel.uuidValue = value
        }
        section1List[index].textFieldValue = value
    }

    public func bg_leftFilterTextFieldValueChanged(_ value: String, index: Int) {
        if index == 3 {
            dataModel.majorMinValue = value
        } else if index == 4 {
            dataModel.minorMinValue = value
        }
        section1List[index].leftTextFieldValue = value
    }

    public func bg_rightFilterTextFieldValueChanged(_ value: String, index: Int) {
        if index == 3 {
            dataModel.majorMaxValue = value
        } else if index == 4 {
            dataModel.minorMaxValue = value
        }
        section1List[index].rightTextFieldValue = value
    }
}

// MARK: - MKBGSwiftRawAdvDataOperationCellDelegate
extension MKBGSwiftFilterConditionController: MKBGSwiftRawAdvDataOperationCellDelegate {

    public func bg_rawAdvDataOperationAdd() {
        if section3List.count >= 5 {
            view.showCentralToast("You can set up to 5 filters!")
            return
        }
        let cellModel = MKSwiftFilterByRawDataCellModel()
        cellModel.index = section3List.count
        cellModel.dataTypePlaceHolder = "Data Type"
        cellModel.rawTextFieldPlaceHolder = "Raw data field"
        section3List.append(cellModel)
        tableView.mk_reloadSection(3, with: .none)
    }

    public func bg_rawAdvDataOperationSub() {
        if section3List.isEmpty {
            return
        }
        section3List.removeLast()
        tableView.mk_reloadSection(3, with: .none)
    }

    public func bg_rawAdvDataOperationSwitchStatusChanged(_ isOn: Bool) {
        dataModel.rawDataIson = isOn
        section2List[0].isOn = isOn
        tableView.reloadData()
    }

    public func bg_rawAdvDataOperationWhiteListButtonSelected(_ selected: Bool) {
        dataModel.rawDataWhiteListIson = selected
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKBGSwiftFilterConditionController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            dataModel.enableFilterConditions = isOn
            section4List[0].isOn = isOn
        }
    }
}

// MARK: - MKSwiftFilterByRawDataCellDelegate
extension MKBGSwiftFilterConditionController: MKSwiftFilterByRawDataCellDelegate {

    public func mk_rawFilterDataChanged(_ textType: MKFilterByRawDataTextType, index: Int, textValue: String) {
        if index >= section3List.count {
            return
        }
        let cellModel = section3List[index]
        if textType == .dataType {
            // 过滤类型输入框内容发生改变
            cellModel.dataType = textValue
            return
        }
        if textType == .minIndex {
            // 开始过滤的Byte索引输入框发生改变
            cellModel.minIndex = textValue
            return
        }
        if textType == .maxIndex {
            // 截止过滤的Byte索引输入框发生改变
            cellModel.maxIndex = textValue
            return
        }
        if textType == .rawDataType {
            // 过滤内容输入框发生改变
            cellModel.rawData = textValue
            return
        }
    }
}

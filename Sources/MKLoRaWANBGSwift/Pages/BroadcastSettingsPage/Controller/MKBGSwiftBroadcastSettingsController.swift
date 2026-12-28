//
//  MKBGSwiftBroadcastSettingsController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// Broadcast Content 页（对应 OC `MKBGBroadcastSettingsController`）
public class MKBGSwiftBroadcastSettingsController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []

    private var section1List: [MKSwiftNormalSliderCellModel] = []

    private var section2List: [MKBGSwiftBroadcastTxPowerCellModel] = []

    private let dataModel = MKBGSwiftBroadcastSettingsModel()

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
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

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellModels()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellModels() {
        section0List[0].textFieldValue = dataModel.advName
        section0List[1].textFieldValue = dataModel.uuid.replacingOccurrences(of: "-", with: "")
        section0List[2].textFieldValue = dataModel.major
        section0List[3].textFieldValue = dataModel.minor

        section1List[0].sliderValue = dataModel.measuredPower

        section2List[0].txPowerValue = dataModel.txPower

        tableView.reloadData()
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let advNameModel = MKSwiftTextFieldCellModel()
        advNameModel.msg = "ADV Name"
        advNameModel.textPlaceholder = "0~13 Characters"
        advNameModel.maxLength = 13
        advNameModel.textFieldType = .normal
        advNameModel.index = 0
        section0List.append(advNameModel)

        let uuidModel = MKSwiftTextFieldCellModel()
        uuidModel.msg = "Proximity UUID"
        uuidModel.textPlaceholder = "16 Bytes"
        uuidModel.maxLength = 32
        uuidModel.textFieldType = .hexCharOnly
        uuidModel.index = 1
        section0List.append(uuidModel)

        let majorModel = MKSwiftTextFieldCellModel()
        majorModel.msg = "Major"
        majorModel.textPlaceholder = "0~65535"
        majorModel.maxLength = 5
        majorModel.textFieldType = .realNumberOnly
        majorModel.index = 2
        section0List.append(majorModel)

        let minorModel = MKSwiftTextFieldCellModel()
        minorModel.msg = "Minor"
        minorModel.textPlaceholder = "0~65535"
        minorModel.maxLength = 5
        minorModel.textFieldType = .realNumberOnly
        minorModel.index = 3
        section0List.append(minorModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftNormalSliderCellModel()
        cellModel.index = 0
        cellModel.msg = MKSwiftUIAdaptor.createAttributedString(strings: ["RSSI@1m", "   (-127dBm ~ 0dBm)"],
                                                                fonts: [MKFont.font(15), MKFont.font(13)],
                                                                colors: [MKColor.defaultText, MKColor.rgb(223, 223, 223)])
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKBGSwiftBroadcastTxPowerCellModel()
        section2List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Broadcast Content"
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
extension MKBGSwiftBroadcastSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 2 {
            return 80
        }
        return 60
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftBroadcastSettingsController: UITableViewDataSource {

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
        if section == 2 {
            return section2List.count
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
            let cell = MKSwiftNormalSliderCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKBGSwiftBroadcastTxPowerCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKBGSwiftBroadcastSettingsController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        let cellModel = section0List[index]
        cellModel.textFieldValue = textValue
        if index == 0 {
            // BLE Name
            dataModel.advName = textValue
            return
        }
        if index == 1 {
            // UUID
            dataModel.uuid = textValue
            return
        }
        if index == 2 {
            // Major
            dataModel.major = textValue
            return
        }
        if index == 3 {
            // Minor
            dataModel.minor = textValue
            return
        }
    }
}

// MARK: - MKSwiftNormalSliderCellDelegate
extension MKBGSwiftBroadcastSettingsController: MKSwiftNormalSliderCellDelegate {

    public func mk_normalSliderValueChanged(_ value: Int, index: Int) {
        if index == 0 {
            // RSSI@1m
            dataModel.measuredPower = value
            section1List[0].sliderValue = value
            return
        }
    }
}

// MARK: - MKBGSwiftBroadcastTxPowerCellDelegate
extension MKBGSwiftBroadcastSettingsController: MKBGSwiftBroadcastTxPowerCellDelegate {

    public func bg_txPowerValueChanged(_ txPower: Int) {
        section2List[0].txPowerValue = txPower
        dataModel.txPower = txPower
    }
}

//
//  MKBGSwiftIndicatorSettingsController.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKBGSwiftIndicatorSettingsController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private let dataModel = MKBGSwiftIndicatorSettingsModel()

    public override func viewDidLoad() {
        super.viewDidLoad()
        for _ in 0 ..< 4 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        configDataToDevice()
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

    private func configDataToDevice() {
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
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Tamper"
        cellModel1.isOn = dataModel.tamper
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Low-power"
        cellModel2.isOn = dataModel.lowPower
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 2
        cellModel1.msg = "In WIFI Fix"
        cellModel1.isOn = dataModel.inWIFIFix
        section1List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 3
        cellModel2.msg = "WIFI Fix Successful"
        cellModel2.isOn = dataModel.wifiFixSuccessful
        section1List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 4
        cellModel3.msg = "Fail To WIFI Fix"
        cellModel3.isOn = dataModel.failToWIFIFix
        section1List.append(cellModel3)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 5
        cellModel1.msg = "In Bluetooth Fix"
        cellModel1.isOn = dataModel.inBluetoothFix
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 6
        cellModel2.msg = "BT Fix Successful"
        cellModel2.isOn = dataModel.btFixSuccessful
        section2List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 7
        cellModel3.msg = "Fail To BT Fix"
        cellModel3.isOn = dataModel.failToBTFix
        section2List.append(cellModel3)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 8
        cellModel1.msg = "In GPS Fix"
        cellModel1.isOn = dataModel.inGPSFix
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 9
        cellModel2.msg = "GPS Fix successful"
        cellModel2.isOn = dataModel.gpsFixSuccessful
        section3List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 10
        cellModel3.msg = "Fail To GPS Fix"
        cellModel3.isOn = dataModel.failToGPSFix
        section3List.append(cellModel3)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Indicator Settings"
        rightButton.setImage(MKBGSwiftResource.icon(name: "bg_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    // MARK: - Private method

    private func cellModel(at indexPath: IndexPath) -> MKSwiftTextSwitchCellModel {
        if indexPath.section == 0 {
            return section0List[indexPath.row]
        }
        if indexPath.section == 1 {
            return section1List[indexPath.row]
        }
        if indexPath.section == 2 {
            return section2List[indexPath.row]
        }
        return section3List[indexPath.row]
    }
}

// MARK: - UITableViewDelegate
extension MKBGSwiftIndicatorSettingsController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKBGSwiftIndicatorSettingsController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        4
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
        return section3List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = cellModel(at: indexPath)
        cell.delegate = self
        return cell
    }
}

// MARK: - mk_textSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKBGSwiftIndicatorSettingsController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Tamper
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            dataModel.tamper = isOn
            return
        }
        if index == 1 {
            //Low-power
            let cellModel = section0List[1]
            cellModel.isOn = isOn
            dataModel.lowPower = isOn
            return
        }
        if index == 2 {
            //In WIFI Fix
            let cellModel = section1List[0]
            cellModel.isOn = isOn
            dataModel.inWIFIFix = isOn
            return
        }
        if index == 3 {
            //WIFI Fix Successful
            let cellModel = section1List[1]
            cellModel.isOn = isOn
            dataModel.wifiFixSuccessful = isOn
            return
        }
        if index == 4 {
            //Fail To WIFI Fix
            let cellModel = section1List[2]
            cellModel.isOn = isOn
            dataModel.failToWIFIFix = isOn
            return
        }
        if index == 5 {
            //In Bluetooth Fix
            let cellModel = section2List[0]
            cellModel.isOn = isOn
            dataModel.inBluetoothFix = isOn
            return
        }
        if index == 6 {
            //BT Fix Successful
            let cellModel = section2List[1]
            cellModel.isOn = isOn
            dataModel.btFixSuccessful = isOn
            return
        }
        if index == 7 {
            //Fail To BT Fix
            let cellModel = section2List[2]
            cellModel.isOn = isOn
            dataModel.failToBTFix = isOn
            return
        }
        if index == 8 {
            //In GPS Fix
            let cellModel = section3List[0]
            cellModel.isOn = isOn
            dataModel.inGPSFix = isOn
            return
        }
        if index == 9 {
            //GPS Fix successful
            let cellModel = section3List[1]
            cellModel.isOn = isOn
            dataModel.gpsFixSuccessful = isOn
            return
        }
        if index == 10 {
            //Fail To GPS Fix
            let cellModel = section3List[2]
            cellModel.isOn = isOn
            dataModel.failToGPSFix = isOn
            return
        }
    }
}

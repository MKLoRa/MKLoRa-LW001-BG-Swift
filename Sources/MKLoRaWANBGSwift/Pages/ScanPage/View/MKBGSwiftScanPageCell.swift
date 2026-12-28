//
//  MKBGSwiftScanPageCell.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Delegate

/// 对应 OC `MKBGScanPageCellDelegate`
public protocol MKBGSwiftScanPageCellDelegate: AnyObject {

    /// 连接按钮点击事件
    /// - Parameter index: 当前 cell 的 row
    func bg_scanCellConnectButtonPressed(_ index: Int)
}

// MARK: - Cell

public class MKBGSwiftScanPageCell: MKSwiftBaseCell {

    public var dataModel: MKBGSwiftScanPageModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKBGSwiftScanPageCellDelegate?

    private let offset_X: CGFloat = 15
    private let rssiIconWidth: CGFloat = 20
    private let rssiIconHeight: CGFloat = 14
    private let connectButtonWidth: CGFloat = 80
    private let connectButtonHeight: CGFloat = 30
    private let batteryIconWidth: CGFloat = 22
    private let batteryIconHeight: CGFloat = 12

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBGSwiftScanPageCell {
        let identifier = "MKBGSwiftScanPageCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBGSwiftScanPageCell {

            return cell

        }

        return MKBGSwiftScanPageCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(rssiIcon)
        contentView.addSubview(rssiLabel)
        contentView.addSubview(deviceNameLabel)
        contentView.addSubview(macLabel)
        contentView.addSubview(connectButton)
        contentView.addSubview(batteryIcon)
        contentView.addSubview(batteryLabel)
        contentView.addSubview(txPowerLabel)
        contentView.addSubview(timeLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        rssiIcon.snp.remakeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(10)
            make.width.equalTo(rssiIconWidth)
            make.height.equalTo(rssiIconHeight)
        }
        rssiLabel.snp.remakeConstraints { make in
            make.centerX.equalTo(rssiIcon)
            make.width.equalTo(40)
            make.top.equalTo(rssiIcon.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        connectButton.snp.remakeConstraints { make in
            make.right.equalTo(-offset_X)
            make.width.equalTo(connectButtonWidth)
            make.top.equalTo(5)
            make.height.equalTo(connectButtonHeight)
        }
        deviceNameLabel.snp.remakeConstraints { make in
            make.left.equalTo(rssiIcon.snp.right).offset(15)
            make.centerY.equalTo(rssiIcon)
            make.right.equalTo(connectButton.snp.left).offset(-8)
            make.height.equalTo(deviceNameLabel.font.lineHeight)
        }
        macLabel.snp.remakeConstraints { make in
            make.left.equalTo(deviceNameLabel)
            make.right.equalTo(connectButton.snp.left).offset(-5)
            make.top.equalTo(deviceNameLabel.snp.bottom).offset(3)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        batteryIcon.snp.remakeConstraints { make in
            make.left.equalTo(20)
            make.width.equalTo(batteryIconWidth)
            make.top.equalTo(macLabel.snp.bottom).offset(5)
            make.height.equalTo(batteryIconHeight)
        }
        batteryLabel.snp.remakeConstraints { make in
            make.centerX.equalTo(batteryIcon)
            make.width.equalTo(50)
            make.top.equalTo(batteryIcon.snp.bottom).offset(2)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        txPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(deviceNameLabel)
            make.right.equalTo(connectButton.snp.left).offset(-5)
            make.centerY.equalTo(batteryIcon.snp.bottom)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        timeLabel.snp.remakeConstraints { make in
            make.left.equalTo(connectButton)
            make.width.equalTo(connectButton)
            make.centerY.equalTo(txPowerLabel)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
    }

    // MARK: - event method

    @objc private func connectButtonPressed() {
        delegate?.bg_scanCellConnectButtonPressed(dataModel?.index ?? 0)
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        //顶部
        rssiLabel.text = "\(dataModel.rssi)dBm"
        deviceNameLabel.text = (MKValid.isStringValid(dataModel.deviceName) ? dataModel.deviceName : "N/A")
        macLabel.text = "MAC: " + (MKValid.isStringValid(dataModel.macAddress) ? dataModel.macAddress : "N/A")
        timeLabel.text = dataModel.scanTime
        batteryLabel.text = (dataModel.lowBattery ? "Low" : "Full")
        txPowerLabel.text = "Tx Power:  " + "\(dataModel.txPower.intValue)" + "dBm"
        connectButton.isHidden = !dataModel.connectable

        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var rssiIcon: UIImageView = {
        let rssiIcon = UIImageView()
        rssiIcon.image = MKBGSwiftResource.icon(name: "bg_scan_rssiIcon")
        return rssiIcon
    }()

    private lazy var rssiLabel: UILabel = {
        let rssiLabel = UILabel()
        rssiLabel.textColor = MKColor.rgb(102, 102, 102)
        rssiLabel.textAlignment = .center
        rssiLabel.font = MKFont.font(10)
        return rssiLabel
    }()

    private lazy var deviceNameLabel: UILabel = {
        let deviceNameLabel = UILabel()
        deviceNameLabel.textAlignment = .left
        deviceNameLabel.font = MKFont.font(15)
        deviceNameLabel.textColor = MKColor.defaultText
        return deviceNameLabel
    }()

    private lazy var macLabel = createLabel(with: MKFont.font(12))

    private lazy var connectButton: UIButton = {
        let connectButton = UIButton(type: .custom)
        connectButton.backgroundColor = MKColor.navBar
        connectButton.setTitle("CONNECT", for: .normal)
        connectButton.setTitleColor(.white, for: .normal)
        connectButton.titleLabel?.font = MKFont.font(15)
        connectButton.layer.masksToBounds = true
        connectButton.layer.cornerRadius = 10
        connectButton.addTarget(self, action: #selector(connectButtonPressed), for: .touchUpInside)
        return connectButton
    }()

    private lazy var timeLabel: UILabel = {
        let timeLabel = UILabel()
        timeLabel.textColor = MKColor.defaultText
        timeLabel.textAlignment = .center
        timeLabel.font = MKFont.font(10)
        timeLabel.text = "N/A"
        return timeLabel
    }()

    private lazy var batteryIcon: UIImageView = {
        let batteryIcon = UIImageView()
        batteryIcon.image = MKBGSwiftResource.icon(name: "bg_scan_batteryIcon")
        return batteryIcon
    }()

    private lazy var batteryLabel: UILabel = {
        let batteryLabel = createLabel(with: MKFont.font(10))
        batteryLabel.textAlignment = .center
        return batteryLabel
    }()

    private lazy var txPowerLabel: UILabel = {
        let txPowerLabel = UILabel()
        txPowerLabel.textColor = MKColor.defaultText
        txPowerLabel.font = MKFont.font(12)
        txPowerLabel.textAlignment = .left
        return txPowerLabel
    }()

    private func createLabel(with font: UIFont) -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.rgb(102, 102, 102)
        label.textAlignment = .left
        label.font = font
        return label
    }
}

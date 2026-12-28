//
//  MKBGSwiftBroadcastTxPowerCell.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

public class MKBGSwiftBroadcastTxPowerCellModel {

    /// Tx Power 档位索引
    public var txPowerValue: Int = 6

    public init() {}
}

// MARK: - Protocol

public protocol MKBGSwiftBroadcastTxPowerCellDelegate: AnyObject {

    /// slider 值发生改变
    /// - Parameter txPower: 当前 Tx Power 档位索引
    func bg_txPowerValueChanged(_ txPower: Int)
}

// MARK: - Cell

public class MKBGSwiftBroadcastTxPowerCell: MKSwiftBaseCell {

    public var dataModel: MKBGSwiftBroadcastTxPowerCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKBGSwiftBroadcastTxPowerCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBGSwiftBroadcastTxPowerCell {
        let identifier = "MKBGSwiftBroadcastTxPowerCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBGSwiftBroadcastTxPowerCell {
            return cell
        }

        return MKBGSwiftBroadcastTxPowerCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Lifecycle

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(noteLabel)
        contentView.addSubview(valueLabel)
        contentView.addSubview(slider)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(10)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        noteLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(msgLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        slider.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(valueLabel.snp.left).offset(-5)
            make.top.equalTo(noteLabel.snp.bottom).offset(10)
            make.height.equalTo(10)
        }
        valueLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(slider.snp.centerY)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    // MARK: - event method

    @objc private func txPowerSliderValueChanged() {
        let txPower = Int(slider.value)
        valueLabel.text = txPowerValueText(slider.value)
        delegate?.bg_txPowerValueChanged(txPower)
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        slider.value = Float(dataModel.txPowerValue)
        valueLabel.text = txPowerValueText(slider.value)
    }

    // MARK: - private method

    private func txPowerValueText(_ sliderValue: Float) -> String {
        if sliderValue >= 0 && sliderValue < 1 {
            return "-40dBm"
        }
        if sliderValue >= 1 && sliderValue < 2 {
            return "-20dBm"
        }
        if sliderValue >= 2 && sliderValue < 3 {
            return "-16dBm"
        }
        if sliderValue >= 3 && sliderValue < 4 {
            return "-12dBm"
        }
        if sliderValue >= 4 && sliderValue < 5 {
            return "-8dBm"
        }
        if sliderValue >= 5 && sliderValue < 6 {
            return "-4dBm"
        }
        if sliderValue >= 6 && sliderValue < 7 {
            return "0dBm"
        }
        if sliderValue >= 7 && sliderValue < 8 {
            return "2dBm"
        }
        if sliderValue >= 8 && sliderValue < 9 {
            return "3dBm"
        }
        if sliderValue >= 9 && sliderValue < 10 {
            return "4dBm"
        }
        if sliderValue >= 10 && sliderValue < 11 {
            return "5dBm"
        }
        if sliderValue >= 11 && sliderValue < 12 {
            return "6dBm"
        }
        if sliderValue >= 12 && sliderValue < 13 {
            return "7dBm"
        }
        return "8dBm"
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        msgLabel.textColor = MKColor.defaultText
        msgLabel.text = "Tx Power"
        return msgLabel
    }()

    private lazy var noteLabel: UILabel = {
        let noteLabel = UILabel()
        noteLabel.font = MKFont.font(13)
        noteLabel.textColor = MKColor.rgb(223, 223, 223)
        noteLabel.textAlignment = .left
        noteLabel.text = "(-40,-20,-16,-12,-8,-4,0,+2,+3,+4,+5,+6,+7,+8)"
        return noteLabel
    }()

    private lazy var slider: MKSwiftSlider = {
        let slider = MKSwiftSlider()
        slider.maximumValue = 13
        slider.minimumValue = 0
        slider.value = 6
        slider.addTarget(self, action: #selector(txPowerSliderValueChanged), for: .valueChanged)
        return slider
    }()

    private lazy var valueLabel: UILabel = {
        let valueLabel = UILabel()
        valueLabel.textColor = MKColor.defaultText
        valueLabel.textAlignment = .left
        valueLabel.font = MKFont.font(11)
        valueLabel.text = "0dBm"
        return valueLabel
    }()
}

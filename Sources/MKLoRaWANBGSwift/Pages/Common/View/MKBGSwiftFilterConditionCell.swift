//
//  MKBGSwiftFilterConditionCell.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

public class MKBGSwiftFilterConditionCellModel {

    public var conditionIndex: Int = 0

    /// 当前按钮是否可用
    public var enable: Bool = false

    public init() {}
}

// MARK: - Protocol

public protocol MKBGSwiftFilterConditionCellDelegate: AnyObject {

    /// 关于发生改变
    /// - Parameter conditionIndex: 0:And,1:Or
    func bg_filterConditionsChanged(_ conditionIndex: Int)
}

// MARK: - Cell

public class MKBGSwiftFilterConditionCell: MKSwiftBaseCell {

    public var dataModel: MKBGSwiftFilterConditionCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKBGSwiftFilterConditionCellDelegate?

    private let leftMsgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        label.textAlignment = .left
        label.text = "Filter Condition  A"
        return label
    }()

    private let rightMsgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        label.textAlignment = .right
        label.text = "Filter Condition  B"
        return label
    }()

    private lazy var centerButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("And", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = MKColor.navBar
        button.titleLabel?.font = MKFont.font(14)
        button.addTarget(self, action: #selector(centerButtonPressed), for: .touchUpInside)
        return button
    }()

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBGSwiftFilterConditionCell {
        let identifier = "MKBGSwiftFilterConditionCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBGSwiftFilterConditionCell {
            return cell
        }
        return MKBGSwiftFilterConditionCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(leftMsgLabel)
        contentView.addSubview(rightMsgLabel)
        contentView.addSubview(centerButton)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        leftMsgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(centerButton.snp.left).offset(-5)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(35)
        }
        rightMsgLabel.snp.remakeConstraints { make in
            make.left.equalTo(centerButton.snp.right).offset(5)
            make.right.equalTo(-15)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(35)
        }
        centerButton.snp.remakeConstraints { make in
            make.centerX.equalTo(contentView.snp.centerX)
            make.width.equalTo(50)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(35)
        }
    }

    // MARK: - event method

    @objc private func centerButtonPressed() {
        let dataList = ["And", "Or"]
        var index = 0
        for i in 0 ..< dataList.count where centerButton.titleLabel?.text == dataList[i] {
            index = i
            break
        }
        let pickView = MKSwiftPickerView()
        pickView.showPickView(with: dataList, selectedRow: index) { [weak self] currentRow in
            guard let self = self else { return }
            self.centerButton.setTitle(dataList[currentRow], for: .normal)
            self.delegate?.bg_filterConditionsChanged(currentRow)
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        let dataList = ["And", "Or"]
        centerButton.setTitle(dataList[dataModel.conditionIndex], for: .normal)
        centerButton.isEnabled = dataModel.enable
        centerButton.backgroundColor = (dataModel.enable ? MKColor.navBar : UIColor.gray)
        centerButton.setTitleColor((dataModel.enable ? .white : MKColor.defaultText), for: .normal)
    }
}

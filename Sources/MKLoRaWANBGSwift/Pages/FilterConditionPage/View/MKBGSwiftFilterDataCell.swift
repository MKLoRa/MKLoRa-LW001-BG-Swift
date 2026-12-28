//
//  MKBGSwiftFilterDataCell.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

public enum MKBGSwiftFilterDataCellType: Int {
    case normal
    case double
}

public class MKBGSwiftFilterDataCellModel {

    public var index: Int = 0

    public var msg: String = ""

    public var contentColor: UIColor = .white

    public var switchEnable: Bool = true

    public var enabled: Bool = true

    public var isOn: Bool = false

    /// 白名单是否选中
    public var selected: Bool = false

    public var cellType: MKBGSwiftFilterDataCellType = .normal

    public var textFieldValue: String = ""

    public var textFieldPlaceholder: String = ""

    public var textFieldType: MKSwiftTextFieldType = .normal

    public var maxLength: Int = 0

    public var leftTextFieldValue: String = ""

    public var rightTextFieldValue: String = ""

    public init() {}
}

// MARK: - Protocol

public protocol MKBGSwiftFilterDataCellDelegate: AnyObject {

    /// 顶部开关状态发生改变
    func bg_filterSwitchStatusChanged(_ isOn: Bool, index: Int)

    /// 白名单按钮点击事件
    func bg_listButtonStateChanged(_ selected: Bool, index: Int)

    /// 单输入框内容发生改变
    func bg_filterTextFieldValueChanged(_ value: String, index: Int)

    /// 双输入框左侧内容发生改变
    func bg_leftFilterTextFieldValueChanged(_ value: String, index: Int)

    /// 双输入框右侧内容发生改变
    func bg_rightFilterTextFieldValueChanged(_ value: String, index: Int)
}

// MARK: - Cell

public class MKBGSwiftFilterDataCell: MKSwiftBaseCell {

    public var dataModel: MKBGSwiftFilterDataCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKBGSwiftFilterDataCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBGSwiftFilterDataCell {
        let identifier = "MKBGSwiftFilterDataCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBGSwiftFilterDataCell {
            return cell
        }

        return MKBGSwiftFilterDataCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(switchButton)
        contentView.addSubview(listButton)
        listButton.addSubview(selectedIconView)
        listButton.addSubview(buttonMsgLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(switchButton.snp.left).offset(-10)
            make.top.equalTo(15)
            make.height.equalTo(switchButton.snp.height)
        }
        switchButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.centerY.equalTo(msgLabel.snp.centerY)
            make.width.equalTo(45)
            make.height.equalTo(30)
        }
        listButton.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.top.equalTo(msgLabel.snp.bottom).offset(10)
            make.width.equalTo(120)
            make.height.equalTo(30)
        }
        selectedIconView.snp.remakeConstraints { make in
            make.left.equalTo(2)
            make.width.equalTo(15)
            make.centerY.equalTo(listButton.snp.centerY)
            make.height.equalTo(15)
        }
        buttonMsgLabel.snp.remakeConstraints { make in
            make.left.equalTo(selectedIconView.snp.right).offset(3)
            make.right.equalTo(-5)
            make.centerY.equalTo(listButton.snp.centerY)
            make.height.equalTo(listButton.snp.height)
        }
    }

    // MARK: - event method

    @objc private func switchButtonPressed() {
        switchButton.isSelected = !switchButton.isSelected
        updateSwitchImage()
        updateSubViewsHidden()
        delegate?.bg_filterSwitchStatusChanged(switchButton.isSelected, index: dataModel?.index ?? 0)
    }

    @objc private func listButtonPressed() {
        listButton.isSelected = !listButton.isSelected
        updateSelectedIcon()
        delegate?.bg_listButtonStateChanged(listButton.isSelected, index: dataModel?.index ?? 0)
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        contentView.backgroundColor = dataModel.contentColor
        msgLabel.text = dataModel.msg
        switchButton.isEnabled = dataModel.switchEnable
        switchButton.isSelected = dataModel.isOn
        updateSwitchImage()
        listButton.isSelected = dataModel.selected
        listButton.isEnabled = dataModel.enabled
        updateSelectedIcon()

        normalView.removeFromSuperview()
        doubleView.removeFromSuperview()

        if dataModel.cellType == .double {
            doubleView.leftTextField.text = dataModel.leftTextFieldValue
            doubleView.rightTextField.text = dataModel.rightTextFieldValue
            contentView.addSubview(doubleView)
            doubleView.snp.remakeConstraints { make in
                make.left.equalTo(0)
                make.right.equalTo(0)
                make.top.equalTo(listButton.snp.bottom).offset(10)
                make.height.equalTo(35)
            }
        } else {
            normalView.textField.textType = dataModel.textFieldType
            normalView.textField.maxLength = dataModel.maxLength
            normalView.textField.placeholder = dataModel.textFieldPlaceholder
            normalView.textField.text = dataModel.textFieldValue
            contentView.addSubview(normalView)
            normalView.snp.remakeConstraints { make in
                make.left.equalTo(15)
                make.right.equalTo(-15)
                make.top.equalTo(listButton.snp.bottom).offset(10)
                make.height.equalTo(35)
            }
        }

        updateSubViewsHidden()
    }

    private func updateSwitchImage() {
        let image = switchButton.isSelected
            ? moduleIcon(name: "mk_swift_switchSelectedIcon")
            : moduleIcon(name: "mk_swift_switchUnselectedIcon")
        switchButton.setImage(image, for: .normal)
    }

    private func updateSelectedIcon() {
        let imageName = listButton.isSelected ? "bg_envirnmentnSelectedIcon" : "bg_envirnmentnUnselectedIcon"
        selectedIconView.image = MKBGSwiftResource.icon(name: imageName)
    }

    private func updateSubViewsHidden() {
        normalView.isHidden = !switchButton.isSelected
        doubleView.isHidden = !switchButton.isSelected
        listButton.isHidden = !switchButton.isSelected
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        msgLabel.textColor = MKColor.defaultText
        msgLabel.numberOfLines = 0
        return msgLabel
    }()

    private lazy var switchButton: UIButton = {
        let switchButton = UIButton(type: .custom)
        switchButton.setImage(moduleIcon(name: "mk_swift_switchUnselectedIcon"), for: .normal)
        switchButton.addTarget(self, action: #selector(switchButtonPressed), for: .touchUpInside)
        return switchButton
    }()

    private lazy var selectedIconView: UIImageView = {
        let selectedIconView = UIImageView()
        selectedIconView.image = MKBGSwiftResource.icon(name: "bg_envirnmentnUnselectedIcon")
        selectedIconView.contentMode = .scaleAspectFit
        return selectedIconView
    }()

    private lazy var buttonMsgLabel: UILabel = {
        let buttonMsgLabel = UILabel()
        buttonMsgLabel.textAlignment = .left
        buttonMsgLabel.font = MKFont.font(13)
        buttonMsgLabel.textColor = MKColor.defaultText
        buttonMsgLabel.text = "Whitelist"
        return buttonMsgLabel
    }()

    private lazy var listButton: UIControl = {
        let listButton = UIControl()
        listButton.addTarget(self, action: #selector(listButtonPressed), for: .touchUpInside)
        return listButton
    }()

    private lazy var normalView: MKBGSwiftFilterNormalTextView = {
        let view = MKBGSwiftFilterNormalTextView()
        view.textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.delegate?.bg_filterTextFieldValueChanged(text, index: self.dataModel?.index ?? 0)
        }
        return view
    }()

    private lazy var doubleView: MKBGSwiftFilterDoubleTextView = {
        let view = MKBGSwiftFilterDoubleTextView()
        view.leftTextField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            guard let dataModel = self.dataModel, dataModel.cellType == .double else { return }
            self.delegate?.bg_leftFilterTextFieldValueChanged(text, index: dataModel.index)
        }
        view.rightTextField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            guard let dataModel = self.dataModel, dataModel.cellType == .double else { return }
            self.delegate?.bg_rightFilterTextFieldValueChanged(text, index: dataModel.index)
        }
        return view
    }()
}

// MARK: - 单输入框

private class MKBGSwiftFilterNormalTextView: UIView {

    lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftUIAdaptor.createTextField(placeholder: "",
                                                         textType: .normal,
                                                         maxLen: 0)
        textField.font = MKFont.font(13)
        return textField
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        layer.masksToBounds = true
        layer.borderWidth = 0.5
        layer.borderColor = MKColor.rgb(222, 222, 222).cgColor
        addSubview(textField)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        textField.snp.remakeConstraints { make in
            make.left.right.top.bottom.equalToSuperview()
        }
    }
}

// MARK: - 双输入框

private class MKBGSwiftFilterDoubleTextView: UIView {

    private lazy var fromLabel: UILabel = {
        let fromLabel = UILabel()
        fromLabel.textColor = MKColor.defaultText
        fromLabel.font = MKFont.font(13)
        fromLabel.textAlignment = .left
        fromLabel.text = "From"
        return fromLabel
    }()

    private lazy var toLabel: UILabel = {
        let toLabel = UILabel()
        toLabel.textColor = MKColor.defaultText
        toLabel.font = MKFont.font(13)
        toLabel.textAlignment = .left
        toLabel.text = "To"
        return toLabel
    }()

    lazy var leftTextField: MKSwiftTextField = {
        let textField = MKSwiftUIAdaptor.createTextField(placeholder: "0~65535",
                                                         textType: .realNumberOnly,
                                                         maxLen: 5)
        textField.font = MKFont.font(13)
        return textField
    }()

    lazy var rightTextField: MKSwiftTextField = {
        let textField = MKSwiftUIAdaptor.createTextField(placeholder: "0~65535",
                                                         textType: .realNumberOnly,
                                                         maxLen: 5)
        textField.font = MKFont.font(13)
        return textField
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(fromLabel)
        addSubview(leftTextField)
        addSubview(toLabel)
        addSubview(rightTextField)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        fromLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(40)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        leftTextField.snp.remakeConstraints { make in
            make.left.equalTo(fromLabel.snp.right).offset(10)
            make.width.equalTo(90)
            make.centerY.equalToSuperview()
            make.height.equalTo(superview?.snp.height ?? 35)
        }
        toLabel.snp.remakeConstraints { make in
            make.left.equalTo(leftTextField.snp.right).offset(15)
            make.width.equalTo(40)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        rightTextField.snp.remakeConstraints { make in
            make.left.equalTo(toLabel.snp.right).offset(10)
            make.width.equalTo(90)
            make.centerY.equalToSuperview()
            make.height.equalTo(superview?.snp.height ?? 35)
        }
    }
}

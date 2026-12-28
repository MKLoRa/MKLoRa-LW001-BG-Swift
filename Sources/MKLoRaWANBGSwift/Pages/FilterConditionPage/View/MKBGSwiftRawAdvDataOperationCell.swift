//
//  MKBGSwiftRawAdvDataOperationCell.swift
//  MKLoRaWANBGSwift
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

public class MKBGSwiftRawAdvDataOperationCellModel {

    public var msg: String = ""

    public var contentColor: UIColor = .white

    public var enabled: Bool = true

    public var switchEnable: Bool = true

    public var isOn: Bool = false

    /// 白名单是否选中
    public var selected: Bool = false

    public init() {}
}

// MARK: - Protocol

public protocol MKBGSwiftRawAdvDataOperationCellDelegate: AnyObject {

    /// +号按钮点击事件
    func bg_rawAdvDataOperationAdd()

    /// -号按钮点击事件
    func bg_rawAdvDataOperationSub()

    /// 开关状态发生改变
    func bg_rawAdvDataOperationSwitchStatusChanged(_ isOn: Bool)

    /// 白名单按钮点击事件
    func bg_rawAdvDataOperationWhiteListButtonSelected(_ selected: Bool)
}

// MARK: - Cell

public class MKBGSwiftRawAdvDataOperationCell: MKSwiftBaseCell {

    public var dataModel: MKBGSwiftRawAdvDataOperationCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKBGSwiftRawAdvDataOperationCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBGSwiftRawAdvDataOperationCell {
        let identifier = "MKBGSwiftRawAdvDataOperationCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBGSwiftRawAdvDataOperationCell {
            return cell
        }

        return MKBGSwiftRawAdvDataOperationCell(style: .default, reuseIdentifier: identifier)
    }

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(switchButton)
        contentView.addSubview(subButton)
        contentView.addSubview(addButton)
        contentView.addSubview(listButton)
        listButton.addSubview(selectedIconView)
        listButton.addSubview(buttonMsgLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        switchButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.top.equalTo(10)
            make.height.equalTo(30)
        }
        subButton.snp.remakeConstraints { make in
            make.right.equalTo(switchButton.snp.left).offset(-10)
            make.width.equalTo(40)
            make.centerY.equalTo(switchButton.snp.centerY)
            make.height.equalTo(30)
        }
        addButton.snp.remakeConstraints { make in
            make.right.equalTo(subButton.snp.left).offset(-10)
            make.width.equalTo(40)
            make.centerY.equalTo(switchButton.snp.centerY)
            make.height.equalTo(30)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(addButton.snp.left).offset(-10)
            make.centerY.equalTo(switchButton.snp.centerY)
            make.height.equalTo(MKFont.font(15).lineHeight)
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
        updateSubViews()
        delegate?.bg_rawAdvDataOperationSwitchStatusChanged(switchButton.isSelected)
    }

    @objc private func addButtonPressed() {
        delegate?.bg_rawAdvDataOperationAdd()
    }

    @objc private func subButtonPressed() {
        delegate?.bg_rawAdvDataOperationSub()
    }

    @objc private func listButtonPressed() {
        listButton.isSelected = !listButton.isSelected
        updateSelectedIcon()
        delegate?.bg_rawAdvDataOperationWhiteListButtonSelected(listButton.isSelected)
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
        updateSubViews()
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

    private func updateSubViews() {
        // 当开关关闭的时候，隐藏三个按钮
        subButton.isHidden = !switchButton.isSelected
        addButton.isHidden = !switchButton.isSelected
        listButton.isHidden = !switchButton.isSelected
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        msgLabel.numberOfLines = 0
        return msgLabel
    }()

    private lazy var switchButton: UIButton = {
        let switchButton = UIButton(type: .custom)
        switchButton.setImage(moduleIcon(name: "mk_swift_switchUnselectedIcon"), for: .normal)
        switchButton.addTarget(self, action: #selector(switchButtonPressed), for: .touchUpInside)
        return switchButton
    }()

    private lazy var addButton: UIButton = {
        let addButton = UIButton(type: .custom)
        addButton.setImage(moduleIcon(name: "mk_swift_addIcon"), for: .normal)
        addButton.addTarget(self, action: #selector(addButtonPressed), for: .touchUpInside)
        return addButton
    }()

    private lazy var subButton: UIButton = {
        let subButton = UIButton(type: .custom)
        subButton.setImage(moduleIcon(name: "mk_swift_subIcon"), for: .normal)
        subButton.addTarget(self, action: #selector(subButtonPressed), for: .touchUpInside)
        return subButton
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
}

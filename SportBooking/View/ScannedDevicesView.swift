//
//  ScannedDevicesView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/23.
//

import UIKit
import SnapKit

class ScannedDevicesView: UIView {
    private lazy var startButton = makeButton(title: "重新搜索", action: #selector(actionStart))
    private lazy var stopButton = makeButton(title: "停止搜索", action: #selector(actionStop))
    private lazy var closeButton = makeButton(title: "关闭", action: #selector(actionClose))
    private lazy var collectionView = makeCollectionView()
    private lazy var connectButton = makeButton(title: "连接", action: #selector(actionConnect))
    private lazy var clearCacheButton = makeButton(title: "清除缓存设备", action: #selector(actionClearCacheDevice))

    var connectAction: (() -> Void)?
    
    override init(frame: CGRect) {
        let screenSize = UIScreen.main.bounds.size
        let width: CGFloat = screenSize.width - 32
        let height: CGFloat = screenSize.height - 128
        let frame = CGRect(x: (screenSize.width - width) * 0.5, y: (screenSize.height - height) * 0.5, width: width, height: height)
        
        super.init(frame: frame)
        
        setup()
        createUI()
        
        BluetoothManager.shared.startScan()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
            startButton.layer.borderColor = UIColor.systemGreen.cgColor
            stopButton.layer.borderColor = UIColor.systemGreen.cgColor
        }
    }
    
    private func setup() {
        backgroundColor = .tertiarySystemBackground
        layer.cornerRadius = 8
        
        NotificationCenter.default.addObserver(self, selector: #selector(onPeripheralsUpdated), name: .PeripheralsUpdated, object: nil)
    }
    
    private func createUI() {
        addSubview(startButton)
        addSubview(stopButton)
        addSubview(closeButton)
        addSubview(collectionView)
        
        connectButton.backgroundColor = .systemGreen
        connectButton.layer.borderColor = nil
        connectButton.layer.borderWidth = 0
        connectButton.tintColor = .white
        addSubview(connectButton)
        
        addSubview(clearCacheButton)
        
        startButton.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.top.equalTo(16)
            make.width.equalTo(88)
            make.height.equalTo(40)
        }
        
        stopButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(16)
            make.width.equalTo(88)
            make.height.equalTo(40)
        }
        
        closeButton.snp.makeConstraints { make in
            make.trailing.equalTo(-16)
            make.top.equalTo(16)
            make.width.equalTo(88)
            make.height.equalTo(40)
        }
        
        collectionView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.top.equalTo(72)
        }
        
        connectButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(-68)
            make.top.equalTo(collectionView.snp.bottom).offset(16)
            make.bottom.equalTo(-16)
            make.width.equalTo(120)
            make.height.equalTo(40)
        }
        
        clearCacheButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(68)
            make.top.equalTo(collectionView.snp.bottom).offset(16)
            make.bottom.equalTo(-16)
            make.width.equalTo(120)
            make.height.equalTo(40)
        }
    }
    
    @discardableResult
    static func show() -> ScannedDevicesView {
        
        let screenSize = UIScreen.main.bounds.size
        let width: CGFloat = screenSize.width - 32
        let height: CGFloat = screenSize.height - 128
        let frame = CGRect(x: (screenSize.width - width) * 0.5, y: (screenSize.height - height) * 0.5, width: width, height: height)
        
        
        let view = ScannedDevicesView(frame: frame)
        
        if let window = UIWindow.hudkeyWindow {
            view.popup(inView: window, position: .center, tapBackgroundClose: false)
        }
        
        return view
    }
    
    @objc func hide() {
        close()
    }
    
    private func makeButton(title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.layer.cornerRadius = 8
        button.layer.borderColor = UIColor.systemGreen.cgColor
        button.layer.borderWidth = 1
        button.tintColor = .systemGreen
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitle(title, for: .normal)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }
    
    private func makeCollectionView() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: bounds.width - 16, height: 72)
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 0, left: 8, bottom: 8, right: 8)
        
        let collectionView = UICollectionView.defaultCollectionView(layout: layout)
        collectionView.alwaysBounceVertical = true
        
        collectionView.register(ScannedDeviceCell.self, forCellWithReuseIdentifier: "ScannedDeviceCell")
        collectionView.dataSource = self
        
        return collectionView
    }
    
    @objc private func actionStart() {
        BluetoothManager.shared.selectedPeripheral = nil
        BluetoothManager.shared.clearPeripherals()
        
        BluetoothManager.shared.stopScan()
        BluetoothManager.shared.startScan()
    }
    
    @objc private func actionStop() {
        BluetoothManager.shared.stop()
        
        hide()
    }
    
    @objc private func actionClose() {
        hide()
    }
    
    @objc private func actionConnect() {
        if collectionView.indexPathsForSelectedItems?.isEmpty ?? true {
            HUD.show(status: .none, subtitle: "请选择要连接的设备")
            return
        }
        
        hide()
        BluetoothManager.shared.selectedPeripheral = BluetoothManager.shared.peripherals[collectionView.indexPathsForSelectedItems![0].item]
        connectAction?()
    }
    
    @objc private func actionClearCacheDevice() {
        BluetoothManager.shared.clearCacheDevice()
    }
    
    @objc private func onPeripheralsUpdated(_ notification: Notification) {
        let preripheral = notification.object as? Peripheral
        if preripheral != nil {
            collectionView.insertItems(at: [IndexPath(item: BluetoothManager.shared.peripherals.count - 1, section: 0)])
        } else {
            collectionView.reloadData()
        }
    }
}

extension ScannedDevicesView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return BluetoothManager.shared.peripherals.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ScannedDeviceCell", for: indexPath) as! ScannedDeviceCell
        cell.peripheral = BluetoothManager.shared.peripherals[indexPath.item]
        cell.checkAction = { [weak self, weak cell] isChecked in
            cell?.selectFromCheck = true
            self?.collectionView.selectItem(at: indexPath, animated: true, scrollPosition: [])
            cell?.selectFromCheck = false
        }
        return cell
    }
}

class ScannedDeviceCell: UICollectionViewCell {
    private lazy var checkButton = makeCheckButton()
    private lazy var nameLabel = makeNameLabel()
    private lazy var rssiLabel = makeRssiLabel()
    private lazy var deviceIdLabel = makeDeviceIdLabel()
    
    var peripheral: Peripheral! {
        didSet {
            nameLabel.text = peripheral.peripheral.name
            rssiLabel.text = "RSSI: \(peripheral.rssi)dBm"
            deviceIdLabel.text = "ID: " + peripheral.peripheral.identifier.uuidString
        }
    }
    var checkAction: ((Bool) -> Void)?
    var selectFromCheck = false
    override var isSelected: Bool {
        didSet {
            animateBorderColor(layer: layer, toColor: isSelected ? UIColor.systemGreen : UIColor.label)
            if !selectFromCheck {
                checkButton.isChecked = isSelected
            }
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        layer.cornerRadius = 4
        layer.borderColor = UIColor.label.cgColor
        layer.borderWidth = 1
        
        contentView.addSubview(checkButton)
        contentView.addSubview(nameLabel)
        contentView.addSubview(rssiLabel)
        contentView.addSubview(deviceIdLabel)
        
        checkButton.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.centerY.equalToSuperview()
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
        
        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(checkButton.snp.trailing)
            make.trailing.lessThanOrEqualTo(-8)
            make.top.equalTo(8)
        }
        
        rssiLabel.snp.makeConstraints { make in
            make.leading.equalTo(checkButton.snp.trailing)
            make.trailing.lessThanOrEqualTo(-8)
            make.top.equalTo(nameLabel.snp.bottom).offset(4)
        }
        
        deviceIdLabel.snp.makeConstraints { make in
            make.leading.equalTo(checkButton.snp.trailing)
            make.trailing.lessThanOrEqualTo(-8)
            make.top.equalTo(rssiLabel.snp.bottom).offset(4)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) {
            layer.borderColor = self.isSelected ? UIColor.systemGreen.cgColor : UIColor.label.cgColor
            checkButton.isChecked = isSelected
        }
    }
    
    private func makeCheckButton() -> RadioButton {
        let button = RadioButton(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        button.checkAction = { [weak self] isChecked in
            self?.checkAction?(isChecked)
        }
        return button
    }
    
    private func makeNameLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 16)
        return label
    }
    
    private func makeRssiLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 14)
        return label
    }
    
    private func makeDeviceIdLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 12)
        return label
    }
    
    private func animateBorderColor(layer: CALayer, toColor: UIColor) {
        let animation = CABasicAnimation(keyPath: "borderColor")
        animation.fromValue = layer.borderColor
        animation.toValue = toColor.cgColor
        animation.duration = 0.1
        layer.add(animation, forKey: "borderColor")
        layer.borderColor = toColor.cgColor
    }
}

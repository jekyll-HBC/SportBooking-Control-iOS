//
//  ControlView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/23.
//

import UIKit
import AVFoundation
import SnapKit

class ControlView: UIView {
    private lazy var plusMinusTipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .tertiaryLabel
        label.font = .systemFont(ofSize: 14)
        label.text = "长按【+】【-】可快速调整"
        return label
    }()
    private lazy var collectionView: UICollectionView = {
        let width = floor((UIScreen.main.bounds.width - 16) / CGFloat(items.count))
        horizontalLayout = width >= 160
        
        let layout = UICollectionViewFlowLayout()
        if horizontalLayout {
            layout.itemSize = CGSize(width: width, height: 16 + 60 + 8 + 18 + 4 + 16 + 16)
        } else {
            layout.itemSize = CGSize(width: width, height: 16 + 96 + 32 + 8 + 18 + 4 + 16 + 16)
        }
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.sectionInset = .zero
        
        let collectionView = UICollectionView.defaultCollectionView(layout: layout)
        collectionView.alwaysBounceVertical = false
        collectionView.alwaysBounceHorizontal = false
        collectionView.register(ControlItemCell.self, forCellWithReuseIdentifier: "ControlItemCell")
        collectionView.dataSource = self
        
        return collectionView
    }()
    private lazy var startButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 24
        button.layer.shadowColor = UIColor.systemGreen.withAlphaComponent(0.2).cgColor
        button.layer.shadowOffset = .zero
        button.layer.shadowOpacity = 1
        button.layer.shadowRadius = 8
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        button.setTitle("启动", for: .normal)
        button.addTarget(self, action: #selector(actionStart), for: .touchUpInside)
        return button
    }()
    private lazy var stopButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 24
        button.layer.shadowColor = UIColor.systemRed.withAlphaComponent(0.2).cgColor
        button.layer.shadowOffset = .zero
        button.layer.shadowOpacity = 1
        button.layer.shadowRadius = 8
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 20, weight: .medium)
        button.setTitle("停止", for: .normal)
        button.addTarget(self, action: #selector(actionStop), for: .touchUpInside)
        return button
    }()
    private lazy var acTitleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 14)
        label.text = "空调"
        return label
    }()
    private lazy var acOnButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 20
        button.layer.shadowColor = UIColor.systemGreen.withAlphaComponent(0.2).cgColor
        button.layer.shadowOffset = .zero
        button.layer.shadowOpacity = 1
        button.layer.shadowRadius = 8
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitle("开", for: .normal)
        button.addTarget(self, action: #selector(actionAcOn), for: .touchUpInside)
        return button
    }()
    private lazy var acOffButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemOrange
        button.layer.cornerRadius = 20
        button.layer.shadowColor = UIColor.systemOrange.withAlphaComponent(0.2).cgColor
        button.layer.shadowOffset = .zero
        button.layer.shadowOpacity = 1
        button.layer.shadowRadius = 8
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitle("关", for: .normal)
        button.addTarget(self, action: #selector(actionAcOff), for: .touchUpInside)
        return button
    }()
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 20
        button.layer.shadowColor = UIColor.systemRed.withAlphaComponent(0.2).cgColor
        button.layer.shadowOffset = .zero
        button.layer.shadowOpacity = 1
        button.layer.shadowRadius = 8
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitle("结束订单", for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    private lazy var leftTimeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .monospacedDigitSystemFont(ofSize: 18, weight: .medium)
        label.text = "剩余时间：00:00:00"
        return label
    }()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .tertiaryLabel
        label.font = .systemFont(ofSize: 14)
        label.text = "请您在订单结束前收好球，谢谢～"
        return label
    }()
    
    var onStart: (() -> Void)?
    var onStop: (() -> Void)?

    private lazy var paramsCollapseRow: UIControl = {
        let control = UIControl()
        control.backgroundColor = .systemBackground
        control.layer.cornerRadius = 10
        control.layer.borderWidth = 1
        control.layer.borderColor = UIColor.separator.cgColor
        control.addTarget(self, action: #selector(actionExpandParams), for: .touchUpInside)
        return control
    }()
    private lazy var paramsSummaryLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13)
        l.textColor = .secondaryLabel
        l.text = "当前参数"
        return l
    }()
    private lazy var paramsValueLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .medium)
        l.textColor = .label
        return l
    }()
    private lazy var paramsExpandIcon: UILabel = {
        let l = UILabel()
        l.text = "调整 ›"
        l.font = .systemFont(ofSize: 12, weight: .semibold)
        l.textColor = .systemBlue
        return l
    }()
    private(set) lazy var videoEntranceView: VideoEntranceView = {
        let v = VideoEntranceView()
        v.isHidden = true
        return v
    }()
    private var videoEntranceHeightConstraint: Constraint?

    private var items: [[String: AnyHashable]] = [
        ["key": "topRound", "name": "上轮速度", "min": 30, "max": 50, "step": 1, "value": 35],
        ["key": "bottomRound", "name": "下轮速度", "min": 30, "max": 50, "step": 1, "value": 30],
        ["key": "frequency", "name": "发球频率", "min": 1, "max": 9, "step": 1, "value": 5],
        ["key": "shortAngle", "name": "发球高度", "min": 25, "max": 55, "step": 1, "value": 45],
    ]
    private var horizontalLayout = false
    private var finsihTipPlaying = false
    private var stopTipShowing = false
    private var audioPlayer: AVAudioPlayer? = nil
    
    private var leftTime: TimeInterval = 0 {
        didSet {
            leftTimeLabel.textColor = leftTime <= OrderManager.finishTipDelta ? .systemRed : .label
            leftTimeLabel.text = "剩余时间：\(getTimeText(leftTime))"
            if abs(leftTime - OrderManager.finishTipDelta) < 2 {
                playFinishTipAudio()
            }
            if leftTime <= OrderManager.stopTipDelta {
                showStopTipVC()
            }
            if leftTime <= 0 {
                OrderManager.shared.started = false
            }
        }
    }
    
    // MARK: - Life cycle
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        createUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setup() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 4
        
        NotificationCenter.default.addObserver(self, selector: #selector(siteLeftTimeUpdated), name: .SiteLeftTimeUpdated, object: nil)

        updateParamsSummary()
    }
    
    // MARK: - Create UI
    
    private func createUI() {
        // Keep collectionView in hierarchy for data purposes, but hide it visually
        collectionView.isHidden = true
        plusMinusTipLabel.isHidden = true

        addSubview(collectionView)
        addSubview(startButton)
        addSubview(stopButton)
        addSubview(acTitleLabel)
        addSubview(acOnButton)
        addSubview(acOffButton)
        addSubview(closeButton)
        addSubview(leftTimeLabel)
        addSubview(tipLabel)

        // Collapsed summary row
        addSubview(paramsCollapseRow)
        paramsCollapseRow.addSubview(paramsSummaryLabel)
        paramsCollapseRow.addSubview(paramsValueLabel)
        paramsCollapseRow.addSubview(paramsExpandIcon)

        // Replay banner
        addSubview(videoEntranceView)

        // collectionView has zero-height (hidden) — keep constraints for data binding
        var height = 16 + 96 + 32 + 8 + 18 + 4 + 16 + 16
        if horizontalLayout {
            height = 16 + 60 + 8 + 18 + 4 + 16 + 16
        }
        collectionView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(0)
            make.height.equalTo(height)
        }

        paramsCollapseRow.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.equalTo(-12)
            make.top.equalTo(8)
            make.height.equalTo(52)
        }
        paramsSummaryLabel.snp.makeConstraints { make in
            make.leading.equalTo(14)
            make.top.equalTo(8)
        }
        paramsValueLabel.snp.makeConstraints { make in
            make.leading.equalTo(14)
            make.top.equalTo(paramsSummaryLabel.snp.bottom).offset(2)
            make.bottom.equalTo(-8)
        }
        paramsExpandIcon.snp.makeConstraints { make in
            make.trailing.equalTo(-14)
            make.centerY.equalToSuperview()
        }

        videoEntranceView.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.equalTo(-12)
            make.top.equalTo(paramsCollapseRow.snp.bottom).offset(8)
            videoEntranceHeightConstraint = make.height.equalTo(0).constraint
        }

        startButton.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.top.equalTo(videoEntranceView.snp.bottom).offset(8)
            make.height.equalTo(48)
        }

        stopButton.snp.makeConstraints { make in
            make.leading.equalTo(startButton.snp.trailing).offset(12)
            make.trailing.equalTo(-12)
            make.top.equalTo(videoEntranceView.snp.bottom).offset(8)
            make.width.equalTo(startButton)
            make.height.equalTo(48)
        }
        
        acTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.bottom.equalTo(-12)
            make.height.equalTo(40)
        }
        
        acOnButton.snp.makeConstraints { make in
            make.leading.equalTo(acTitleLabel.snp.trailing).offset(4)
            make.bottom.equalTo(-12)
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
        
        acOffButton.snp.makeConstraints { make in
            make.leading.equalTo(acOnButton.snp.trailing).offset(8)
            make.bottom.equalTo(-12)
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
        
        closeButton.snp.makeConstraints { make in
            make.trailing.equalTo(-12)
            make.bottom.equalTo(-12)
            make.width.equalTo(80)
            make.height.equalTo(40)
        }
        
        leftTimeLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(startButton.snp.bottom).offset(16)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(leftTimeLabel.snp.bottom).offset(4)
            make.bottom.equalTo(-8)
        }
    }
    
    // MARK: - Actions
    
    @objc func actionStart() {
        OrderManager.shared.started = true
        onStart?()
    }

    @objc func actionStop() {
        OrderManager.shared.started = false
        onStop?()
    }
    
    @objc private func actionAcOn() {
        requestControlAc(on: true)
    }

    @objc private func actionAcOff() {
        requestControlAc(on: false)
    }

    @objc private func actionExpandParams() {
        guard let vc = findViewController() else { return }
        let sheet = ParamSheetViewController(items: items) { [weak self] updatedItems in
            guard let self = self else { return }
            for (i, item) in updatedItems.enumerated() {
                self.items[i] = item
            }
            self.collectionView.reloadData()
            self.updateParamsSummary()
        }
        sheet.modalPresentationStyle = .pageSheet
        if #available(iOS 15.0, *) {
            if let detent = sheet.sheetPresentationController {
                detent.detents = [.medium()]
                detent.prefersGrabberVisible = true
            }
        }
        vc.present(sheet, animated: true)
    }

    private func updateParamsSummary() {
        let topRound    = items[0]["value"] as? Int ?? 0
        let bottomRound = items[1]["value"] as? Int ?? 0
        let frequency   = items[2]["value"] as? Int ?? 0
        let shortAngle  = items[3]["value"] as? Int ?? 0
        paramsValueLabel.text = "上轮\(topRound) · 下轮\(bottomRound) · 频率\(frequency) · 高度\(shortAngle)"
    }

    @objc private func actionClose() {
        let alertController = UIAlertController(title: "温馨提示", message: "订单还未到结束时间，确定提前结束订单？\n提前结束后，若在订单有效时间内重新验证订单，可继续使用。", preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "取消", style: .cancel))
        alertController.addAction(UIAlertAction(title: "确定", style: .default, handler: { _ in
            OrderManager.shared.siteTime = nil
            TrainingSessionManager.shared.reset()
            self.hideVideoEntrance()
        }))
        alertController.view.tintColor = UIColor(named: "AccentColor")
        findViewController()?.present(alertController, animated: true)
        AudioServicesPlaySystemSound(1123)
    }
    
    // MARK: - Networking
    
    private func requestControlAc(on: Bool) {
        if let siteTime = OrderManager.shared.siteTime {
            HUD.showLoading(progress: -1, subtitle: "加载中...", direction: .horizontal)
            Endpoint.updateOrderControlAc(reservationId: siteTime.reservation_id ?? "", siteId: siteTime.site._id, on: on) { error in
                if error == nil {
                    HUD.show(status: .success, subtitle: "请求成功", direction: .horizontal)
                } else {
                    HUD.show(status: .error, subtitle: error, direction: .horizontal)
                }
            }
        } else {
            HUD.show(status: .error, subtitle: "订单信息为空", direction: .horizontal)
        }
    }
    
    // MARK: - Notifications
    
    @objc private func siteLeftTimeUpdated(_ notification: Notification) {
        if let userInfo = notification.userInfo, let leftTime = userInfo["leftTime"] as? TimeInterval {
            self.leftTime = leftTime
        }
    }
    
    // MARK: - Public methods

    func showVideoEntrance(subtitle: String) {
        videoEntranceView.setSubtitle(subtitle)
        videoEntranceView.isHidden = false
        videoEntranceHeightConstraint?.update(offset: 88)
        UIView.animate(withDuration: 0.25) { self.layoutIfNeeded() }
    }

    func hideVideoEntrance() {
        videoEntranceView.isHidden = true
        videoEntranceHeightConstraint?.update(offset: 0)
        UIView.animate(withDuration: 0.25) { self.layoutIfNeeded() }
    }

    func update(topRound: Int, bottomRound: Int, frequency: Int, shortAngle: Int) {
        let array = [
            ["index": 0, "value": topRound],
            ["index": 1, "value": bottomRound],
            ["index": 2, "value": frequency],
            ["index": 3, "value": shortAngle]]
        for a in array {
            let index = a["index"]!
            var item = items[index]
            let value = a["value"]!
            item["value"] = value
            updateItem(atIndex: index, item: item)
        }
    }
    
    // MARK: - Private methods
    
    private func updateItem(atIndex index: Int, item: [String: AnyHashable]) {
        items.remove(at: index)
        items.insert(item, at: index)
        
        collectionView.reloadData()
        
        let key = item["key"] as! String
        let value = item["value"] as! Int
        print(value)
        
        switch key {
        case "topRound":
            Control.topRound = UInt8(value)
            BluetoothManager.shared.send(message: Control.topRound(UInt8(value)))
        case "bottomRound":
            Control.bottomRound = UInt8(value)
            BluetoothManager.shared.send(message: Control.bottomRound(UInt8(value)))
        case "frequency":
            Control.frequency = UInt8(value)
            BluetoothManager.shared.send(message: Control.frequency(UInt8(value)))
        case "shortAngle":
            Control.shortAngle = UInt8(value)
            BluetoothManager.shared.send(message: Control.shortAngle(UInt8(value)))
        default:
            break
        }
    }
    
    private func playFinishTipAudio() {
        if finsihTipPlaying {
            return
        }
        
        finsihTipPlaying = true
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set audio session category: \(error.localizedDescription)")
        }
        
        guard let url = Bundle.main.url(forResource: "finish_tip", withExtension: "mp3") else {
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.volume = 1
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
        } catch {
            print("Error loading audio file: \(error.localizedDescription)")
        }
        
        audioPlayer?.play()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            self.finsihTipPlaying = false
        }
    }
    
    private func showStopTipVC() {
        if stopTipShowing {
            return
        }
        
        OrderManager.shared.started = false
        
        stopTipShowing = true
        
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate,
           let tabBarController = appDelegate.tabBarController {
            if let navi = tabBarController.presentedViewController as? UINavigationController, let top = navi.topViewController {
                if top is SiteTimeFinishedViewController {
                    return
                }
            }
            
            let vc = SiteTimeFinishedViewController()
            vc.mode = .stop
            vc.modalPresentationStyle = .fullScreen
            vc.modalTransitionStyle = .coverVertical
            tabBarController.present(vc, animated: true)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            self.stopTipShowing = false
        }
    }
    
    private func getTimeText(_ time: TimeInterval) -> String {
        var total = time
        let hours = Int(total / 3600)
        total = total - TimeInterval(hours * 3600)
        let minutes = Int(total / 60)
        total = total - TimeInterval(minutes * 60)
        let seconds = Int(total)
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}

extension ControlView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return items.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ControlItemCell", for: indexPath) as! ControlItemCell
        cell.item = items[indexPath.item]
        cell.horizontalLayout = horizontalLayout
        cell.itemUpdatedBlock = { [weak self] item in
            self?.updateItem(atIndex: indexPath.item, item: item)
        }
        return cell
    }
}

extension ControlView: AVAudioPlayerDelegate {
    
}

class ControlItemCell: UICollectionViewCell {
    private lazy var valueView = makeValueView()
    private lazy var plusButton = makeButton(title: "+")
    private lazy var minusButton = makeButton(title: "-")
    private lazy var valueLabel = makeValueLabel()
    private lazy var nameLabel = makeNameLabel()
    private lazy var minMaxLabel = makeMinMaxLabel()
    
    private var timer: Timer?
    private var notify = true
    
    var item: [String: AnyHashable]! {
        didSet {
            let value = item["value"] as? Int ?? 0
            let min = item["min"] as? Int ?? 0
            let max = item["max"] as? Int ?? 0
            
            valueLabel.text = "\(value)"
            nameLabel.text = item["name"] as? String
            minMaxLabel.text = "(\(min)~\(max))"
        }
    }
    var horizontalLayout = false {
        didSet {
            if horizontalLayout {
                valueView.snp.makeConstraints { make in
                    make.centerX.equalToSuperview()
                    make.top.equalTo(16)
                    make.width.equalTo(96 + 32)
                    make.height.equalTo(60)
                }
                
                plusButton.snp.makeConstraints { make in
                    make.trailing.equalTo(0)
                    make.top.equalTo(0)
                    make.bottom.equalTo(0)
                    make.width.equalTo(48)
                }
                
                minusButton.snp.makeConstraints { make in
                    make.leading.equalTo(0)
                    make.top.equalTo(0)
                    make.bottom.equalTo(0)
                    make.width.equalTo(48)
                }
                
                valueLabel.snp.makeConstraints { make in
                    make.center.equalToSuperview()
                }
                
                nameLabel.snp.makeConstraints { make in
                    make.centerX.equalToSuperview()
                    make.top.equalTo(valueView.snp.bottom).offset(8)
                }
                
                minMaxLabel.snp.makeConstraints { make in
                    make.centerX.equalToSuperview()
                    make.top.equalTo(nameLabel.snp.bottom).offset(4)
                }
            } else {
                valueView.snp.makeConstraints { make in
                    make.centerX.equalToSuperview()
                    make.top.equalTo(16)
                    make.width.equalTo(60)
                    make.height.equalTo(96 + 32)
                }
                
                plusButton.snp.makeConstraints { make in
                    make.leading.equalTo(0)
                    make.trailing.equalTo(0)
                    make.top.equalTo(0)
                    make.height.equalTo(48)
                }
                
                minusButton.snp.makeConstraints { make in
                    make.leading.equalTo(0)
                    make.trailing.equalTo(0)
                    make.bottom.equalTo(0)
                    make.height.equalTo(48)
                }
                
                valueLabel.snp.makeConstraints { make in
                    make.center.equalToSuperview()
                }
                
                nameLabel.snp.makeConstraints { make in
                    make.centerX.equalToSuperview()
                    make.top.equalTo(valueView.snp.bottom).offset(8)
                }
                
                minMaxLabel.snp.makeConstraints { make in
                    make.centerX.equalToSuperview()
                    make.top.equalTo(nameLabel.snp.bottom).offset(4)
                }
            }
        }
    }
    var itemUpdatedBlock: (([String: AnyHashable]) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.addSubview(valueView)
        
        plusButton.addTarget(self, action: #selector(actionPlus), for: .touchUpInside)
        let plusLongPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(actionPlusLongPress))
        plusLongPressGesture.minimumPressDuration = 0.5
        plusButton.addGestureRecognizer(plusLongPressGesture)
        valueView.addSubview(plusButton)
        
        minusButton.addTarget(self, action: #selector(actionMinus), for: .touchUpInside)
        let minusLongPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(actionMinusLongPress))
        minusLongPressGesture.minimumPressDuration = 0.5
        minusButton.addGestureRecognizer(minusLongPressGesture)
        valueView.addSubview(minusButton)
        
        valueView.addSubview(valueLabel)
        contentView.addSubview(nameLabel)
        contentView.addSubview(minMaxLabel)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func makeValueView() -> UIView {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 30
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.2).cgColor
        view.layer.shadowOffset = .zero
        view.layer.shadowOpacity = 1
        view.layer.shadowRadius = 8
        return view
    }
    
    private func makeButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.tintColor = UIColor.label
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitle(title, for: .normal)
        return button
    }
    
    private func makeValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = UIColor.label
        label.font = .systemFont(ofSize: 18)
        return label
    }
    
    private func makeNameLabel() -> UILabel {
        let label = UILabel()
        label.textColor = UIColor.label
        label.font = .systemFont(ofSize: 16)
        return label
    }
    
    private func makeMinMaxLabel() -> UILabel {
        let label = UILabel()
        label.textColor = UIColor.secondaryLabel
        label.font = .systemFont(ofSize: 14)
        return label
    }
    
    @objc private func actionPlus() {
        notify = true
        updateValue(plus: true)
        AudioServicesPlaySystemSound(1123)
    }
    
    @objc private func actionPlusLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            notify = false
            startTimer(plus: true)
        } else if gesture.state == .ended {
            stopTimer()
            itemUpdatedBlock?(item)
        }
    }
    
    @objc private func actionMinus() {
        notify = true
        updateValue(plus: false)
        AudioServicesPlaySystemSound(1123)
    }
    
    @objc private func actionMinusLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            notify = false
            startTimer(plus: false)
        } else if gesture.state == .ended {
            stopTimer()
            itemUpdatedBlock?(item)
        }
    }
    
    private func startTimer(plus: Bool) {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateValue(plus: plus)
            AudioServicesPlaySystemSound(1123)
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func updateValue(plus: Bool) {
        var value = item["value"] as! Int
        let min = item["min"] as! Int
        let max = item["max"] as! Int
        let step = item["step"] as! Int
        
        if plus {
            value += step
            if value > max {
                value -= step
            }
        } else {
            value -= step
            if value < min {
                value += step
            }
        }
        
        item["value"] = value
        valueLabel.text = "\(value)"
        
        if notify {
            itemUpdatedBlock?(item)
        }
    }
}

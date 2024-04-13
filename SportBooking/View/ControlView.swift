//
//  ControlView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/1/23.
//

import UIKit
import AVFoundation

class ControlView: UIView {
    private lazy var collectionView = makeCollectionView()
    private lazy var startStopButton = makeStartStopButton()
    private lazy var leftTimeTextLayer = makeLeftTimeTextLayer()
    private lazy var msgLabel = makeMsgLabel()
    
    private var items: [[String: AnyHashable]] = [
        ["key": "topRound", "name": "上轮速度", "min": 20, "max": 100, "step": 5, "value": 45],
        ["key": "bottomRound", "name": "下轮速度", "min": 20, "max": 100, "step": 5, "value": 45],
        ["key": "frequency", "name": "发球频率", "min": 1, "max": 9, "step": 1, "value": 5],
        ["key": "shortAngle", "name": "发球高度", "min": 1, "max": 60, "step": 1, "value": 30],
    ]
    private var leftTimeAnimating = false
    
    private var audioPlayer: AVAudioPlayer? = nil
    
    var leftTime: TimeInterval = 0 {
        didSet {
            leftTimeTextLayer.string = "剩余时间：\(getTimeText(leftTime))"
            if leftTime <= OrderManager.finishTipDelta && !leftTimeAnimating && window != nil {
                startLeftTimeWarningAnimation()
                playFinishTip()
            }
            if leftTime <= 0 {
                stopLeftTimeWarningAnimation()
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
        NotificationCenter.default.addObserver(self, selector: #selector(messageUpdated), name: NSNotification.Name("Message"), object: nil)
    }
    
    @objc private func messageUpdated(_ notification: Notification) {
        msgLabel.text = (notification.object as? [String])?.joined(separator: ", ")
    }
    
    // MARK: - Create UI
    
    private func createUI() {
        addSubview(collectionView)
        addSubview(startStopButton)
        layer.addSublayer(leftTimeTextLayer)
        addSubview(msgLabel)
        
        let height = 16 + 96 + 32 + 8 + 18 + 4 + 16 + 16
        collectionView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(0)
            make.height.equalTo(height)
        }
        
        startStopButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(collectionView.snp.bottom).offset(16)
            make.width.equalTo(60)
            make.height.equalTo(60)
            make.bottom.equalTo(-16)
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            self.leftTimeTextLayer.frame = CGRect(x: self.startStopButton.frame.maxX + 16, y: self.startStopButton.frame.minY + (self.startStopButton.frame.height - 18) * 0.5, width: 160, height: 18)
        }
        
        msgLabel.snp.makeConstraints { make in
            make.trailing.equalTo(startStopButton.snp.leading).offset(-8)
            make.leading.equalTo(8)
            make.centerY.equalTo(startStopButton)
        }
    }
    
    private func makeCollectionView() -> UICollectionView {
        let width = floor((UIScreen.main.bounds.width - 16) / CGFloat(items.count))
        
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: width, height: 16 + 96 + 32 + 8 + 18 + 4 + 16 + 16)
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
    }
    
    private func makeStartStopButton() -> PlayButton {
        let button = PlayButton(frame: CGRect(x: 0, y: 0, width: 60, height: 60))
        button.backgroundColor = .systemBackground
        button.layer.cornerRadius = 30
        button.layer.shadowColor = UIColor.black.withAlphaComponent(0.2).cgColor
        button.layer.shadowOffset = .zero
        button.layer.shadowOpacity = 1
        button.layer.shadowRadius = 8
        button.playBufferingTintColor = .label
        button.playBufferingBackgroundColor = .clear
        button.pauseStopTintColor = .label
        button.pauseStopBackgroundColor = .clear
        button.addTarget(self, action: #selector(actionStarStop), for: .touchUpInside)
        
        return button
    }
    
    private func makeLeftTimeTextLayer() -> CATextLayer {
        let label = CATextLayer()
        label.foregroundColor = UIColor.secondaryLabel.cgColor
        label.contentsScale = UIScreen.main.scale
        label.font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .regular)
        label.fontSize = 14
        label.string = "剩余时间：00:00:00"
        return label
    }
    
    private func makeMsgLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .monospacedDigitSystemFont(ofSize: 10, weight: .regular)
        label.numberOfLines = 0
        return label
    }
    
    
    // MARK: - Actions
    
    @objc func actionStarStop() {
        switch startStopButton.mode {
        case .play:
            startStopButton.setMode(.stop, animated: true)
            BluetoothManager.shared.send(message: Control.start())
        default:
            startStopButton.setMode(.play, animated: true)
            BluetoothManager.shared.send(message: Control.stop())
        }
    }
    
    // MARK: - Notifications
    
    @objc private func siteLeftTimeUpdated(_ notification: Notification) {
        if let userInfo = notification.userInfo, let leftTime = userInfo["leftTime"] as? TimeInterval {
            self.leftTime = leftTime
        }
    }
    
    // MARK: - Public methods
    
    func update(topRound: Int, bottomRound: Int, shortAngle: Int) {
        let array = [["index": 0, "value": topRound], ["index": 1, "value": bottomRound], ["index": 3, "value": shortAngle]]
        for a in array {
            let index = a["index"]!
            var item = items[index]
            item["value"] = a["value"]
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
    
    private func startLeftTimeWarningAnimation() {
        leftTimeAnimating = true
        
        let animation = CABasicAnimation(keyPath: "foregroundColor")
        animation.fromValue = UIColor.black.cgColor
        animation.toValue = UIColor.red.cgColor
        animation.duration = 0.5
        animation.repeatCount = .infinity
        animation.autoreverses = true
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        
        leftTimeTextLayer.add(animation, forKey: "colorAnimation")
    }
    
    private func stopLeftTimeWarningAnimation() {
        leftTimeAnimating = false
        leftTimeTextLayer.removeAnimation(forKey: "colorAnimation")
    }
    
    private func playFinishTip() {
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
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
        } catch {
            print("Error loading audio file: \(error.localizedDescription)")
        }
        
        audioPlayer?.play()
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
    private lazy var valueLabel = makeValueLable()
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
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitle(title, for: .normal)
        return button
    }
    
    private func makeValueLable() -> UILabel {
        let label = UILabel()
        label.textColor = UIColor.label
        label.font = .systemFont(ofSize: 16)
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
        timer = Timer.scheduledTimer(withTimeInterval: 0.025, repeats: true) { [weak self] _ in
            self?.updateValue(plus: plus)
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

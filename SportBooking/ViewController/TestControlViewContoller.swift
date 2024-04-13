//
//  TestControlViewContoller.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/3.
//

import UIKit

class TestControlViewContoller: UIViewController {
    private lazy var startButton = makeButton(title: "启动", action: #selector(actionStart))
    private lazy var stopButton = makeButton(title: "停止", action: #selector(actionStop))
    
    private lazy var topRoundSlider = makeSlider(min: 20, max: 100, step: 5, action: #selector(actionTopRound), upAction: #selector(actionTopRoundUp))
    private lazy var topRoundValueLabel = makeValueLabel()
    private lazy var topRoundView = makeSliderView(title: "上轮速度", slider: topRoundSlider, label: topRoundValueLabel)
    
    private lazy var bottomRoundSlider = makeSlider(min: 20, max: 100, step: 5, action: #selector(actionBottomRound), upAction: #selector(actionBottomRoundUp))
    private lazy var bottomRoundValueLabel = makeValueLabel()
    private lazy var bottomRoundView = makeSliderView(title: "下轮速度", slider: bottomRoundSlider, label: bottomRoundValueLabel)
    
    private lazy var frequencySlider = makeSlider(min: 1, max: 9, step: 1, action: #selector(actionFrequency), upAction: #selector(actionFrequencyUp))
    private lazy var frequencyValueLabel = makeValueLabel()
    private lazy var frequencyView = makeSliderView(title: "发球频率", slider: frequencySlider, label: frequencyValueLabel)
    
    private lazy var angleSlider = makeSlider(min: 1, max: 60, step: 1, action: #selector(actionAngle), upAction: #selector(actionAngleUp))
    private lazy var angleValueLabel = makeValueLabel()
    private lazy var angleView = makeSliderView(title: "发球高度", slider: angleSlider, label: angleValueLabel)
    
    // MARK: - Life cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
    }
    
    // MARK: - Setup
    
    private func setup() {
        title = "发球机测试"
        
        view.backgroundColor = .systemBackground
    }
    
    // MARK: - Create UI
    
    private func createUI() {
        view.addSubview(startButton)
        view.addSubview(stopButton)
        view.addSubview(topRoundView)
        view.addSubview(bottomRoundView)
        view.addSubview(frequencyView)
        view.addSubview(angleView)
        
        startButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(-70)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.width.equalTo(120)
            make.height.equalTo(40)
        }
        
        stopButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(70)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.width.equalTo(120)
            make.height.equalTo(40)
        }
        
        topRoundView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(startButton.snp.bottom).offset(16)
            make.height.equalTo(40)
        }
        
        bottomRoundView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(topRoundView.snp.bottom).offset(16)
            make.height.equalTo(40)
        }
        
        frequencyView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(bottomRoundView.snp.bottom).offset(16)
            make.height.equalTo(40)
        }
        
        angleView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(frequencyView.snp.bottom).offset(16)
            make.height.equalTo(40)
        }
    }
    
    private func makeButton(title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 8
        button.layer.borderColor = UIColor.systemGreen.cgColor
        button.layer.borderWidth = 1
        button.tintColor = UIColor.systemGreen
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.setTitle(title, for: .normal)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }
    
    private func makeSlider(min: Float, max: Float, step: Float, action: Selector, upAction: Selector) -> UISlider {
        let slider = UISlider()
        slider.tintColor = .systemGreen
        slider.minimumValue = min
        slider.maximumValue = max
        var value = roundf((max - min) * 0.5)
        value = roundf(value / step) * step
        slider.value = value
        slider.addTarget(self, action: action, for: .valueChanged)
        slider.addTarget(self, action: upAction, for: .touchUpInside)
        return slider
    }
    
    private func makeSliderView(title: String, slider: UISlider, label: UILabel) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        
        let titleLabel = UILabel()
        titleLabel.textColor = .label
        titleLabel.font = .systemFont(ofSize: 16)
        titleLabel.text = title
        view.addSubview(titleLabel)
        
        view.addSubview(slider)
        
        label.text = "\(slider.value)"
        view.addSubview(label)
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.centerY.equalToSuperview()
        }
        
        slider.snp.makeConstraints { make in
            make.leading.equalTo(titleLabel.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
        }
        
        label.snp.makeConstraints { make in
            make.leading.equalTo(slider.snp.trailing).offset(8)
            make.trailing.equalTo(-16)
            make.centerY.equalToSuperview()
            make.width.equalTo(40)
        }
        
        return view
    }
    
    private func makeValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 16)
        label.textAlignment = .right
        return label
    }
    
    @objc private func actionStart() {
        let data: [UInt8] = [
            0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 1, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0,
            40, 40, 5, 16, 1, 1
        ]
        BluetoothManager.shared.send(message: Control.start(data: data))
    }
    
    @objc private func actionStop() {
        BluetoothManager.shared.send(message: Control.stop())
    }
    
    @objc private func actionTopRound() {
        let value = roundf(topRoundSlider.value / 5) * 5
        if topRoundSlider.value != value {
            topRoundSlider.value = value
        }
        topRoundValueLabel.text = "\(value)"
    }
    
    @objc private func actionTopRoundUp() {
        print(topRoundSlider.value)
        BluetoothManager.shared.send(message: Control.topRound(UInt8(topRoundSlider.value)))
    }
    
    @objc private func actionBottomRound() {
        let value = roundf(bottomRoundSlider.value / 5) * 5
        if bottomRoundSlider.value != value {
            bottomRoundSlider.value = value
        }
        bottomRoundValueLabel.text = "\(value)"
    }
    
    @objc private func actionBottomRoundUp() {
        print(bottomRoundSlider.value)
        BluetoothManager.shared.send(message: Control.bottomRound(UInt8(bottomRoundSlider.value)))
    }
    
    @objc private func actionFrequency() {
        let value = roundf(frequencySlider.value)
        if frequencySlider.value != value {
            frequencySlider.value = value
        }
        frequencyValueLabel.text = "\(value)"
    }
    
    @objc private func actionFrequencyUp() {
        print(frequencySlider.value)
        BluetoothManager.shared.send(message: Control.frequency(UInt8(frequencySlider.value)))
    }
    
    @objc private func actionAngle() {
        let value = roundf(angleSlider.value)
        if angleSlider.value != value {
            angleSlider.value = value
        }
        angleValueLabel.text = "\(value)"
    }
    
    @objc private func actionAngleUp() {
        print(angleSlider.value)
        BluetoothManager.shared.send(message: Control.shortAngle(UInt8(angleSlider.value)))
    }
}

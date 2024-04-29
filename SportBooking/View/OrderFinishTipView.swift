//
//  OrderFinishTipView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/28.
//

import UIKit

class OrderFinishTipView: UIView {
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.text = "温馨提示"
        return label
    }()
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setImage(UIImage(named: "SBIconClose"), for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    private lazy var contentLabel : UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 16)
        label.numberOfLines = 0
        return label
    }()
    private lazy var okButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitle("我知道了", for: .normal)
        button.addTarget(self, action: #selector(actionOk), for: .touchUpInside)
        return button
    }()
    
    var tip: String! {
        didSet {
            updateUI()
        }
    }
    var closedAction: (() -> Void)?
    
    init(tip: String) {
        self.tip = tip
        
        let screenSize = UIScreen.main.bounds.size
        let width: CGFloat = screenSize.width <= 320 ? 300 : 360
        let height: CGFloat = round(width / 9 * 16)
        let frame = CGRect(x: (screenSize.width - width) * 0.5, y: (screenSize.height - height) * 0.5, width: width, height: height)
        
        super.init(frame: frame)
        
        setup()
        createUI()
        
        updateUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setup() {
        backgroundColor = .tertiarySystemBackground
        layer.cornerRadius = 8
        layer.masksToBounds = true
    }
    
    private func createUI() {
        addSubview(titleLabel)
        addSubview(closeButton)
        addSubview(contentLabel)
        addSubview(okButton)
        
        titleLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(44)
            make.trailing.lessThanOrEqualTo(-44)
            make.centerX.equalToSuperview()
            make.top.equalTo(16)
        }
        
        closeButton.snp.makeConstraints { make in
            make.trailing.equalTo(0)
            make.centerY.equalTo(titleLabel)
            make.width.equalTo(44)
            make.height.equalTo(44)
        }
        
        contentLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.trailing.equalTo(-16)
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
        }
        
        okButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(contentLabel.snp.bottom).offset(16)
            make.width.equalTo(160)
            make.height.equalTo(40)
        }
    }
    
    // MARK: - Actions
    
    @objc private func actionClose() {
        close()
        closedAction?()
    }
    
    @objc private func actionOk() {
        close()
        closedAction?()
    }
    
    private func updateUI() {
        contentLabel.text = tip
        
        setNeedsLayout()
        layoutIfNeeded()
        
        frame.size.height = okButton.frame.maxY + 16
    }
}

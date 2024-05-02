//
//  TipView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/28.
//

import UIKit

class TipView: UIView {
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.text = "使用提示"
        return label
    }()
    private lazy var webView : WebView = {
        let webView = WebView()
        return webView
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
    
    var tipURLString: String! {
        didSet {
            updateUI()
        }
    }
    var hideBlock: (() -> Void)?
    
    init(tipURLString: String) {
        self.tipURLString = tipURLString
        
        let screenSize = UIScreen.main.bounds.size
        let width: CGFloat = screenSize.width - 32
        let height: CGFloat = screenSize.height - 128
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
        addSubview(webView)
        addSubview(okButton)
        
        titleLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(44)
            make.trailing.lessThanOrEqualTo(-44)
            make.centerX.equalToSuperview()
            make.top.equalTo(24)
        }
        
        webView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(titleLabel.snp.bottom).offset(24)
        }
        
        okButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(webView.snp.bottom).offset(16)
            make.bottom.equalTo(-16)
            make.width.equalTo(160)
            make.height.equalTo(40)
        }
    }
    
    // MARK: - Actions
    
    @objc private func actionClose() {
        close()
        hideBlock?()
    }
    
    @objc private func actionOk() {
        close()
        hideBlock?()
    }
    
    private func updateUI() {
        webView.URLString = tipURLString
    }
}

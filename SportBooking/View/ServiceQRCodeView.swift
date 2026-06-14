//
//  ServiceQRCodeView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/5/18.
//

import UIKit
import SnapKit

class ServiceQRCodeView: UIView {
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.text = "停车优惠 社群活动\n请加客服微信"
        return label
    }()
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setImage(UIImage(named: "SBIconClose"), for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    private lazy var qrCodeImageView: UIImageView = {
        let imageView = UIImageView()
        return imageView
    }()
    
    var qrCodeImageUrl: String? {
        didSet {
            qrCodeImageView.cloudSetImage(withURLString: qrCodeImageUrl, mode: .scaleAspectFill)
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        createUI()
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
        addSubview(qrCodeImageView)
        
        titleLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(48)
            make.trailing.lessThanOrEqualTo(-48)
            make.centerX.equalToSuperview()
            make.top.equalTo(24)
        }
        
        closeButton.snp.makeConstraints { make in
            make.trailing.equalTo(-8)
            make.top.equalTo(8)
            make.width.equalTo(44)
            make.height.equalTo(44)
        }
        
        qrCodeImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(24)
            make.width.equalTo(340)
            make.height.equalTo(340)
        }
    }
    
    // MARK: - Actions
    
    @objc func actionClose() {
        close()
    }
}

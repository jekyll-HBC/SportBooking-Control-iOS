//
//  CheckOrderWxaCodeView.swift
//  SportBooking
//
//  Created by 张龙 on 2024/5/21.
//

import UIKit
import SnapKit

class CheckOrderWxaCodeView: UIView {
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.text = "扫码开机"
        return label
    }()
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .label
        button.setImage(UIImage(named: "SBIconClose"), for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    private lazy var wxaCodeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    var site: Site! {
        didSet {
            wxaCodeImageView.cloudSetImage(withURLString: site.wxacode, mode: .scaleAspectFill)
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
        addSubview(wxaCodeImageView)
        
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
        
        wxaCodeImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(80)
            make.width.equalTo(200)
            make.height.equalTo(200)
        }
    }
    
    // MARK: - Actions
    
    @objc func actionClose() {
        close()
    }
}


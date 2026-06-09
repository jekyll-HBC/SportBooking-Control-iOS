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

class MiniCourseOfferView: UIView {
    private lazy var headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGreen
        return view
    }()
    private lazy var kickerLabel = makeLabel(size: 13, weight: .bold, color: UIColor.white.withAlphaComponent(0.8))
    private lazy var titleLabel = makeLabel(size: 26, weight: .bold, color: .white)
    private lazy var coachNoteLabel = makeLabel(size: 14, weight: .regular, color: UIColor.white.withAlphaComponent(0.9))
    private lazy var detailLabel = makeLabel(size: 16, weight: .medium, color: .label)
    private lazy var benefitLabel = makeLabel(size: 14, weight: .regular, color: .secondaryLabel)
    private lazy var priceLabel = makeLabel(size: 28, weight: .bold, color: .systemGreen)
    private lazy var qrCodeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    private lazy var qrTipLabel = makeLabel(size: 12, weight: .regular, color: .secondaryLabel)
    private lazy var laterButton = makeButton(title: "稍后再说", backgroundColor: .secondarySystemBackground, color: .secondaryLabel, action: #selector(actionClose))
    private lazy var scanButton = makeButton(title: "微信扫码购买", backgroundColor: .systemGreen, color: .white, action: #selector(actionScan))

    var closeAction: (() -> Void)?
    var offer: MiniCourseOffer! {
        didSet {
            kickerLabel.text = "发球机已停止 · 适合立即纠正"
            titleLabel.text = offer.title
            coachNoteLabel.text = "\(offer.coach_name)教练：\(offer.coach_note)"
            detailLabel.text = "\(offer.count)节 · 现有课程体系"
            benefitLabel.text = "✓ 教练根据刚才的训练现场为您推荐\n✓ 扫码进入小程序查看完整课程详情\n✓ 使用现有课程购买与上课流程"
            priceLabel.text = "¥\(offer.price / 100)"
            qrTipLabel.text = "微信扫码，直接查看课程并购买"
            qrCodeImageView.cloudSetImage(withURLString: offer.wxacode, mode: .scaleAspectFit)
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemBackground
        layer.cornerRadius = 20
        layer.masksToBounds = true
        createUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func makeLabel(size: CGFloat, weight: UIFont.Weight, color: UIColor) -> UILabel {
        let label = UILabel()
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = color
        label.numberOfLines = 0
        return label
    }

    private func makeButton(title: String, backgroundColor: UIColor, color: UIColor, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.backgroundColor = backgroundColor
        button.tintColor = color
        button.layer.cornerRadius = 10
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    private func createUI() {
        addSubview(headerView)
        [kickerLabel, titleLabel, coachNoteLabel].forEach { headerView.addSubview($0) }
        [detailLabel, benefitLabel, priceLabel, qrCodeImageView, qrTipLabel, laterButton, scanButton].forEach { addSubview($0) }

        headerView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(190)
        }
        kickerLabel.snp.makeConstraints { make in
            make.leading.equalTo(28)
            make.top.equalTo(24)
        }
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(28)
            make.trailing.equalTo(-28)
            make.top.equalTo(kickerLabel.snp.bottom).offset(10)
        }
        coachNoteLabel.snp.makeConstraints { make in
            make.leading.equalTo(28)
            make.trailing.equalTo(-28)
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
        }
        detailLabel.snp.makeConstraints { make in
            make.leading.equalTo(28)
            make.top.equalTo(headerView.snp.bottom).offset(22)
        }
        benefitLabel.snp.makeConstraints { make in
            make.leading.equalTo(28)
            make.trailing.equalTo(qrCodeImageView.snp.leading).offset(-28)
            make.top.equalTo(detailLabel.snp.bottom).offset(14)
        }
        priceLabel.snp.makeConstraints { make in
            make.leading.equalTo(28)
            make.top.equalTo(benefitLabel.snp.bottom).offset(14)
        }
        qrCodeImageView.snp.makeConstraints { make in
            make.trailing.equalTo(-30)
            make.top.equalTo(headerView.snp.bottom).offset(24)
            make.width.height.equalTo(190)
        }
        qrTipLabel.snp.makeConstraints { make in
            make.centerX.equalTo(qrCodeImageView)
            make.top.equalTo(qrCodeImageView.snp.bottom).offset(8)
        }
        laterButton.snp.makeConstraints { make in
            make.leading.equalTo(28)
            make.bottom.equalTo(-24)
            make.width.equalTo(120)
            make.height.equalTo(42)
        }
        scanButton.snp.makeConstraints { make in
            make.leading.equalTo(laterButton.snp.trailing).offset(12)
            make.bottom.equalTo(-24)
            make.width.equalTo(150)
            make.height.equalTo(42)
        }
    }

    @objc private func actionClose() {
        close {
            self.closeAction?()
        }
    }

    @objc private func actionScan() {
        HUD.show(status: .success, subtitle: "请使用微信扫描右侧小程序码")
    }
}

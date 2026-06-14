//
//  CourseOfferView.swift
//  SportBooking
//
//  Created by Aimee on 2026/6/14.
//

import UIKit
import SnapKit

class CourseOfferView: UIView {
    private lazy var headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGreen
        
        view.addSubview(closeButton)
        view.addSubview(levelView)
        view.addSubview(tipLabel)
        view.addSubview(titleLabel)
        
        closeButton.snp.makeConstraints { make in
            make.trailing.equalTo(0)
            make.top.equalTo(0)
            make.width.equalTo(44)
            make.height.equalTo(44)
        }
        
        levelView.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.lessThanOrEqualTo(-12)
            make.top.equalTo(12)
            make.height.equalTo(18)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.lessThanOrEqualTo(-12)
            make.top.equalTo(levelView.snp.bottom).offset(12)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.lessThanOrEqualTo(-12)
            make.top.equalTo(tipLabel.snp.bottom).offset(4)
            make.bottom.equalTo(-12)
        }
        return view
    }()
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        button.tintColor = .white.withAlphaComponent(0.8)
        button.layer.cornerRadius = 10
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    private lazy var levelView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemOrange.withAlphaComponent(0.9)
        view.layer.cornerRadius = 9
        view.addSubview(levelLabel)
        levelLabel.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.centerY.equalToSuperview()
        }
        return view
    }()
    private lazy var levelLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12)
        label.textColor = .white
        label.numberOfLines = 0
        return label
    }()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .white.withAlphaComponent(0.8)
        label.numberOfLines = 0
        return label
    }()
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textColor = .white
        label.numberOfLines = 0
        return label
    }()
    private lazy var remarkLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    private lazy var coachView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGreen.withAlphaComponent(0.25)
        view.layer.cornerRadius = 8
        
        view.addSubview(coachAvatarImageView)
        view.addSubview(coachNicknameLabel)
        view.addSubview(coachIntroLabel)
        
        coachAvatarImageView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.top.equalTo(8)
            make.bottom.equalTo(-8)
            make.width.equalTo(72)
            make.height.equalTo(72)
        }
        
        coachNicknameLabel.snp.makeConstraints { make in
            make.leading.equalTo(coachAvatarImageView.snp.trailing).offset(8)
            make.trailing.lessThanOrEqualTo(-8)
            make.top.equalTo(8)
        }
        
        coachIntroLabel.snp.makeConstraints { make in
            make.leading.equalTo(coachAvatarImageView.snp.trailing).offset(8)
            make.trailing.lessThanOrEqualTo(-8)
            make.bottom.equalTo(-8)
        }
        return view
    }()
    private lazy var coachAvatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 36
        imageView.layer.masksToBounds = true
        return imageView
    }()
    private lazy var coachNicknameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    private lazy var coachIntroLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()
    private lazy var payQRCodeView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 8
        
        view.addSubview(payQRCodeImageView)
        
        payQRCodeImageView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.top.equalTo(8)
            make.bottom.equalTo(-8)
        }
        
        return view
    }()
    private lazy var payQRCodeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    private lazy var priceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white
        label.numberOfLines = 0
        return label
    }()
    
    var closeAction: (() -> Void)?
    var offer: CourseOffer! {
        didSet {
            levelLabel.text = offer.course_level
            tipLabel.text = offer.course_tip
            titleLabel.text = offer.course_title
            let string = NSMutableAttributedString()
            string.append(NSAttributedString(string: "“", attributes: [.font: UIFont.systemFont(ofSize: 24, weight: .bold), .foregroundColor: UIColor.secondaryLabel]))
            string.append(NSAttributedString(string: offer.remark, attributes: [.font: UIFont.systemFont(ofSize: 16, weight: .medium), .foregroundColor: UIColor.label]))
            string.append(NSAttributedString(string: "”", attributes: [.font: UIFont.systemFont(ofSize: 24, weight: .bold), .foregroundColor: UIColor.secondaryLabel]))
            remarkLabel.attributedText = string
            coachAvatarImageView.cloudSetImage(withURLString: offer.coach_avatar, mode: .scaleAspectFill)
            coachNicknameLabel.text = offer.coach_nickname
            coachIntroLabel.text = offer.coach_intro
            payQRCodeImageView.image = textToQRCodeImage(offer.pay_code_url)
            let priceString = NSMutableAttributedString()
            priceString.append(NSAttributedString(string: "¥", attributes: [.font: UIFont.systemFont(ofSize: 14, weight: .medium), .foregroundColor: UIColor.systemOrange]))
            priceString.append(NSAttributedString(string: "\(Double(offer.course_price) / 100)", attributes: [.font: UIFont.systemFont(ofSize: 18, weight: .medium), .foregroundColor: UIColor.systemOrange]))
            priceLabel.attributedText = priceString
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
        backgroundColor = .systemBackground
        layer.cornerRadius = 16
        layer.masksToBounds = true
    }
    
    private func createUI() {
        addSubview(headerView)
        addSubview(remarkLabel)
        addSubview(coachView)
        addSubview(payQRCodeView)
        addSubview(priceLabel)
        
        headerView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
        }
        
        remarkLabel.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.lessThanOrEqualTo(-12)
            make.top.equalTo(headerView.snp.bottom).offset(24)
        }
        
        coachView.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.equalTo(-12)
            make.top.equalTo(remarkLabel.snp.bottom).offset(24)
        }
        
        payQRCodeView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(coachView.snp.bottom).offset(36)
            make.width.equalTo(188)
            make.height.equalTo(188)
        }
        
        priceLabel.snp.makeConstraints { make in
            make.centerX.equalTo(payQRCodeView)
            make.top.equalTo(payQRCodeView.snp.bottom).offset(12)
            make.bottom.equalTo(-24)
        }
    }
    
    @objc private func actionClose() {
        close {
            self.closeAction?()
        }
    }
    
    private func textToQRCodeImage(_ text: String) -> UIImage {
        guard let data = text.data(using: .utf8),
              let filter = CIFilter(name: "CIQRCodeGenerator") else {
            return UIImage()
        }
        
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        
        guard let outputImage = filter.outputImage else {
            return UIImage()
        }
        
        // 原始输出尺寸很小，需要放大到目标尺寸
        let targetSize: CGFloat = 400
        let scaleX = targetSize / outputImage.extent.size.width
        let scaleY = targetSize / outputImage.extent.size.height
        let transformedImage = outputImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        
        return UIImage(ciImage: transformedImage)
    }
}

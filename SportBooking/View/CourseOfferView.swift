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
        imageView.layer.cornerRadius = 4
        imageView.layer.masksToBounds = true
        return imageView
    }()
    private lazy var payTipLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()
    private lazy var priceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.textColor = .white
        label.numberOfLines = 0
        return label
    }()
    
    private let timerDuration: TimeInterval = 1
    private var timer: DispatchSourceTimer?
    private var payLeftSeconds = 0
    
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
            payQRCodeImageView.image = textToQRCodeImage(offer.pay_code_url!)
            payLeftSeconds = offer.pay_expire_time! / 1000 - Int(Date().timeIntervalSince1970)
            startTimer()
            payTipLabel.attributedText = payTipText()
            let priceString = NSMutableAttributedString()
            priceString.append(NSAttributedString(string: "¥", attributes: [.font: UIFont.systemFont(ofSize: 16, weight: .medium), .foregroundColor: UIColor.systemOrange]))
            priceString.append(NSAttributedString(string: "\(Double(offer.course_price) / 100)", attributes: [.font: UIFont.systemFont(ofSize: 20, weight: .medium), .foregroundColor: UIColor.systemOrange]))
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
        addSubview(payTipLabel)
        addSubview(priceLabel)
        
        headerView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
        }
        
        remarkLabel.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.lessThanOrEqualTo(-12)
            make.top.equalTo(headerView.snp.bottom).offset(12)
        }
        
        coachView.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.equalTo(-12)
            make.top.equalTo(remarkLabel.snp.bottom).offset(12)
        }
        
        payQRCodeView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(coachView.snp.bottom).offset(24)
            make.width.equalTo(188)
            make.height.equalTo(188)
        }
        
        payTipLabel.snp.makeConstraints { make in
            make.centerX.equalTo(payQRCodeView)
            make.top.equalTo(payQRCodeView.snp.bottom).offset(4)
        }
        
        priceLabel.snp.makeConstraints { make in
            make.centerX.equalTo(payQRCodeView)
            make.top.equalTo(payTipLabel.snp.bottom).offset(12)
            make.bottom.equalTo(-12)
        }
    }
    
    @objc private func actionClose() {
        close {
            self.closeAction?()
        }
    }
    
    func startTimer() {
        stopTimer()
        
        timer = DispatchSource.makeTimerSource(queue: .main)
        timer?.schedule(deadline: .now(), repeating: timerDuration)
        timer?.setEventHandler { [weak self] in
            guard let self else { return }
            payLeftSeconds -= 1
            if payLeftSeconds <= 0 {
                stopTimer()
            }
            payTipLabel.attributedText = payTipText()
        }
        timer?.resume()
    }
    
    func stopTimer() {
        timer?.cancel()
        timer = nil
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
    
    // 剩余xx分xx秒
    private func payTipText() -> NSAttributedString {
        let string = NSMutableAttributedString(string: "微信扫码支付 ")
        if payLeftSeconds <= 0 {
            string.append(NSAttributedString(string: "已过期", attributes: [.foregroundColor: UIColor.systemRed]))
            return string
        }
        let minutes = payLeftSeconds / 60
        let seconds = payLeftSeconds % 60
        if minutes > 0 {
            string.append(NSAttributedString(string: "\(minutes)分\(seconds)秒后过期", attributes: [.foregroundColor: UIColor.systemRed]))
        } else {
            string.append(NSAttributedString(string: "\(seconds)秒后过期", attributes: [.foregroundColor: UIColor.systemRed]))
        }
        return string
    }
}

class CourseOfferPaidView: UIView {
    private lazy var successImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "checkmark.circle.fill")
        imageView.tintColor = .systemGreen
        return imageView
    }()
    private lazy var successLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemGreen
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.text = "支付成功"
        return label
    }()
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.text = "已推送"
        return label
    }()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.systemFont(ofSize: 14)
        label.text = "教练将在2分钟内到达场地，请先保持当前场地，稍后会为你做上手指导"
        return label
    }()
    private lazy var okButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.tintColor = .white
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        button.setTitle("知道了", for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    
    var offer: CourseOffer! {
        didSet {
            titleLabel.text = "已推送给\(offer.coach_nickname)"
            if let place = OrderManager.shared.placeList?.selectedPlace, let site = place.selectedSite {
                tipLabel.text = "教练将在2分钟内到达\(site.name)，请先保持当前场地，稍后会为你做上手指导"
            }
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
        addSubview(successImageView)
        addSubview(successLabel)
        addSubview(titleLabel)
        addSubview(tipLabel)
        addSubview(okButton)
        
        successImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(12)
            make.size.equalTo(120)
        }
        
        successLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(successImageView.snp.bottom).offset(12)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(12)
            make.trailing.lessThanOrEqualTo(-12)
            make.centerX.equalToSuperview()
            make.top.equalTo(successLabel.snp.bottom).offset(12)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(12)
            make.trailing.lessThanOrEqualTo(-12)
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
        }
        
        okButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(tipLabel.snp.bottom).offset(12)
            make.width.equalTo(160)
            make.height.equalTo(44)
        }
    }
    
    @objc private func actionClose() {
        close()
    }
}

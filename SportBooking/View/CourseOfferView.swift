//
//  CourseOfferView.swift
//  SportBooking
//
//  Created by Aimee on 2026/6/14.
//

import UIKit
import SnapKit
import TXLiteAVSDK_Player

class CourseOfferView: UIView {
    private lazy var levelLabel: InsetLabel = {
        let label = InsetLabel()
        label.backgroundColor = .systemGreen
        label.layer.cornerRadius = 9
        label.layer.masksToBounds = true
        label.edgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 8)
        label.font = .systemFont(ofSize: 12)
        label.textColor = .white
        label.numberOfLines = 0
        return label
    }()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 28, weight: .medium)
        label.textColor = .label
        label.numberOfLines = 0
        return label
    }()
    private lazy var priceView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemOrange
        view.layer.cornerRadius = 16
        view.addSubview(priceInfoLabel)
        view.addSubview(priceLabel)
        
        priceInfoLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(8)
        }
        
        priceLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        priceLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.trailing.equalTo(-16)
            make.top.equalTo(priceInfoLabel.snp.bottom).offset(4)
            make.bottom.equalTo(-8)
        }
        
        return view
    }()
    private lazy var priceInfoLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = .white.withAlphaComponent(0.8)
        label.numberOfLines = 0
        label.text = "加购价"
        return label
    }()
    private lazy var priceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24, weight: .semibold)
        label.textColor = .white
        label.numberOfLines = 0
        return label
    }()
    private lazy var remarkLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textColor = .secondaryLabel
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
    private lazy var playerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.layer.cornerRadius = 8
        view.layer.masksToBounds = true
        return view
    }()
    private lazy var okButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemOrange
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitle("立即加购", for: .normal)
        button.addTarget(self, action: #selector(actionOk), for: .touchUpInside)
        return button
    }()
    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGray
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitle("放弃，继续练球", for: .normal)
        button.addTarget(self, action: #selector(actionCancel), for: .touchUpInside)
        return button
    }()
    private lazy var closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.tintColor = .white
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.setTitle("继续练球", for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    
    private lazy var player: TXVodPlayer = {
        let txVodPlayer = TXVodPlayer()
        txVodPlayer.loop = true
        txVodPlayer.setMute(true)
        return txVodPlayer
    }()
    
    private var hasVideo = false
    
    var okAction: (() -> Void)?
    var cancelAction: (() -> Void)?
    var closeAction: (() -> Void)?
    var offer: CourseOffer! {
        didSet {
            levelLabel.text = offer.course_level
            tipLabel.text = offer.course_tip
            titleLabel.text = offer.course_title
            remarkLabel.text = offer.remark
            coachAvatarImageView.cloudSetImage(withURLString: offer.coach_avatar, mode: .scaleAspectFill)
            coachNicknameLabel.text = offer.coach_nickname
            coachIntroLabel.text = offer.coach_intro
            
            let priceString = NSMutableAttributedString()
            priceString.append(NSAttributedString(string: "¥", attributes: [.font: UIFont.systemFont(ofSize: 16, weight: .semibold)]))
            priceString.append(NSAttributedString(string: "\(Double(offer.course_price) / 100)", attributes: [.font: UIFont.systemFont(ofSize: 24, weight: .semibold)]))
            priceLabel.attributedText = priceString
            
            let fitSize = CGSize(width: frame.width, height: UIView.layoutFittingCompressedSize.height)
            let calculatedSize = systemLayoutSizeFitting(fitSize, withHorizontalFittingPriority: .required, verticalFittingPriority: .fittingSizeLevel)
            frame.size.height = calculatedSize.height
            
            okButton.isHidden = offer.state != 0
            cancelButton.isHidden = offer.state != 0
            closeButton.isHidden = offer.state == 0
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
    
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        
        if superview !== nil {
            if hasVideo {
                player.resume()
            } else {
                player.setupVideoWidget(playerView, insert: 0)
                player.startVodPlay(offer.video_url)
                hasVideo = true
            }
        } else {
            player.pause()
        }
    }
    
    func clearPlayer() {
        hasVideo = false
        
        player.stopPlay()
        player.removeVideoWidget()
    }
    
    private func setup() {
        backgroundColor = .systemBackground
        layer.cornerRadius = 16
        layer.masksToBounds = true
    }
    
    private func createUI() {
        addSubview(levelLabel)
        addSubview(tipLabel)
        addSubview(titleLabel)
        addSubview(priceView)
        addSubview(remarkLabel)
        addSubview(coachView)
        addSubview(playerView)
        addSubview(okButton)
        addSubview(cancelButton)
        addSubview(closeButton)
        
        levelLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.top.equalTo(16)
            make.height.equalTo(18)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.trailing.lessThanOrEqualTo(-16)
            make.top.equalTo(levelLabel.snp.bottom).offset(24)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.top.equalTo(tipLabel.snp.bottom).offset(8)
        }
        
        priceView.setContentCompressionResistancePriority(.required, for: .horizontal)
        priceView.snp.makeConstraints { make in
            make.trailing.equalTo(-16)
            make.centerY.equalTo(titleLabel)
            make.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(16)
        }
        
        if frame.width >= 712 {
            remarkLabel.snp.makeConstraints { make in
                make.leading.equalTo(16)
                make.trailing.lessThanOrEqualTo(playerView.snp.leading).offset(-16)
                make.top.equalTo(titleLabel.snp.bottom).offset(16)
            }
            
            coachView.snp.makeConstraints { make in
                make.leading.equalTo(16)
                make.centerY.equalTo(playerView)
            }
            
            coachAvatarImageView.layer.cornerRadius = 44
            coachAvatarImageView.snp.updateConstraints { make in
                make.width.equalTo(88)
                make.height.equalTo(88)
            }
            
            playerView.snp.makeConstraints { make in
                make.leading.equalTo(coachView.snp.trailing).offset(16)
                make.trailing.equalTo(-16)
                make.top.equalTo(priceView.snp.bottom).offset(16)
                make.width.equalTo(268)
                make.height.equalTo(268)
            }
        } else {
            remarkLabel.snp.makeConstraints { make in
                make.leading.equalTo(16)
                make.trailing.lessThanOrEqualTo(priceView.snp.leading).offset(-16)
                make.top.equalTo(titleLabel.snp.bottom).offset(16)
            }
            
            coachView.snp.makeConstraints { make in
                make.leading.equalTo(16)
                make.trailing.equalTo(-16)
                make.top.equalTo(remarkLabel.snp.bottom).offset(16)
            }
            
            coachAvatarImageView.layer.cornerRadius = 36
            coachAvatarImageView.snp.updateConstraints { make in
                make.width.equalTo(72)
                make.height.equalTo(72)
            }
            
            playerView.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.top.equalTo(coachView.snp.bottom).offset(16)
                make.width.equalTo(268)
                make.height.equalTo(268)
            }
        }
        
        okButton.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.top.equalTo(playerView.snp.bottom).offset(16)
            make.height.equalTo(44)
            make.bottom.equalTo(-16)
        }
        
        cancelButton.snp.makeConstraints { make in
            make.leading.equalTo(okButton.snp.trailing).offset(16)
            make.trailing.equalTo(-16)
            make.centerY.equalTo(okButton)
            make.width.equalTo(okButton)
            make.height.equalTo(44)
        }
        
        closeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(playerView.snp.bottom).offset(16)
            make.bottom.equalTo(-16)
            make.width.equalTo((frame.width - 48) * 0.5)
            make.height.equalTo(44)
        }
    }
    
    
    @objc private func actionOk() {
        okAction?()
    }
    
    @objc private func actionCancel() {
        close { [weak self] in
            self?.cancelAction?()
        }
    }
    
    @objc private func actionClose() {
        close { [weak self] in
            self?.closeAction?()
        }
    }
}

// MARK: - CourseOfferPayView

class CourseOfferPayView: UIView {
    private lazy var payTypeLabel: InsetLabel = {
        let label = InsetLabel()
        label.backgroundColor = .systemGreen
        label.layer.cornerRadius = 9
        label.layer.masksToBounds = true
        label.edgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 8)
        label.font = .systemFont(ofSize: 12)
        label.textColor = .white
        label.numberOfLines = 0
        label.text = "微信扫码支付"
        return label
    }()
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemOrange
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.numberOfLines = 0
        return label
    }()
    private lazy var payLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.numberOfLines = 0
        label.text = "请扫码支付"
        return label
    }()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.numberOfLines = 0
        label.text = "支付成功后，系统会立即把订单和场地信息推送给"
        return label
    }()
    private lazy var qrCodeView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.layer.cornerRadius = 8
        view.layer.masksToBounds = true
        
        view.addSubview(qrCodeImageView)
        view.addSubview(tradeNoLabel)
        
        qrCodeImageView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.top.equalTo(8)
            make.width.equalTo(qrCodeImageView.snp.height)
        }
        
        tradeNoLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(8)
            make.trailing.lessThanOrEqualTo(-8)
            make.centerX.equalToSuperview()
            make.top.equalTo(qrCodeImageView.snp.bottom).offset(8)
            make.bottom.equalTo(-8)
        }
        
        return view
    }()
    private lazy var qrCodeImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.layer.cornerRadius = 4
        imageView.layer.masksToBounds = true
        return imageView
    }()
    private lazy var tradeNoLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.numberOfLines = 0
        label.text = "订单号"
        return label
    }()
    private lazy var payTimeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .medium)
        label.numberOfLines = 0
        label.text = "剩余"
        return label
    }()
    private lazy var cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGray
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.tintColor = .white
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.setTitle("返回课程信息", for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    
    private let timerDuration: TimeInterval = 1
    private var timer: DispatchSourceTimer?
    private var payLeftSeconds = 0
    
    var closeAction: (() -> Void)?
    var offer: CourseOffer! {
        didSet {
            titleLabel.text = offer.course_title
            
            let payString = NSMutableAttributedString(string: "请扫码支付")
            payString.append(NSAttributedString(string: "¥", attributes: [.font: UIFont.systemFont(ofSize: 16, weight: .bold), .foregroundColor: UIColor.systemOrange]))
            payString.append(NSAttributedString(string: "\(Double(offer.course_price) / 100)", attributes: [.font: UIFont.systemFont(ofSize: 24, weight: .bold), .foregroundColor: UIColor.systemOrange]))
            payLabel.attributedText = payString
            
            qrCodeImageView.image = textToQRCodeImage(offer.pay_code_url!)
            
            payLeftSeconds = offer.pay_expire_time! / 1000 - Int(Date().timeIntervalSince1970)
            payTimeLabel.text = payTimeText()
            
            
            if offer.coach_nickname.hasSuffix("教练") {
                tipLabel.text = "支付成功后，系统会立即把订单和场地信息推送给\(offer.coach_nickname)"
            } else {
                tipLabel.text = "支付成功后，系统会立即把订单和场地信息推送给\(offer.coach_nickname)教练"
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
    
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        
        if superview != nil {
            startTimer()
        } else {
            stopTimer()
        }
    }
    
    private func setup() {
        backgroundColor = .systemBackground
        layer.cornerRadius = 16
        layer.masksToBounds = true
    }
    
    private func createUI() {
        addSubview(payTypeLabel)
        addSubview(titleLabel)
        addSubview(payLabel)
        addSubview(tipLabel)
        addSubview(qrCodeView)
        addSubview(payTimeLabel)
        addSubview(cancelButton)
        
        payTypeLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.top.equalTo(16)
            make.height.equalTo(18)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.trailing.lessThanOrEqualTo(-16)
            make.top.equalTo(payTypeLabel.snp.bottom).offset(24)
        }
        
        payLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.trailing.lessThanOrEqualTo(-16)
            make.top.equalTo(payLabel.snp.bottom).offset(16)
        }
        
        if frame.width >= 712 {
            qrCodeView.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.top.equalTo(tipLabel.snp.bottom).offset(24)
                make.width.equalTo(188)
            }
        } else {
            qrCodeView.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.top.equalTo(tipLabel.snp.bottom).offset(88)
                make.width.equalTo(188)
            }
        }
        
        payTimeLabel.snp.makeConstraints { make in
            make.centerX.equalTo(qrCodeView)
            make.top.equalTo(qrCodeView.snp.bottom).offset(8)
        }
        
        cancelButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(-16)
            make.width.equalTo((frame.width - 48) * 0.5)
            make.height.equalTo(44)
        }
    }
    
    @objc private func actionClose() {
        closeAction?()
    }
    
    private func startTimer() {
        stopTimer()
        
        timer = DispatchSource.makeTimerSource(queue: .main)
        timer?.schedule(deadline: .now(), repeating: timerDuration)
        timer?.setEventHandler { [weak self] in
            guard let self else { return }
            self.payLeftSeconds -= 1
            if self.payLeftSeconds <= 0 {
                self.stopTimer()
            }
            self.payTimeLabel.text = self.payTimeText()
        }
        timer?.resume()
    }
    
    private func stopTimer() {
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
    private func payTimeText() -> String {
        if payLeftSeconds <= 0 {
            return "已过期"
        }
        let minutes = payLeftSeconds / 60
        let seconds = payLeftSeconds % 60
        if minutes > 0 {
            return "\(minutes)分\(seconds)秒后过期"
        } else {
            return "\(seconds)秒后过期"
        }
    }
}

// MARK: - CourseOfferPaidView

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
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.text = "支付成功"
        return label
    }()
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.numberOfLines = 0
        label.text = "已推送"
        return label
    }()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.text = "教练将在2分钟内到达场地，请先保持当前场地，稍后会为你做上手指导"
        return label
    }()
    private lazy var okButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.tintColor = .white
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        button.setTitle("知道了", for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }()
    
    var closeAction: (() -> Void)?
    var offer: CourseOffer! {
        didSet {
            if offer.coach_nickname.hasSuffix("教练") {
                titleLabel.text = "已推送给\(offer.coach_nickname)"
            } else {
                titleLabel.text = "已推送给\(offer.coach_nickname)教练"
            }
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
            make.top.equalToSuperview().offset(16)
            make.width.equalTo(88)
            make.height.equalTo(88)
        }
        
        successLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(successImageView.snp.bottom).offset(8)
        }
        
        if frame.width >= 712 {
            titleLabel.snp.makeConstraints { make in
                make.leading.greaterThanOrEqualTo(16)
                make.trailing.lessThanOrEqualTo(-16)
                make.centerX.equalToSuperview()
                make.top.equalTo(successLabel.snp.bottom).offset(88)
            }
        } else {
            titleLabel.snp.makeConstraints { make in
                make.leading.greaterThanOrEqualTo(16)
                make.trailing.lessThanOrEqualTo(-16)
                make.centerX.equalToSuperview()
                make.top.equalTo(successLabel.snp.bottom).offset(188)
            }
        }
        
        tipLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(16)
            make.trailing.lessThanOrEqualTo(-16)
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
        }
        
        okButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(-16)
            make.width.equalTo((frame.width - 48) * 0.5)
            make.height.equalTo(44)
        }
    }
    
    @objc private func actionClose() {
        close { [weak self] in
            self?.closeAction?()
        }
    }
}

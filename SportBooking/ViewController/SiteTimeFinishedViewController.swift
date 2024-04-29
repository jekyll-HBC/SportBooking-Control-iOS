//
//  SiteTimeFinishedViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/15.
//

import UIKit
import SnapKit

enum SiteTimeFinishedMode {
case stop, finish
}

/// 场次结束
class SiteTimeFinishedViewController: UIViewController {
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = .systemRed
        imageView.image = UIImage(named: "SBIconExclamation")
        return imageView
    }()
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        return label
    }()
    private lazy var siteTimeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemGreen
        label.font = UIFont.systemFont(ofSize: 14)
        return label
    }()
    private lazy var leftTimeLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemGreen
        label.font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .regular)
        return label
    }()
    private lazy var tipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()
    private lazy var okButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 8
        button.tintColor = .white
        button.setTitle("返回", for: .normal)
        button.addTarget(self, action: #selector(actionOk), for: .touchUpInside)
        return button
    }()
    
    private var leftTime: TimeInterval = 0 {
        didSet {
            updateLeftTimeLabel(leftTime)
            if leftTime <= 0 {
                mode = .finish
            }
        }
    }
    
    var mode: SiteTimeFinishedMode = .stop {
        didSet {
            if view.window != nil {
                updateUI()
            }
        }
    }
    
    // MARK: - Life cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
        updateUI()
    }
    
    // MARK: - Setup
    
    private func setup() {
        title = "场次结束"
        view.backgroundColor = .systemBackground
        
        NotificationCenter.default.addObserver(self, selector: #selector(siteLeftTimeUpdated), name: .SiteLeftTimeUpdated, object: nil)
    }
    
    // MARK: - Create UI
    
    private func createUI() {
        let contentView = UIView()
        view.addSubview(contentView)
        
        contentView.addSubview(imageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(siteTimeLabel)
        contentView.addSubview(leftTimeLabel)
        contentView.addSubview(tipLabel)
        contentView.addSubview(okButton)
        
        contentView.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.top.equalTo(round(UIScreen.main.bounds.height / 5))
        }
        
        imageView.snp.makeConstraints { make in
            make.top.equalTo(0)
            make.centerX.equalToSuperview()
            make.width.equalTo(88)
            make.height.equalTo(88)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(16)
            make.trailing.lessThanOrEqualTo(-16)
            make.centerX.equalToSuperview()
            make.top.equalTo(imageView.snp.bottom).offset(16)
        }
        
        siteTimeLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(16)
            make.trailing.lessThanOrEqualTo(-16)
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
        }
        
        leftTimeLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(16)
            make.trailing.lessThanOrEqualTo(-16)
            make.centerX.equalToSuperview()
            make.top.equalTo(siteTimeLabel.snp.bottom).offset(8)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(16)
            make.trailing.lessThanOrEqualTo(-16)
            make.centerX.equalToSuperview()
            make.top.equalTo(leftTimeLabel.snp.bottom).offset(8)
        }
        
        okButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(tipLabel.snp.bottom).offset(16)
            make.bottom.equalTo(0)
            make.width.equalTo(160)
            make.height.equalTo(40)
        }
    }
    
    // MARK: - Actions
    
    @objc private func actionOk() {
        dismiss(animated: false) {
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                appDelegate.showLogin()
            }
        }
    }
    
    // MARK: - Notifications
    
    @objc private func siteLeftTimeUpdated(_ notification: Notification) {
        if let userInfo = notification.userInfo, let leftTime = userInfo["leftTime"] as? TimeInterval {
            self.leftTime = leftTime
        }
    }
    
    private func updateUI() {
        switch mode {
        case .stop:
            titleLabel.text = "您的订单时间为"
            siteTimeLabel.text = getSiteTimeText()
            updateLeftTimeLabel(OrderManager.stopTipDelta)
            leftTimeLabel.snp.updateConstraints { make in
                make.top.equalTo(siteTimeLabel.snp.bottom).offset(8)
            }
            tipLabel.font = .systemFont(ofSize: 18)
            tipLabel.text = "发球机已自动停机，现在是捡球时间\n请将地面上的球收回发球机，\n感谢您的配合！"
            okButton.isHidden = true
        case .finish:
            titleLabel.text = "订单时间已结束！"
            siteTimeLabel.text = getSiteTimeText()
            leftTimeLabel.text = ""
            leftTimeLabel.snp.updateConstraints { make in
                make.top.equalTo(siteTimeLabel.snp.bottom).offset(0)
            }
            tipLabel.font = .systemFont(ofSize: 14)
            tipLabel.text = "离开前，请将地面上的球收回发球机，感谢您的协助！"
            okButton.isHidden = false
        }
    }
    
    private func updateLeftTimeLabel(_ leftTime: TimeInterval) {
        let timeText = getTimeText(leftTime)
        let text = "剩余时间：\(timeText)"
        let attr = NSMutableAttributedString(string: text)
        let range = (text as NSString).range(of: timeText)
        attr.addAttributes([.foregroundColor: UIColor.systemRed, .font: UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .regular)], range: range)
        leftTimeLabel.attributedText = attr
    }
    
    private func getSiteTimeText() -> String {
        if let siteTime = OrderManager.shared.siteTime {
            DateFormatter.default().dateFormat = "M月d日"
            let date = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
            DateFormatter.default().dateFormat = "HH:mm"
            let start = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
            let end = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.end))
            return "\(date)\(start)-\(end)（\(siteTime.site.name)）"
        } else {
            return "未知场次"
        }
    }
    
    private func getTimeText(_ time: TimeInterval) -> String {
        var total = time
        let minutes = Int(total / 60)
        total = total - TimeInterval(minutes * 60)
        let seconds = Int(total)
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

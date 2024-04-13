//
//  ScanResultViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/2.
//

import UIKit
import SnapKit

class ScanResultViewController: UIViewController {
    private lazy var closeButton = makeCloseButton()
    private lazy var imageView = makeImageView()
    private lazy var titleLabel = makeTitleLabel()
    private lazy var subtitleLabel = makeSecondaryLabel()
    private lazy var timeSiteLabel = makeSecondaryLabel()
    private lazy var timeTipLabel = makeSecondaryLabel()
    private lazy var tipLabel = makeSecondaryLabel()
    private lazy var videoView = UIView()
    private lazy var videoTitleLabel = makeVideoTitleLabel()
    private lazy var videoSwitch = makeVideoSwitch()
    private lazy var startButton = makeStartButton()
    
    var result: OrderResult!
    var closeAction: (() -> Void)?
    var startAction: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        createUI()
        updateUI()
    }
    
    private func setup() {
        title = "扫码结果"
        
        view.backgroundColor = .systemBackground
    }
    
    private func createUI() {
        view.addSubview(closeButton)
        
        let contentView = UIView()
        view.addSubview(contentView)
        
        contentView.addSubview(imageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(timeSiteLabel)
        contentView.addSubview(timeTipLabel)
        contentView.addSubview(tipLabel)
        
        videoView.addSubview(videoTitleLabel)
        videoView.addSubview(videoSwitch)
        contentView.addSubview(videoView)
        
        contentView.addSubview(startButton)
        
        closeButton.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(2)
            make.width.equalTo(40)
            make.height.equalTo(40)
        }
        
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
            make.leading.greaterThanOrEqualTo(20)
            make.trailing.lessThanOrEqualTo(-20)
            make.centerX.equalToSuperview()
            make.top.equalTo(imageView.snp.bottom).offset(16)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(20)
            make.trailing.lessThanOrEqualTo(-20)
            make.centerX.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(8)
        }
        
        timeSiteLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(20)
            make.trailing.lessThanOrEqualTo(-20)
            make.centerX.equalToSuperview()
            make.top.equalTo(subtitleLabel.snp.bottom).offset(8)
        }
        
        timeTipLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(20)
            make.trailing.lessThanOrEqualTo(-20)
            make.centerX.equalToSuperview()
            make.top.equalTo(timeSiteLabel.snp.bottom).offset(8)
        }
        
        tipLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(20)
            make.trailing.lessThanOrEqualTo(-20)
            make.centerX.equalToSuperview()
            make.top.equalTo(timeTipLabel.snp.bottom).offset(8)
        }
        
        videoView.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(20)
            make.trailing.lessThanOrEqualTo(-20)
            make.centerX.equalToSuperview()
            make.top.equalTo(tipLabel.snp.bottom).offset(32)
        }
        
        videoTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.centerY.equalToSuperview()
        }
        
        videoSwitch.snp.makeConstraints { make in
            make.leading.equalTo(videoTitleLabel.snp.trailing).offset(16)
            make.trailing.equalTo(0)
            make.top.equalTo(0)
            make.bottom.equalTo(0)
        }
        
        startButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(videoView.snp.bottom).offset(16)
            make.bottom.equalTo(0)
            make.width.equalTo(120)
            make.height.equalTo(40)
        }
    }
    
    private func makeCloseButton() -> UIButton {
        let button = UIButton(type: .system)
        button.tintColor = .systemGreen
        button.setImage(UIImage(systemName: "xmark.circle"), for: .normal)
        button.addTarget(self, action: #selector(actionClose), for: .touchUpInside)
        return button
    }
    
    private func makeImageView() -> UIImageView {
        let imageView = UIImageView()
        imageView.tintColor = .systemGreen
        imageView.image = UIImage(systemName: "checkmark.circle.fill")
        return imageView
    }
    
    private func makeTitleLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        return label
    }
    
    private func makeSecondaryLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = UIFont.systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }
    
    private func makeVideoTitleLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .label
        label.font = UIFont.systemFont(ofSize: 14)
        label.text = "球场自动录像"
        return label
    }
    
    private func makeVideoSwitch() -> UISwitch {
        let button = UISwitch()
        button.isOn = true
        return button
    }
    
    private func makeStartButton() -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemGreen
        button.layer.cornerRadius = 8
        button.tintColor = .white
        button.setTitle("立即开始", for: .normal)
        button.addTarget(self, action: #selector(actionStart), for: .touchUpInside)
        return button
    }
    
    @objc private func actionClose() {
        closeAction?()
    }
    
    @objc private func actionStart() {
        startAction?()
    }
    
    private func updateUI() {
        switch result {
        case .success(let siteTime):
            closeButton.isHidden = true
            
            imageView.tintColor = .systemGreen
            imageView.image = UIImage(systemName: "checkmark.circle.fill")
            titleLabel.text = "扫码成功"
            subtitleLabel.text = "您预定的场次是"
            
            timeSiteLabel.textColor = .systemGreen
            DateFormatter.default().dateFormat = "M月d日"
            let date = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
            DateFormatter.default().dateFormat = "HH:mm"
            let start = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
            let end = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.end))
            timeSiteLabel.text = "\(date)\(start)-\(end)（\(siteTime.site.name)）"
            timeSiteLabel.snp.updateConstraints { make in
                make.top.equalTo(subtitleLabel.snp.bottom).offset(8)
            }
            
            timeTipLabel.text = ""
            timeTipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeSiteLabel.snp.bottom).offset(0)
            }
            
            tipLabel.text = ""
            tipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeTipLabel.snp.bottom).offset(0)
            }
            
            videoView.isHidden = false
            startButton.isHidden = false
        case .noOrder:
            closeButton.isHidden = false
            
            imageView.tintColor = .systemRed
            imageView.image = UIImage(systemName: "exclamationmark.circle.fill")
            titleLabel.text = "暂无预订信息"
            subtitleLabel.text = "请先通过小程序预订场地，再扫码开机"
            
            timeSiteLabel.text = ""
            timeSiteLabel.snp.updateConstraints { make in
                make.top.equalTo(subtitleLabel.snp.bottom).offset(0)
            }
            
            timeTipLabel.text = ""
            timeTipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeSiteLabel.snp.bottom).offset(0)
            }
            
            tipLabel.text = ""
            tipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeTipLabel.snp.bottom).offset(0)
            }
            
            videoView.isHidden = true
            startButton.isHidden = true
        case .wrongSite(let siteTimes):
            closeButton.isHidden = false
            
            imageView.tintColor = .systemRed
            imageView.image = UIImage(systemName: "exclamationmark.circle.fill")
            titleLabel.text = "场地号错误"
            subtitleLabel.text = "您预定的场次是"
            
            timeSiteLabel.textColor = .systemGreen
            var text = ""
            for siteTime in siteTimes {
                DateFormatter.default().dateFormat = "M月d日"
                let date = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
                DateFormatter.default().dateFormat = "HH:mm"
                let start = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
                let end = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.end))
                text.append("\(date)\(start)-\(end)（\(siteTime.site.name)）\n")
            }
            text.removeLast()
            timeSiteLabel.text = text
            timeSiteLabel.snp.updateConstraints { make in
                make.top.equalTo(subtitleLabel.snp.bottom).offset(8)
            }
            
            timeTipLabel.text = ""
            timeTipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeSiteLabel.snp.bottom).offset(0)
            }
            
            let aString = NSMutableAttributedString()
            aString.append(NSAttributedString(string: "此处是", attributes: [.foregroundColor: UIColor.secondaryLabel]))
            aString.append(NSAttributedString(string: OrderManager.shared.selectedSite.name, attributes: [.foregroundColor: UIColor.systemRed]))
            aString.append(NSAttributedString(string: "，请对号入场扫码", attributes: [.foregroundColor: UIColor.secondaryLabel]))
            tipLabel.attributedText = aString
            tipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeTipLabel.snp.bottom).offset(8)
            }
            
            videoView.isHidden = true
            startButton.isHidden = true
        case .unarrivedTime(let siteTime):
            closeButton.isHidden = false
            
            imageView.tintColor = .systemRed
            imageView.image = UIImage(systemName: "exclamationmark.circle.fill")
            titleLabel.text = "未到预订时间"
            subtitleLabel.text = "您预定的场次是"
            
            timeSiteLabel.textColor = .systemGreen
            DateFormatter.default().dateFormat = "M月d日"
            let date = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
            DateFormatter.default().dateFormat = "HH:mm"
            let start = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
            let end = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.end))
            timeSiteLabel.text = "\(date)\(start)-\(end)（\(siteTime.site.name)）"
            timeSiteLabel.snp.updateConstraints { make in
                make.top.equalTo(subtitleLabel.snp.bottom).offset(8)
            }
            
            timeTipLabel.text = "可提前\(getTimeText(OrderManager.startDelta))扫码开机"
            timeTipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeSiteLabel.snp.bottom).offset(8)
            }
            
            let time = getTimeText(siteTime.start - Date().timeIntervalSince1970)
            let aString = NSMutableAttributedString()
            aString.append(NSAttributedString(string: "（剩余", attributes: [.foregroundColor: UIColor.secondaryLabel]))
            aString.append(NSAttributedString(string: time, attributes: [.foregroundColor: UIColor.systemRed]))
            aString.append(NSAttributedString(string: "）", attributes: [.foregroundColor: UIColor.secondaryLabel]))
            tipLabel.attributedText = aString
            tipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeTipLabel.snp.bottom).offset(8)
            }
            
            videoView.isHidden = true
            startButton.isHidden = true
        case .expiredTime(let siteTime):
            closeButton.isHidden = false
            
            imageView.tintColor = .systemRed
            imageView.image = UIImage(systemName: "exclamationmark.circle.fill")
            titleLabel.text = "已超过预订时间"
            subtitleLabel.text = "您预定的场次是"
            
            timeSiteLabel.textColor = .systemGreen
            DateFormatter.default().dateFormat = "M月d日"
            let date = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
            DateFormatter.default().dateFormat = "HH:mm"
            let start = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.start))
            let end = DateFormatter.default().string(from: Date(timeIntervalSince1970: siteTime.end))
            timeSiteLabel.text = "\(date)\(start)-\(end)（\(siteTime.site.name)）"
            timeSiteLabel.snp.updateConstraints { make in
                make.top.equalTo(subtitleLabel.snp.bottom).offset(8)
            }
            
            let time = getTimeText(Date().timeIntervalSince1970 - siteTime.end)
            let aString = NSMutableAttributedString()
            aString.append(NSAttributedString(string: "（已逾期", attributes: [.foregroundColor: UIColor.secondaryLabel]))
            aString.append(NSAttributedString(string: time, attributes: [.foregroundColor: UIColor.systemRed]))
            aString.append(NSAttributedString(string: "）", attributes: [.foregroundColor: UIColor.secondaryLabel]))
            timeTipLabel.attributedText = aString
            timeTipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeSiteLabel.snp.bottom).offset(8)
            }
            
            tipLabel.text = "如需重新订场，请通过小程序下单"
            tipLabel.snp.updateConstraints { make in
                make.top.equalTo(timeTipLabel.snp.bottom).offset(8)
            }
            
            videoView.isHidden = true
            startButton.isHidden = true
        default:
            break
        }
    }
    
    private func getTimeText(_ time: TimeInterval) -> String {
        var total = time
        let day = Int(time / 86400)
        total = total - TimeInterval(day * 86400)
        let hours = Int(total / 3600)
        total = total - TimeInterval(hours * 3600)
        let minutes = Int(total / 60)
        total = total - TimeInterval(minutes * 60)
        let seconds = Int(total)
        if day > 0 {
            return "\(day)天\(hours)小时\(minutes)分\(seconds)秒"
        } else if hours > 0 {
            return "\(hours)小时\(minutes)分\(seconds)秒"
        } else if minutes > 0 {
            return "\(minutes)分\(seconds)秒"
        } else {
            return "\(seconds)秒"
        }
    }
}

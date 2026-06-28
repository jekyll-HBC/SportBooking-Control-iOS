// SportBooking/View/ReplayBannerView.swift

import UIKit
import SnapKit

enum ReplayBannerState {
    case idle          // order not started yet
    case recording     // session in progress
    case readyToReplay // session ended, video available
}

final class ReplayBannerView: UIView {

    // MARK: - Public

    var onTap: (() -> Void)?

    // MARK: - Private subviews

    // Recording state
    private lazy var recDotView: UIView = {
        let v = UIView()
        v.backgroundColor = .systemRed
        v.layer.cornerRadius = 5
        return v
    }()
    private lazy var recLabel: UILabel = {
        let l = UILabel()
        l.text = "录像中"
        l.font = .systemFont(ofSize: 14, weight: .medium)
        l.textColor = .secondaryLabel
        return l
    }()
    private lazy var recSubLabel: UILabel = {
        let l = UILabel()
        l.text = "训练结束后可查看回放"
        l.font = .systemFont(ofSize: 12)
        l.textColor = .tertiaryLabel
        return l
    }()

    // Ready state
    private lazy var thumbView: UIView = {
        let v = UIView()
        v.backgroundColor = .systemGreen.withAlphaComponent(0.15)
        v.layer.cornerRadius = 8
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor.systemGreen.cgColor
        return v
    }()
    private lazy var thumbLabel: UILabel = {
        let l = UILabel()
        l.text = "▶"
        l.font = .systemFont(ofSize: 20)
        l.textColor = .systemGreen
        l.textAlignment = .center
        return l
    }()
    private lazy var replayTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "查看刚才的回放"
        l.font = .systemFont(ofSize: 14, weight: .semibold)
        l.textColor = .label
        return l
    }()
    private lazy var replaySubLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12)
        l.textColor = .systemGreen
        return l
    }()
    private lazy var arrowLabel: UILabel = {
        let l = UILabel()
        l.text = "›"
        l.font = .systemFont(ofSize: 22, weight: .light)
        l.textColor = .systemGreen
        return l
    }()

    // MARK: - State

    private(set) var state: ReplayBannerState = .idle {
        didSet { applyState() }
    }

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    // MARK: - Public API

    func setState(_ newState: ReplayBannerState, durationText: String? = nil) {
        state = newState
        if let text = durationText {
            replaySubLabel.text = text
        }
    }

    // MARK: - Private

    private func setup() {
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 12

        // Recording subviews
        addSubview(recDotView)
        addSubview(recLabel)
        addSubview(recSubLabel)

        recDotView.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(10)
        }
        recLabel.snp.makeConstraints { make in
            make.leading.equalTo(recDotView.snp.trailing).offset(8)
            make.top.equalTo(12)
        }
        recSubLabel.snp.makeConstraints { make in
            make.leading.equalTo(recLabel)
            make.top.equalTo(recLabel.snp.bottom).offset(2)
            make.bottom.equalTo(-12)
        }

        // Ready subviews
        addSubview(thumbView)
        thumbView.addSubview(thumbLabel)
        addSubview(replayTitleLabel)
        addSubview(replaySubLabel)
        addSubview(arrowLabel)

        thumbView.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(56)
            make.height.equalTo(40)
        }
        thumbLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        replayTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(thumbView.snp.trailing).offset(12)
            make.top.equalTo(12)
        }
        replaySubLabel.snp.makeConstraints { make in
            make.leading.equalTo(replayTitleLabel)
            make.top.equalTo(replayTitleLabel.snp.bottom).offset(2)
            make.bottom.equalTo(-12)
        }
        arrowLabel.snp.makeConstraints { make in
            make.trailing.equalTo(-16)
            make.centerY.equalToSuperview()
        }

        // Tap gesture
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)

        applyState()
        startPulseAnimation()
    }

    private func applyState() {
        switch state {
        case .idle:
            isHidden = true
        case .recording:
            isHidden = false
            backgroundColor = .secondarySystemBackground
            layer.borderWidth = 0
            // show recording views
            recDotView.isHidden = false
            recLabel.isHidden = false
            recSubLabel.isHidden = false
            // hide ready views
            thumbView.isHidden = true
            replayTitleLabel.isHidden = true
            replaySubLabel.isHidden = true
            arrowLabel.isHidden = true
        case .readyToReplay:
            isHidden = false
            backgroundColor = UIColor.systemGreen.withAlphaComponent(0.08)
            layer.borderWidth = 1.5
            layer.borderColor = UIColor.systemGreen.cgColor
            // hide recording views
            recDotView.isHidden = true
            recLabel.isHidden = true
            recSubLabel.isHidden = true
            // show ready views
            thumbView.isHidden = false
            replayTitleLabel.isHidden = false
            replaySubLabel.isHidden = false
            arrowLabel.isHidden = false
        }
    }

    private func startPulseAnimation() {
        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.fromValue = 1.0
        pulse.toValue = 0.3
        pulse.duration = 0.7
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        recDotView.layer.add(pulse, forKey: "pulse")
    }

    @objc private func handleTap() {
        guard state == .readyToReplay else { return }
        onTap?()
    }
}

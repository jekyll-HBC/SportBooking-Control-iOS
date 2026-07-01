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
    var onStateChanged: (() -> Void)?

    // MARK: - Subviews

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
        didSet {
            applyState()
            onStateChanged?()
        }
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
        backgroundColor = UIColor.systemGreen.withAlphaComponent(0.08)
        layer.cornerRadius = 12
        layer.borderWidth = 1.5
        layer.borderColor = UIColor.systemGreen.cgColor
        clipsToBounds = true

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

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)

        applyState()
    }

    private func applyState() {
        switch state {
        case .idle:
            break
        case .recording:
            replaySubLabel.text = "本次训练录像"
        case .readyToReplay:
            break // durationText set via setState(_:durationText:)
        }
    }

    @objc private func handleTap() {
        onTap?()
    }
}

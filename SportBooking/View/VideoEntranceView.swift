//
//  VideoEntranceView.swift
//  SportBooking
//

import UIKit
import SnapKit

final class VideoEntranceView: UIView {

    var onTap: (() -> Void)?

    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.backgroundColor = .systemGray5
        imageView.layer.cornerRadius = 4
        imageView.layer.masksToBounds = true
        imageView.contentMode = .scaleAspectFill

        let playImageView = UIImageView()
        playImageView.tintColor = .white.withAlphaComponent(0.8)
        playImageView.image = UIImage(systemName: "play.circle.fill")
        imageView.addSubview(playImageView)
        playImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(32)
        }
        return imageView
    }()

    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .label
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.text = "查看刚才的回放"
        return label
    }()

    private lazy var contentLabel: UILabel = {
        let label = UILabel()
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 14)
        label.text = "本次训练录像"
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .systemBackground
        layer.cornerRadius = 4
        clipsToBounds = true
        createUI()
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))

        // 封面：已有缩略图直接显示，之后通过通知更新
        imageView.image = TrainingSessionManager.shared.courtThumbnail
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(onThumbnailUpdated),
            name: .CourtThumbnailUpdated,
            object: nil
        )
    }

    required init?(coder: NSCoder) { fatalError() }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Public

    func setSubtitle(_ text: String) {
        contentLabel.text = text
    }

    // MARK: - Private

    private func createUI() {
        addSubview(imageView)
        addSubview(titleLabel)
        addSubview(contentLabel)

        imageView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.centerY.equalToSuperview()
            make.width.equalTo(80)
            make.height.equalTo(56)
        }
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(imageView.snp.trailing).offset(8)
            make.trailing.lessThanOrEqualTo(-8)
            make.top.equalTo(imageView).offset(2)
        }
        contentLabel.snp.makeConstraints { make in
            make.leading.equalTo(imageView.snp.trailing).offset(8)
            make.trailing.lessThanOrEqualTo(-8)
            make.bottom.equalTo(imageView).offset(-2)
        }
    }

    @objc private func onThumbnailUpdated() {
        imageView.image = TrainingSessionManager.shared.courtThumbnail
    }

    @objc private func handleTap() {
        onTap?()
    }
}

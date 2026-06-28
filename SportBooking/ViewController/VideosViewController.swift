// SportBooking/ViewController/VideosViewController.swift

import UIKit
import SnapKit
import EZOpenSDKFramework

final class VideosViewController: UIViewController {

    // MARK: - Subviews

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.register(VideoSessionCell.self, forCellReuseIdentifier: VideoSessionCell.reuseId)
        tv.dataSource = self
        tv.delegate = self
        tv.rowHeight = 80
        return tv
    }()

    private lazy var emptyLabel: UILabel = {
        let l = UILabel()
        l.text = "本次订单暂无录像\n训练后将自动显示"
        l.numberOfLines = 0
        l.textAlignment = .center
        l.textColor = .secondaryLabel
        l.font = .systemFont(ofSize: 16)
        return l
    }()

    // MARK: - Data

    /// Mirrors TrainingSessionManager.sessions — refreshed on viewWillAppear.
    private var sessions: [TrainingSession] = []

    // MARK: - Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "录像"
        view.backgroundColor = .systemGroupedBackground
        view.addSubview(tableView)
        view.addSubview(emptyLabel)

        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
        emptyLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualTo(32)
            make.trailing.lessThanOrEqualTo(-32)
        }

        NotificationCenter.default.addObserver(self, selector: #selector(onSessionsChanged),
                                               name: .TrainingSessionEnded, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onSessionsChanged),
                                               name: .TrainingSessionStarted, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadSessions()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Data loading

    @objc private func onSessionsChanged() {
        DispatchQueue.main.async { self.reloadSessions() }
    }

    private func reloadSessions() {
        sessions = TrainingSessionManager.shared.sessions.reversed()
        let isEmpty = sessions.isEmpty
        tableView.isHidden = isEmpty
        emptyLabel.isHidden = !isEmpty
        tableView.reloadData()

        // For complete sessions that don't yet have a recordFile, trigger NVR fetch
        for (i, session) in sessions.enumerated() where session.isComplete && session.recordFile == nil {
            fetchRecordFile(for: session, atIndex: i)
        }
    }

    private func fetchRecordFile(for session: TrainingSession, atIndex index: Int) {
        guard let siteTime = OrderManager.shared.siteTime else { return }
        let site = siteTime.site
        guard let deviceToken = site.device_token, !deviceToken.isEmpty else { return }
        guard let end = session.endTime else { return }

        let deviceSerial = deviceToken
        let cameraNo: Int32 = 1

        EZOpenSDK.searchRecordFile(byDay: deviceSerial,
                                   cameraNo: cameraNo,
                                   startTime: session.startTime,
                                   stopTime: end) { [weak self] recordFiles, _ in
            guard let self = self,
                  let files = recordFiles as? [EZRecordFile],
                  let file = files.first else { return }
            TrainingSessionManager.shared.setRecordFile(file, for: session)
            DispatchQueue.main.async {
                self.sessions = TrainingSessionManager.shared.sessions.reversed()
                self.tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
            }
        }
    }
}

// MARK: - UITableViewDataSource / Delegate

extension VideosViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sessions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withReuseIdentifier: VideoSessionCell.reuseId, for: indexPath) as! VideoSessionCell
        cell.configure(with: sessions[indexPath.row], index: sessions.count - indexPath.row)
        return cell
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sessions.isEmpty ? nil : "本次订单录像"
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let session = sessions[indexPath.row]
        guard let file = session.recordFile else {
            HUD.show(status: .error, subtitle: "录像文件获取中，请稍后", direction: .horizontal)
            return
        }
        let vc = VideoViewController()
        vc.replayMode = true
        vc.recordFile = file
        navigationController?.pushViewController(vc, animated: true)
    }
}

// MARK: - VideoSessionCell

final class VideoSessionCell: UITableViewCell {
    static let reuseId = "VideoSessionCell"

    private lazy var groupLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 15, weight: .semibold)
        return l
    }()
    private lazy var timeLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13)
        l.textColor = .secondaryLabel
        return l
    }()
    private lazy var durationLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13)
        l.textColor = .systemGreen
        return l
    }()
    private lazy var statusIcon: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 20)
        l.textAlignment = .center
        return l
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        accessoryType = .disclosureIndicator

        contentView.addSubview(statusIcon)
        contentView.addSubview(groupLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(durationLabel)

        statusIcon.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(32)
        }
        groupLabel.snp.makeConstraints { make in
            make.leading.equalTo(statusIcon.snp.trailing).offset(12)
            make.top.equalTo(14)
        }
        timeLabel.snp.makeConstraints { make in
            make.leading.equalTo(groupLabel)
            make.top.equalTo(groupLabel.snp.bottom).offset(4)
        }
        durationLabel.snp.makeConstraints { make in
            make.leading.equalTo(groupLabel)
            make.top.equalTo(timeLabel.snp.bottom).offset(2)
        }
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(with session: TrainingSession, index: Int) {
        groupLabel.text = "第 \(index) 组训练"

        let fmt = DateFormatter()
        fmt.dateFormat = "HH:mm:ss"
        let startStr = fmt.string(from: session.startTime)
        if let end = session.endTime {
            let endStr = fmt.string(from: end)
            timeLabel.text = "\(startStr) — \(endStr)"
        } else {
            timeLabel.text = "\(startStr) — 录像中..."
        }

        if let dur = session.duration {
            let mins = Int(dur) / 60
            let secs = Int(dur) % 60
            durationLabel.text = "\(mins)分\(secs)秒"
        } else {
            durationLabel.text = ""
        }

        if !session.isComplete {
            statusIcon.text = "🔴"
        } else if session.recordFile != nil {
            statusIcon.text = "▶️"
        } else {
            statusIcon.text = "⏳"
        }
    }
}

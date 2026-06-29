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

    // MARK: - Data

    @objc private func onSessionsChanged() {
        DispatchQueue.main.async { self.reloadSessions() }
    }

    private func reloadSessions() {
        sessions = TrainingSessionManager.shared.sessions.reversed()
        let isEmpty = sessions.isEmpty
        tableView.isHidden = isEmpty
        emptyLabel.isHidden = !isEmpty
        tableView.reloadData()

        // 已完成、未获取到录像文件、且未标记失败的 session，触发 NVR 查询
        for (i, session) in sessions.enumerated() where session.isComplete && session.recordFile == nil && !session.recordFetchFailed {
            fetchRecordFile(for: session, atIndex: i)
        }
    }

    // MARK: - NVR 录像查询

    private func fetchRecordFile(for session: TrainingSession, atIndex index: Int) {
        guard let end = session.endTime else { return }

        // 1. 优先用 session 里缓存的 camera，其次用 TrainingSessionManager 的缓存
        if let camera = session.camera ?? TrainingSessionManager.shared.cachedCamera {
            queryNVR(deviceSerial: camera.device_serial,
                     cameraNo: camera.channel_no,
                     session: session,
                     atIndex: index)
            return
        }

        // 2. 没有缓存时先去后端取摄像头信息
        guard let siteId = OrderManager.shared.siteTime?.site._id else { return }

        Endpoint.getSiteCameraList(siteId: siteId) { [weak self] data, error in
            guard let self = self else { return }
            guard let data = data,
                  let cameraList = try? JSONDecoder().decode(CameraList.self, from: data),
                  let camera = cameraList.data.first else {
                return
            }

            // 缓存，下次直接用
            TrainingSessionManager.shared.cachedCamera = camera

            self.queryNVR(deviceSerial: camera.device_serial,
                          cameraNo: camera.channel_no,
                          session: session,
                          atIndex: index)
        }
    }

    private func queryNVR(deviceSerial: String, cameraNo: Int, session: TrainingSession, atIndex index: Int) {
        guard let endTime = session.endTime else { return }

        EZOpenSDK.searchRecordFile(fromDevice: deviceSerial,
                                             cameraNo: cameraNo,
                                             beginTime: session.startTime,
                                             endTime: endTime) { [weak self] records, error in
            guard let self = self else { return }

            guard let records = records as? [EZDeviceRecordFile], let file = records.first else {
                TrainingSessionManager.shared.markRecordFetchFailed(for: session)
                DispatchQueue.main.async {
                    self.sessions = TrainingSessionManager.shared.sessions.reversed()
                    self.tableView.reloadData()
                }
                return
            }

            TrainingSessionManager.shared.setRecordFile(file, for: session)
            DispatchQueue.main.async {
                self.sessions = TrainingSessionManager.shared.sessions.reversed()
                if index < self.sessions.count {
                    self.tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
                }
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
        let cell = tableView.dequeueReusableCell(withIdentifier: VideoSessionCell.reuseId, for: indexPath) as! VideoSessionCell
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
            let msg = session.recordFetchFailed ? "该组训练暂无对应录像" : "录像获取中，请稍后"
            HUD.show(status: .error, subtitle: msg, direction: .horizontal)
            return
        }
        guard let camera = session.camera ?? TrainingSessionManager.shared.cachedCamera else {
            HUD.show(status: .error, subtitle: "摄像头信息获取失败", direction: .horizontal)
            return
        }

        let vc = VideoViewController()
        vc.replayMode = true
        vc.replayCamera = camera
        vc.replayDeviceFile = file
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
            timeLabel.text = "\(startStr) — \(fmt.string(from: end))"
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
        } else if session.recordFetchFailed {
            statusIcon.text = "✗"
            durationLabel.textColor = .secondaryLabel
            durationLabel.text = "暂无录像"
        } else {
            statusIcon.text = "⏳"
        }
    }
}

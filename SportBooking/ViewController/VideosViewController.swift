// SportBooking/ViewController/VideosViewController.swift

import UIKit
import SnapKit
#if !targetEnvironment(simulator)
import EZOpenSDKFramework
#endif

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

#if targetEnvironment(simulator)
    // 模拟器：1.5 秒后模拟"已获取"，方便测试完整 UI 流程
    private func fetchRecordFile(for session: TrainingSession, atIndex index: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self else { return }
            TrainingSessionManager.shared.setRecordFile(EZDeviceRecordFile(), for: session)
            self.sessions = TrainingSessionManager.shared.sessions.reversed()
            if index < self.sessions.count {
                self.tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
            }
        }
    }
#else
    private func fetchRecordFile(for session: TrainingSession, atIndex index: Int) {
        guard let end = session.endTime else { return }

        if let camera = session.camera ?? TrainingSessionManager.shared.cachedCamera {
            queryNVR(deviceSerial: camera.device_serial,
                     cameraNo: camera.channel_no,
                     session: session,
                     atIndex: index)
            return
        }

        guard let siteId = OrderManager.shared.siteTime?.site._id else { return }

        Endpoint.getSiteCameraList(siteId: siteId) { [weak self] data, error in
            guard let self = self else { return }
            guard let data = data,
                  let cameraList = try? JSONDecoder().decode(CameraList.self, from: data),
                  let camera = cameraList.data.first else {
                return
            }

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
#endif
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

        guard session.isComplete else {
            // 录制中，不响应点击
            return
        }

        guard let file = session.recordFile else {
            let msg = session.recordFetchFailed ? "该组训练暂无对应录像" : "录像获取中，请稍后"
            HUD.show(status: .error, subtitle: msg, direction: .horizontal)
            return
        }
        #if targetEnvironment(simulator)
        let vc = VideoViewController()
        vc.replayMode = true
        vc.replayDeviceFile = file
        navigationController?.pushViewController(vc, animated: true)
        #else
        guard let camera = session.camera ?? TrainingSessionManager.shared.cachedCamera else {
            HUD.show(status: .error, subtitle: "摄像头信息获取失败", direction: .horizontal)
            return
        }
        let vc = VideoViewController()
        vc.replayMode = true
        vc.replayCamera = camera
        vc.replayDeviceFile = file
        navigationController?.pushViewController(vc, animated: true)
        #endif
    }
}

// MARK: - VideoSessionCell

final class VideoSessionCell: UITableViewCell {
    static let reuseId = "VideoSessionCell"

    // Thumbnail container (56×40, dark grey background + SF Symbol icon)
    private lazy var thumbnailContainerView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(red: 44/255, green: 44/255, blue: 46/255, alpha: 1)
        v.layer.cornerRadius = 8
        v.clipsToBounds = true
        return v
    }()
    private lazy var thumbnailIconView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    // Red dot shown only when recording
    private lazy var thumbnailDotView: UIView = {
        let v = UIView()
        v.backgroundColor = .systemRed
        v.layer.cornerRadius = 4
        return v
    }()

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

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        contentView.addSubview(thumbnailContainerView)
        thumbnailContainerView.addSubview(thumbnailIconView)
        thumbnailContainerView.addSubview(thumbnailDotView)
        contentView.addSubview(groupLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(durationLabel)

        thumbnailContainerView.snp.makeConstraints { make in
            make.leading.equalTo(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(56)
            make.height.equalTo(40)
        }
        thumbnailIconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(22)
        }
        thumbnailDotView.snp.makeConstraints { make in
            make.top.equalTo(4)
            make.trailing.equalTo(-4)
            make.width.height.equalTo(8)
        }

        groupLabel.snp.makeConstraints { make in
            make.leading.equalTo(thumbnailContainerView.snp.trailing).offset(12)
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
            durationLabel.textColor = .systemGreen
        } else {
            durationLabel.text = ""
        }

        if !session.isComplete {
            // 录制中：红色 video.fill 图标，容器半透明，不可点
            thumbnailIconView.image = UIImage(systemName: "video.fill")
            thumbnailIconView.tintColor = .systemRed
            thumbnailDotView.isHidden = false
            thumbnailContainerView.alpha = 0.4
            accessoryType = .none
            isUserInteractionEnabled = true // handled at didSelectRow level
        } else if session.recordFile != nil {
            // 可播放
            thumbnailIconView.image = UIImage(systemName: "play.fill")
            thumbnailIconView.tintColor = .systemGreen
            thumbnailDotView.isHidden = true
            thumbnailContainerView.alpha = 1.0
            accessoryType = .disclosureIndicator
        } else if session.recordFetchFailed {
            // 获取失败
            thumbnailIconView.image = UIImage(systemName: "xmark")
            thumbnailIconView.tintColor = .secondaryLabel
            thumbnailDotView.isHidden = true
            thumbnailContainerView.alpha = 1.0
            accessoryType = .none
            durationLabel.textColor = .secondaryLabel
            durationLabel.text = "暂无录像"
        } else {
            // 获取中
            thumbnailIconView.image = UIImage(systemName: "clock")
            thumbnailIconView.tintColor = .secondaryLabel
            thumbnailDotView.isHidden = true
            thumbnailContainerView.alpha = 1.0
            accessoryType = .none
        }
    }
}

// SportBooking/ViewController/VideosViewController.swift

import UIKit
import SnapKit
#if !targetEnvironment(simulator)
import EZOpenSDKFramework
#endif

final class VideosViewController: UIViewController {

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.register(VideoPlayerCell.self, forCellReuseIdentifier: VideoPlayerCell.reuseId)
        tv.dataSource = self
        tv.separatorStyle = .none
        tv.backgroundColor = .systemGroupedBackground
        tv.estimatedRowHeight = 360
        tv.rowHeight = UITableView.automaticDimension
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

    private var sessions: [TrainingSession] = []
    private weak var currentPlayingCell: VideoPlayerCell?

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

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        currentPlayingCell?.stopPlayback()
        currentPlayingCell = nil
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func onSessionsChanged() {
        DispatchQueue.main.async { self.reloadSessions() }
    }

    private func reloadSessions() {
        sessions = TrainingSessionManager.shared.sessions.reversed()
        let isEmpty = sessions.isEmpty
        tableView.isHidden = isEmpty
        emptyLabel.isHidden = !isEmpty
        tableView.reloadData()

        for (i, session) in sessions.enumerated() where session.isComplete && session.recordFile == nil && !session.recordFetchFailed {
            fetchRecordFile(for: session, atIndex: i)
        }
    }

    // MARK: - NVR 录像查询

#if targetEnvironment(simulator)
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
        if let camera = session.camera ?? TrainingSessionManager.shared.cachedCamera {
            queryNVR(deviceSerial: camera.device_serial, cameraNo: camera.channel_no, session: session, atIndex: index)
            return
        }

        guard let siteId = OrderManager.shared.siteTime?.site._id else { return }

        Endpoint.getSiteCameraList(siteId: siteId) { [weak self] data, error in
            guard let self else { return }
            guard let data,
                  let cameraList = try? JSONDecoder().decode(CameraList.self, from: data),
                  let camera = cameraList.data.first else { return }
            TrainingSessionManager.shared.cachedCamera = camera
            self.queryNVR(deviceSerial: camera.device_serial, cameraNo: camera.channel_no, session: session, atIndex: index)
        }
    }

    private func queryNVR(deviceSerial: String, cameraNo: Int, session: TrainingSession, atIndex index: Int) {
        guard let endTime = session.endTime else { return }
        EZOpenSDK.searchRecordFile(fromDevice: deviceSerial, cameraNo: cameraNo, beginTime: session.startTime, endTime: endTime) { [weak self] records, error in
            guard let self else { return }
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

// MARK: - UITableViewDataSource

extension VideosViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sessions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: VideoPlayerCell.reuseId, for: indexPath) as! VideoPlayerCell
        let session = sessions[indexPath.row]
        cell.configure(with: session, index: sessions.count - indexPath.row)
        cell.onPlayRequested = { [weak self, weak cell] in
            guard let self, let cell else { return }
            if self.currentPlayingCell !== cell {
                self.currentPlayingCell?.stopPlayback()
                self.currentPlayingCell = cell
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sessions.isEmpty ? nil : "本次订单录像"
    }
}

// MARK: - VideoPlayerCell

final class VideoPlayerCell: UITableViewCell {
    static let reuseId = "VideoPlayerCell"

    var onPlayRequested: (() -> Void)?

    // MARK: - Subviews

    private let playerContainerView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(red: 15/255, green: 15/255, blue: 15/255, alpha: 1)
        v.clipsToBounds = true
        return v
    }()

    private lazy var stateLabel: UILabel = {
        let l = UILabel()
        l.numberOfLines = 2
        l.textAlignment = .center
        l.textColor = .secondaryLabel
        l.font = .systemFont(ofSize: 14)
        return l
    }()

    private lazy var recordingDotView: UIView = {
        let v = UIView()
        v.backgroundColor = .systemRed
        v.layer.cornerRadius = 5
        v.isHidden = true
        return v
    }()

    private let groupLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 15, weight: .semibold)
        return l
    }()

    private let timeLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13)
        l.textColor = .secondaryLabel
        l.textAlignment = .right
        return l
    }()

    private let durationLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13)
        l.textColor = .systemGreen
        return l
    }()

    private lazy var playPauseButton: UIButton = {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: "play.fill"), for: .normal)
        b.tintColor = .label
        b.addTarget(self, action: #selector(handlePlayPause), for: .touchUpInside)
        return b
    }()

    private let progressSlider: UISlider = {
        let s = UISlider()
        s.minimumTrackTintColor = .systemGreen
        s.thumbTintColor = .systemGreen
        s.value = 0
        return s
    }()

    private let currentTimeLabel: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        l.textColor = .secondaryLabel
        l.text = "0:00"
        l.setContentHuggingPriority(.required, for: .horizontal)
        return l
    }()

    private let totalTimeLabel: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        l.textColor = .secondaryLabel
        l.text = "0:00"
        l.setContentHuggingPriority(.required, for: .horizontal)
        return l
    }()

    // MARK: - State

    private var isPlaying = false
    private var totalDuration: TimeInterval = 0
    private var playStartDate: Date?
    private var progressTimer: Timer?
    private var isSeeking = false

    #if !targetEnvironment(simulator)
    private var player: EZPlayer?
    private var storedSession: TrainingSession?
    #endif

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func prepareForReuse() {
        super.prepareForReuse()
        stopPlayback()
    }

    // MARK: - UI

    private func setupUI() {
        let card = UIView()
        card.backgroundColor = .systemBackground
        card.layer.cornerRadius = 12
        card.clipsToBounds = true
        contentView.addSubview(card)

        card.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.trailing.equalTo(-12)
            make.top.equalTo(6)
            make.bottom.equalTo(-6)
        }

        // Video container — 16:9
        card.addSubview(playerContainerView)
        playerContainerView.addSubview(stateLabel)
        playerContainerView.addSubview(recordingDotView)

        playerContainerView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(playerContainerView.snp.width).multipliedBy(9.0 / 16.0)
        }
        stateLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualTo(20)
            make.trailing.lessThanOrEqualTo(-20)
        }
        recordingDotView.snp.makeConstraints { make in
            make.top.equalTo(10)
            make.trailing.equalTo(-10)
            make.width.height.equalTo(10)
        }

        // Info row
        card.addSubview(groupLabel)
        card.addSubview(timeLabel)
        card.addSubview(durationLabel)

        groupLabel.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.top.equalTo(playerContainerView.snp.bottom).offset(10)
        }
        timeLabel.snp.makeConstraints { make in
            make.trailing.equalTo(-12)
            make.centerY.equalTo(groupLabel)
            make.leading.greaterThanOrEqualTo(groupLabel.snp.trailing).offset(8)
        }
        durationLabel.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.top.equalTo(groupLabel.snp.bottom).offset(2)
        }

        // Controls row
        card.addSubview(playPauseButton)
        card.addSubview(currentTimeLabel)
        card.addSubview(progressSlider)
        card.addSubview(totalTimeLabel)

        playPauseButton.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.top.equalTo(durationLabel.snp.bottom).offset(10)
            make.bottom.equalTo(-14)
            make.width.height.equalTo(28)
        }
        currentTimeLabel.snp.makeConstraints { make in
            make.leading.equalTo(playPauseButton.snp.trailing).offset(8)
            make.centerY.equalTo(playPauseButton)
        }
        totalTimeLabel.snp.makeConstraints { make in
            make.trailing.equalTo(-12)
            make.centerY.equalTo(playPauseButton)
        }
        progressSlider.snp.makeConstraints { make in
            make.leading.equalTo(currentTimeLabel.snp.trailing).offset(8)
            make.trailing.equalTo(totalTimeLabel.snp.leading).offset(-8)
            make.centerY.equalTo(playPauseButton)
        }

        progressSlider.addTarget(self, action: #selector(sliderTouchDown), for: .touchDown)
        progressSlider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        progressSlider.addTarget(self, action: #selector(sliderReleased), for: [.touchUpInside, .touchUpOutside])
    }

    // MARK: - Configure

    func configure(with session: TrainingSession, index: Int) {
        #if !targetEnvironment(simulator)
        storedSession = session
        #endif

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
            totalDuration = dur
            let mins = Int(dur) / 60
            let secs = Int(dur) % 60
            durationLabel.text = "\(mins)分\(secs)秒"
            durationLabel.textColor = .systemGreen
            totalTimeLabel.text = formatTime(dur)
        } else {
            totalDuration = 0
            durationLabel.text = session.isComplete ? "" : "录制中..."
            durationLabel.textColor = .secondaryLabel
            totalTimeLabel.text = "--:--"
        }

        updatePlayerState(session: session)
    }

    private func updatePlayerState(session: TrainingSession) {
        if !session.isComplete {
            // 录制中
            stateLabel.text = "录像中..."
            stateLabel.textColor = .systemRed
            recordingDotView.isHidden = false
            setControlsEnabled(false)
        } else if session.recordFetchFailed {
            stateLabel.text = "暂无对应录像"
            stateLabel.textColor = .secondaryLabel
            recordingDotView.isHidden = true
            setControlsEnabled(false)
        } else if session.recordFile == nil {
            stateLabel.text = "录像获取中..."
            stateLabel.textColor = .secondaryLabel
            recordingDotView.isHidden = true
            setControlsEnabled(false)
        } else {
            // 可播放
            recordingDotView.isHidden = true
            #if targetEnvironment(simulator)
            stateLabel.text = "模拟器不支持视频播放\n请在真机上测试"
            stateLabel.textColor = .secondaryLabel
            #else
            stateLabel.text = nil
            #endif
            setControlsEnabled(true)
        }
    }

    private func setControlsEnabled(_ enabled: Bool) {
        playPauseButton.isEnabled = enabled
        progressSlider.isEnabled = enabled
        playPauseButton.tintColor = enabled ? .label : .tertiaryLabel
    }

    // MARK: - Playback

    @objc private func handlePlayPause() {
        if isPlaying {
            pausePlayback()
        } else {
            onPlayRequested?()
            startPlayback()
        }
    }

    func startPlayback() {
        guard !isPlaying else { return }
        isPlaying = true
        let elapsed = TimeInterval(progressSlider.value) * totalDuration
        playStartDate = Date().addingTimeInterval(-elapsed)
        playPauseButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
        startProgressTimer()

        #if !targetEnvironment(simulator)
        guard let session = storedSession,
              let file = session.recordFile,
              let cam = session.camera ?? TrainingSessionManager.shared.cachedCamera else { return }
        if player == nil {
            player = EZOpenSDK.createPlayer(withDeviceSerial: cam.device_serial, cameraNo: cam.channel_no)
            player?.setPlayerView(playerContainerView)
        }
        player?.startPlayback(fromDevice: file)
        #endif
    }

    func pausePlayback() {
        guard isPlaying else { return }
        isPlaying = false
        playPauseButton.setImage(UIImage(systemName: "play.fill"), for: .normal)
        progressTimer?.invalidate()

        #if !targetEnvironment(simulator)
        player?.stopPlayback()
        #endif
    }

    func stopPlayback() {
        isPlaying = false
        playPauseButton.setImage(UIImage(systemName: "play.fill"), for: .normal)
        progressTimer?.invalidate()
        progressTimer = nil
        progressSlider.value = 0
        currentTimeLabel.text = "0:00"

        #if !targetEnvironment(simulator)
        player?.stopPlayback()
        player = nil
        #endif
    }

    // MARK: - Progress

    private func startProgressTimer() {
        progressTimer?.invalidate()
        guard totalDuration > 0 else { return }
        progressTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.tickProgress()
        }
    }

    private func tickProgress() {
        guard isPlaying, !isSeeking, let start = playStartDate, totalDuration > 0 else { return }
        let elapsed = min(Date().timeIntervalSince(start), totalDuration)
        progressSlider.value = Float(elapsed / totalDuration)
        currentTimeLabel.text = formatTime(elapsed)
        if elapsed >= totalDuration {
            progressTimer?.invalidate()
            isPlaying = false
            playPauseButton.setImage(UIImage(systemName: "play.fill"), for: .normal)
        }
    }

    @objc private func sliderTouchDown() {
        isSeeking = true
        progressTimer?.invalidate()
    }

    @objc private func sliderChanged() {
        currentTimeLabel.text = formatTime(TimeInterval(progressSlider.value) * totalDuration)
    }

    @objc private func sliderReleased() {
        isSeeking = false
        let t = TimeInterval(progressSlider.value) * totalDuration
        playStartDate = Date().addingTimeInterval(-t)
        if isPlaying { startProgressTimer() }
        #if !targetEnvironment(simulator)
        // player?.seek(toTime: Int32(t))  // connect to EZPlayer seek API when available
        #endif
    }

    private func formatTime(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds))
        if s >= 3600 {
            return String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
        }
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

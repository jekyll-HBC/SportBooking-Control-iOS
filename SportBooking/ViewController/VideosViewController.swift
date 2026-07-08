// SportBooking/ViewController/VideosViewController.swift

import UIKit
import SnapKit
#if !targetEnvironment(simulator)
import EZOpenSDKFramework
#endif

// MARK: - VideosViewController

final class VideosViewController: UIViewController {

    // MARK: - Subviews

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

    // MARK: - State

    private var sessions: [TrainingSession] = []
    private weak var currentPlayingCell: VideoPlayerCell?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "录像"
        view.backgroundColor = .systemGroupedBackground

        let tipBanner = makeTipBanner()
        view.addSubview(tipBanner)
        view.addSubview(tableView)
        view.addSubview(emptyLabel)

        tipBanner.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(36)
        }
        tableView.snp.makeConstraints { make in
            make.top.equalTo(tipBanner.snp.bottom)
            make.leading.trailing.bottom.equalTo(view.safeAreaLayoutGuide)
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
        NotificationCenter.default.addObserver(self, selector: #selector(onThumbnailUpdated),
                                               name: .CourtThumbnailUpdated, object: nil)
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

    // MARK: - Setup

    private func makeTipBanner() -> UIView {
        let banner = UIView()
        banner.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.15)
        let label = UILabel()
        label.text = "完整录像可上 TT 网球小程序查看"
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = UIColor(red: 0.6, green: 0.45, blue: 0, alpha: 1)
        label.textAlignment = .center
        banner.addSubview(label)
        label.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16))
        }
        return banner
    }

    // MARK: - Data

    @objc private func onSessionsChanged() {
        DispatchQueue.main.async { self.reloadSessions() }
    }

    @objc private func onThumbnailUpdated() {
        tableView.reloadData()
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
        print("[Video] fetchRecordFile: startTime=\(session.startTime), endTime=\(String(describing: session.endTime))")
        if let camera = session.camera ?? TrainingSessionManager.shared.cachedCamera {
            print("[Video] 有缓存摄像头: serial=\(camera.device_serial), channel=\(camera.channel_no)")
            queryNVR(deviceSerial: camera.device_serial, cameraNo: camera.channel_no, session: session, atIndex: index)
            return
        }

        guard let siteId = session.siteId ?? OrderManager.shared.siteTime?.site._id else {
            print("[Video] ❌ siteTime 为空且无缓存摄像头，标记为暂无录像")
            TrainingSessionManager.shared.markRecordFetchFailed(for: session)
            DispatchQueue.main.async {
                self.sessions = TrainingSessionManager.shared.sessions.reversed()
                self.tableView.reloadData()
            }
            return
        }
        print("[Video] 查询摄像头列表 siteId=\(siteId)")

        Endpoint.getSiteCameraList(siteId: siteId) { [weak self] data, error in
            guard let self else { return }
            if let error { print("[Video] ❌ getSiteCameraList 失败: \(error)") }
            guard let data,
                  let cameraList = try? JSONDecoder().decode(CameraList.self, from: data),
                  let camera = cameraList.data.first else {
                print("[Video] ❌ 摄像头列表为空或解码失败")
                return
            }
            print("[Video] ✅ 摄像头: serial=\(camera.device_serial), channel=\(camera.channel_no)")
            TrainingSessionManager.shared.setCameraIfNeeded(camera)
            self.queryNVR(deviceSerial: camera.device_serial, cameraNo: camera.channel_no, session: session, atIndex: index)
        }
    }

    private func queryNVR(deviceSerial: String, cameraNo: Int, session: TrainingSession, atIndex index: Int) {
        guard let endTime = session.endTime else { return }
        print("[Video] searchRecordFile: \(session.startTime) → \(endTime)  serial=\(deviceSerial) ch=\(cameraNo)")
        EZOpenSDK.searchRecordFile(fromDevice: deviceSerial, cameraNo: cameraNo, beginTime: session.startTime, endTime: endTime) { [weak self] records, error in
            guard let self else { return }
            if let error { print("[Video] ❌ searchRecordFile 错误: \(error)") }
            guard let records = records as? [EZDeviceRecordFile], let file = records.first else {
                print("[Video] ❌ 未找到对应录像（共 \(records.count) 条）")
                TrainingSessionManager.shared.markRecordFetchFailed(for: session)
                DispatchQueue.main.async {
                    self.sessions = TrainingSessionManager.shared.sessions.reversed()
                    self.tableView.reloadData()
                }
                return
            }
            print("[Video] ✅ 找到录像文件")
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

    // MARK: - Player state

    private enum PlayerDisplayState {
        case idle        // 等待 recordFile（录像获取中 / 暂无录像）
        case recording   // session 未结束
        case ready       // 有 recordFile，未播放
        case buffering   // 已调用 startPlayback，等待首帧
        case playing     // 正在播放
        case paused      // 已暂停
    }

    private var displayState: PlayerDisplayState = .idle {
        didSet { applyDisplayState() }
    }

    // MARK: - Subviews — player container
    // 层级（由底到顶）: playerContainerView > ezPlayerLayer(EZPlayer注入) > thumbnailImageView > stateLabel/dot/loading > controlsOverlay
    // EZPlayer 用 addSubview 注入渲染层，所以我们在它之后再把自有视图 bringToFront

    private let playerContainerView: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor(red: 15/255, green: 15/255, blue: 15/255, alpha: 1)
        v.clipsToBounds = true
        return v
    }()

    private let thumbnailImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.alpha = 0
        return iv
    }()

    private let thumbnailPlayButton: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .regular)
        iv.image = UIImage(systemName: "play.circle.fill", withConfiguration: config)
        iv.tintColor = .white.withAlphaComponent(0.85)
        iv.isHidden = true
        return iv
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

    private let loadingIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .medium)
        ai.color = .white
        ai.hidesWhenStopped = true
        return ai
    }()

    // MARK: - Subviews — controls overlay
    // controlsOverlay 是独立 UIView，与 playerContainerView 平级，叠放在其上方
    // 这样不受 EZPlayer addSubview 的层级影响

    private let controlsOverlay: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        v.isHidden = true
        v.isUserInteractionEnabled = true
        return v
    }()

    private lazy var overlayPlayPauseButton: UIButton = {
        let b = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 44)
        b.setImage(UIImage(systemName: "play.fill", withConfiguration: config), for: .normal)
        b.tintColor = .white
        b.addTarget(self, action: #selector(handlePlayPause), for: .touchUpInside)
        return b
    }()

    // 左侧双击区（后退5秒）
    private lazy var seekBackButton: UIButton = {
        let b = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 28)
        b.setImage(UIImage(systemName: "gobackward.5", withConfiguration: config), for: .normal)
        b.tintColor = .white
        b.addTarget(self, action: #selector(handleSeekBack), for: .touchUpInside)
        return b
    }()

    // 右侧双击区（前进5秒）
    private lazy var seekFwdButton: UIButton = {
        let b = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 28)
        b.setImage(UIImage(systemName: "goforward.5", withConfiguration: config), for: .normal)
        b.tintColor = .white
        b.addTarget(self, action: #selector(handleSeekFwd), for: .touchUpInside)
        return b
    }()

    private let seekFeedbackLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 15, weight: .semibold)
        l.textColor = .white
        l.alpha = 0
        l.textAlignment = .center
        return l
    }()

    private let overlayCurrentTimeLabel: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        l.textColor = .white
        l.text = "0:00"
        l.setContentHuggingPriority(.required, for: .horizontal)
        return l
    }()

    private let overlayTotalTimeLabel: UILabel = {
        let l = UILabel()
        l.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        l.textColor = UIColor.white.withAlphaComponent(0.7)
        l.text = "0:00"
        l.setContentHuggingPriority(.required, for: .horizontal)
        return l
    }()

    private let overlayProgressSlider: UISlider = {
        let s = UISlider()
        s.minimumTrackTintColor = .systemGreen
        s.maximumTrackTintColor = UIColor.white.withAlphaComponent(0.4)
        s.thumbTintColor = .white
        s.value = 0
        // 放大可点击区域
        s.transform = CGAffineTransform(scaleX: 1, y: 1.2)
        return s
    }()

    // MARK: - Subviews — info row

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

    // MARK: - State

    private var storedSession: TrainingSession?
    private var totalDuration: TimeInterval = 0
    private var progressTimer: Timer?
    private var overlayHideTimer: Timer?
    private var isSeeking = false

#if !targetEnvironment(simulator)
    private var player: EZPlayer?
#endif

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        setupUI()
        // 手势加在 playerContainerView 上，用于单击切换控制条
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleVideoAreaTap))
        playerContainerView.addGestureRecognizer(tap)
        playerContainerView.isUserInteractionEnabled = true
    }

    required init?(coder: NSCoder) { fatalError() }

    override func prepareForReuse() {
        super.prepareForReuse()
        stopPlayback()
        overlayHideTimer?.invalidate()
        overlayHideTimer = nil
        controlsOverlay.isHidden = true
    }

    // MARK: - UI layout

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

        // ── 视频区域 ───────────────────────────────────────────────
        card.addSubview(playerContainerView)
        // thumbnailImageView、stateLabel、loading 放在 playerContainerView 里
        playerContainerView.addSubview(thumbnailImageView)
        playerContainerView.addSubview(stateLabel)
        playerContainerView.addSubview(recordingDotView)
        playerContainerView.addSubview(loadingIndicator)

        thumbnailImageView.addSubview(thumbnailPlayButton)

        playerContainerView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(playerContainerView.snp.width).multipliedBy(9.0 / 16.0)
        }
        thumbnailImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        thumbnailPlayButton.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(56)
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
        loadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

        // ── 控制条 Overlay — 与 playerContainerView 同级，叠在其上 ─
        // 不放进 playerContainerView 里，彻底避免被 EZPlayer 渲染层压住
        card.addSubview(controlsOverlay)
        controlsOverlay.snp.makeConstraints { make in
            make.edges.equalTo(playerContainerView)
        }

        // 底部进度条栏
        let bottomBar = UIView()
        bottomBar.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        controlsOverlay.addSubview(bottomBar)
        bottomBar.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(44)
        }
        bottomBar.addSubview(overlayCurrentTimeLabel)
        bottomBar.addSubview(overlayProgressSlider)
        bottomBar.addSubview(overlayTotalTimeLabel)
        overlayCurrentTimeLabel.snp.makeConstraints { make in
            make.leading.equalTo(10)
            make.centerY.equalToSuperview()
        }
        overlayTotalTimeLabel.snp.makeConstraints { make in
            make.trailing.equalTo(-10)
            make.centerY.equalToSuperview()
        }
        overlayProgressSlider.snp.makeConstraints { make in
            make.leading.equalTo(overlayCurrentTimeLabel.snp.trailing).offset(6)
            make.trailing.equalTo(overlayTotalTimeLabel.snp.leading).offset(-6)
            make.centerY.equalToSuperview()
        }

        overlayProgressSlider.addTarget(self, action: #selector(sliderTouchDown), for: .touchDown)
        overlayProgressSlider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        overlayProgressSlider.addTarget(self, action: #selector(sliderReleased), for: [.touchUpInside, .touchUpOutside])

        // 中央：后退 · 播放暂停 · 前进
        controlsOverlay.addSubview(seekBackButton)
        controlsOverlay.addSubview(overlayPlayPauseButton)
        controlsOverlay.addSubview(seekFwdButton)
        controlsOverlay.addSubview(seekFeedbackLabel)

        overlayPlayPauseButton.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(56)
        }
        seekBackButton.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalTo(overlayPlayPauseButton.snp.leading).offset(-28)
            make.width.height.equalTo(44)
        }
        seekFwdButton.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(overlayPlayPauseButton.snp.trailing).offset(28)
            make.width.height.equalTo(44)
        }
        seekFeedbackLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(overlayPlayPauseButton.snp.bottom).offset(8)
        }

        // ── Info row ────────────────────────────────────────────────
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
            make.bottom.equalTo(-14)
        }
    }

    // MARK: - Configure

    func configure(with session: TrainingSession, index: Int) {
        storedSession = session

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
            overlayTotalTimeLabel.text = formatTime(dur)
        } else {
            totalDuration = 0
            durationLabel.text = session.isComplete ? "" : "录制中..."
            durationLabel.textColor = .secondaryLabel
            overlayTotalTimeLabel.text = "--:--"
        }

        // 封面（每条 session 独立）
        thumbnailImageView.image = TrainingSessionManager.shared.thumbnail(for: session)

        if !session.isComplete {
            displayState = .recording
        } else if session.recordFetchFailed {
            displayState = .idle
        } else if session.recordFile == nil {
            displayState = .idle
        } else {
            displayState = .ready
        }
    }

    // MARK: - Display state

    private func applyDisplayState() {
        stateLabel.isHidden = false
        recordingDotView.isHidden = true
        loadingIndicator.stopAnimating()

        let hasThumbnail = thumbnailImageView.image != nil
        thumbnailImageView.alpha = hasThumbnail ? 1 : 0
        thumbnailPlayButton.isHidden = true   // 默认隐藏，ready 时再打开

        switch displayState {
        case .idle:
            stateLabel.text = storedSession?.recordFetchFailed == true ? "暂无对应录像" : "录像获取中..."
            stateLabel.textColor = .secondaryLabel
            controlsOverlay.isHidden = true

        case .recording:
            stateLabel.text = "录像中..."
            stateLabel.textColor = .systemRed
            recordingDotView.isHidden = false
            controlsOverlay.isHidden = true

        case .ready:
            #if targetEnvironment(simulator)
            stateLabel.text = "模拟器不支持视频播放\n请在真机上测试"
            stateLabel.textColor = .secondaryLabel
            #else
            stateLabel.text = nil
            stateLabel.isHidden = true
            #endif
            controlsOverlay.isHidden = true
            updateOverlayButton(isPlaying: false)
            // 有封面时在封面上显示播放圆圈
            thumbnailPlayButton.isHidden = !hasThumbnail

        case .buffering:
            stateLabel.isHidden = true
            loadingIndicator.startAnimating()
            controlsOverlay.isHidden = true

        case .playing:
            stateLabel.isHidden = true
            thumbnailImageView.alpha = 0
            updateOverlayButton(isPlaying: true)

        case .paused:
            stateLabel.isHidden = true
            thumbnailImageView.alpha = 0
            updateOverlayButton(isPlaying: false)
        }
    }

    private func updateOverlayButton(isPlaying: Bool) {
        let name = isPlaying ? "pause.fill" : "play.fill"
        let config = UIImage.SymbolConfiguration(pointSize: 44)
        overlayPlayPauseButton.setImage(UIImage(systemName: name, withConfiguration: config), for: .normal)
    }

    // MARK: - Playback control

    func startPlayback() {
        guard displayState == .ready else { return }
        displayState = .buffering

        #if !targetEnvironment(simulator)
        guard let session = storedSession,
              let file = session.recordFile,
              let cam = session.camera ?? TrainingSessionManager.shared.cachedCamera else {
            displayState = .ready
            return
        }
        if player == nil {
            player = EZOpenSDK.createPlayer(withDeviceSerial: cam.device_serial, cameraNo: cam.channel_no)
            player?.delegate = self
            // EZPlayer 把渲染层 addSubview 到 playerContainerView
            // controlsOverlay 是独立叠在外面的，不受影响
            player?.setPlayerView(playerContainerView)
        }
        player?.startPlayback(fromDevice: file)
        #endif
    }

    func pausePlayback() {
        guard displayState == .playing else { return }
        #if !targetEnvironment(simulator)
        player?.pausePlayback()
        #endif
        displayState = .paused
        stopProgressTimer()
    }

    func resumePlayback() {
        guard displayState == .paused else { return }
        #if !targetEnvironment(simulator)
        player?.resumePlayback()
        #endif
        displayState = .playing
        startProgressTimer()
    }

    func stopPlayback() {
        stopProgressTimer()
        #if !targetEnvironment(simulator)
        player?.stopPlayback()
        player?.destoryPlayer()
        player = nil
        #endif
        overlayCurrentTimeLabel.text = "0:00"
        overlayProgressSlider.value = 0
        isSeeking = false
        guard displayState != .idle, displayState != .recording else { return }
        displayState = .ready
    }

    // MARK: - Seek ±5 s

    @objc private func handleSeekBack() {
        seek(by: -5)
        showSeekFeedback("« 5秒")
        resetOverlayHideTimer()
    }

    @objc private func handleSeekFwd() {
        seek(by: 5)
        showSeekFeedback("5秒 »")
        resetOverlayHideTimer()
    }

    private func seek(by offset: TimeInterval) {
        guard displayState == .playing || displayState == .paused else { return }
        #if !targetEnvironment(simulator)
        guard let player,
              let start = storedSession?.startTime,
              let end = storedSession?.endTime,
              let currentDate = player.getOSDTime() else { return }
        let target = currentDate.addingTimeInterval(offset)
        let clampedTarget = min(max(target, start), end)
        player.seekPlayback(clampedTarget)
        #endif
        let newSlider = max(0, min(1, overlayProgressSlider.value + Float(offset / max(totalDuration, 1))))
        overlayProgressSlider.value = newSlider
        overlayCurrentTimeLabel.text = formatTime(TimeInterval(newSlider) * totalDuration)
    }

    private func showSeekFeedback(_ text: String) {
        seekFeedbackLabel.text = text
        seekFeedbackLabel.alpha = 1
        UIView.animate(withDuration: 0.5, delay: 0.4) {
            self.seekFeedbackLabel.alpha = 0
        }
    }

    // MARK: - Progress timer

    private func startProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.tickProgress()
        }
    }

    private func stopProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = nil
    }

    private func tickProgress() {
        guard displayState == .playing, !isSeeking else { return }
        #if !targetEnvironment(simulator)
        guard let player,
              let startTime = storedSession?.startTime,
              let currentDate = player.getOSDTime(),
              totalDuration > 0 else { return }
        let elapsed = currentDate.timeIntervalSince(startTime)
        let clamped = max(0, min(elapsed, totalDuration))
        overlayProgressSlider.value = Float(clamped / totalDuration)
        overlayCurrentTimeLabel.text = formatTime(clamped)
        #endif
    }

    // MARK: - 单击视频区域（显示/隐藏控制条）

    @objc private func handleVideoAreaTap() {
        switch displayState {
        case .ready:
            // 未播放时单击直接开始
            onPlayRequested?()
            startPlayback()
        case .playing, .paused:
            if controlsOverlay.isHidden {
                showControlsOverlay()
            } else {
                hideControlsOverlay()
            }
        default:
            break
        }
    }

    @objc private func handlePlayPause() {
        switch displayState {
        case .ready:
            onPlayRequested?()
            startPlayback()
        case .playing:
            pausePlayback()
        case .paused:
            resumePlayback()
        default:
            break
        }
        resetOverlayHideTimer()
    }

    private func showControlsOverlay() {
        controlsOverlay.isHidden = false
        controlsOverlay.alpha = 1
        resetOverlayHideTimer()
    }

    private func hideControlsOverlay() {
        overlayHideTimer?.invalidate()
        overlayHideTimer = nil
        UIView.animate(withDuration: 0.25) {
            self.controlsOverlay.alpha = 0
        } completion: { _ in
            self.controlsOverlay.isHidden = true
            self.controlsOverlay.alpha = 1
        }
    }

    private func resetOverlayHideTimer() {
        overlayHideTimer?.invalidate()
        overlayHideTimer = nil
        guard displayState == .playing else { return }
        overlayHideTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: false) { [weak self] _ in
            self?.hideControlsOverlay()
        }
    }

    // MARK: - Slider

    @objc private func sliderTouchDown() {
        isSeeking = true
        overlayHideTimer?.invalidate()
    }

    @objc private func sliderChanged() {
        overlayCurrentTimeLabel.text = formatTime(TimeInterval(overlayProgressSlider.value) * totalDuration)
    }

    @objc private func sliderReleased() {
        isSeeking = false
        let targetTime = TimeInterval(overlayProgressSlider.value) * totalDuration
        #if !targetEnvironment(simulator)
        if let startTime = storedSession?.startTime {
            player?.seekPlayback(startTime.addingTimeInterval(targetTime))
        }
        #endif
        overlayCurrentTimeLabel.text = formatTime(targetTime)
        if displayState == .playing { resetOverlayHideTimer() }
    }

    // MARK: - Helpers

    private func formatTime(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds))
        if s >= 3600 {
            return String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
        }
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}

// MARK: - EZPlayerDelegate

#if !targetEnvironment(simulator)
extension VideoPlayerCell: EZPlayerDelegate {
    func player(_ player: EZPlayer, didReceivedMessage messageCode: NSInteger) {
        DispatchQueue.main.async { [weak self] in
            guard let self, let code = EZMessageCode(rawValue: messageCode) else { return }
            switch code {
            case .PLAYER_PLAYBACK_START:
                self.loadingIndicator.stopAnimating()
                self.displayState = .playing
                self.startProgressTimer()
                self.showControlsOverlay()
            case .PLAYER_PLAYBACK_STOP, .PLAYER_PLAYBACK_FINISHED:
                self.stopProgressTimer()
                self.displayState = .ready
                self.controlsOverlay.isHidden = true
            case .PLAYER_PLAYBACK_PAUSE:
                self.displayState = .paused
            default:
                break
            }
        }
    }

    func player(_ player: EZPlayer, didPlayFailed error: Error) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.stopProgressTimer()
            self.displayState = .ready
            self.stateLabel.text = "播放失败，请重试"
            self.stateLabel.textColor = .systemRed
            self.stateLabel.isHidden = false
        }
    }
}
#endif

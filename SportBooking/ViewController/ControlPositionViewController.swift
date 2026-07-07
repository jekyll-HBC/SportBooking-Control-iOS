//
//  ControlPositionViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/2/22.
//

import UIKit
import SnapKit
import JXSegmentedView
import AVFoundation
#if !targetEnvironment(simulator)
import EZOpenSDKFramework
#endif

extension Notification.Name {
    static let SiteChanged = Notification.Name("SportBooking-SiteChangedNotification")
}

class ControlPositionViewController: UIViewController {
    private lazy var scrollView = makeScrollView()
    private lazy var courseTipView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemOrange
        view.layer.cornerRadius = 4
        view.layer.masksToBounds = true
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(actionViewCourseOffer)))
        
        view.addSubview(courseTipLabel)
        view.addSubview(courseTipButton)
        
        courseTipLabel.snp.makeConstraints { make in
            make.leading.equalTo(12)
            make.centerY.equalToSuperview()
        }
        
        courseTipButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        courseTipButton.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(courseTipLabel.snp.trailing).offset(12)
            make.trailing.equalTo(-12)
            make.height.equalTo(40)
        }
        
        return view
    }()
    private lazy var courseTipLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white.withAlphaComponent(0.8)
        label.font = .systemFont(ofSize: 14)
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    private lazy var courseTipButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = .white
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 14, weight: .medium)
        button.setTitle("立即加购", for: .normal)
        button.addTarget(self, action: #selector(actionCourseOffer), for: .touchUpInside)
        return button
    }()
    private lazy var courtView: CourtView = {
        let view = CourtView()
        view.positionsUpdatedBlock = { [weak self] positions in
            self?.positions = positions
        }
        view.clearPositionBlock = { [weak self] position in
            self?.removePosition(position)
        }
        return view
    }()
    private lazy var selectedBallsView: SelectedBallsView = {
        let view = SelectedBallsView()
        view.clearPositionAction = { [weak self] index in
            self?.removePosition(atIndex: index)
        }
        view.clearAction = { [weak self] in
            self?.removeLastPosition()
        }
        view.clearAllAction = { [weak self] in
            self?.removeAllPositions()
        }
        return view
    }()
    private lazy var positionsView: PositionsView = {
        let view = PositionsView()
        view.selectedItemAction = { [weak self] item in
            self?.positions = item.positions
            let topRound = item.top_round
            let bottomRound = item.bottom_round
            let shortAngle = item.short_angle
            let frequency = item.frequency
            self?.controlView.update(topRound: topRound, bottomRound: bottomRound, frequency: frequency, shortAngle: shortAngle)
        }
        return view
    }()
    private lazy var controlView = ControlView()
    
    private var positions = [Int]() {
        didSet {
            courtView.positions = positions
            selectedBallsView.positions = positions
            
            Control.positions = positions
            BluetoothManager.shared.send(message: Control.ballOrder())
        }
    }
    private let timerDuration: TimeInterval = 1
    private var timer: DispatchSourceTimer?
    private var courseSeconds = 0
    private var finishTipPlaying = false
    private var audioPlayer: AVAudioPlayer? = nil
    
    // MARK: - Life cycle
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setup()
        createUI()
        bindCallbacks()
    }
    
    deinit {
        print("\(classForCoder) deinit")
        
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setup() {
        title = "按落点"

        view.backgroundColor = .systemBackground

        NotificationCenter.default.addObserver(self, selector: #selector(onSiteChanged), name: .SiteChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onSiteTimeUpdated), name: .SiteTimeUpdated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onCourseOfferUpdated), name: .CourseOfferUpdated, object: nil)

        // Initialize positionsView from current site (handles case where SiteChanged fired before viewDidLoad)
        if let sections = OrderManager.shared.siteTime?.site.position_sections {
            positionsView.positionSections = sections
        }
    }
    
    // MARK: - Create UI
    
    private func createUI() {
        view.addSubview(scrollView)
        
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.leading.equalTo(0)
            make.trailing.equalTo(0)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom)
        }
    }
    
    private func makeScrollView() -> UIScrollView {
        let scrollView = UIScrollView.defaultScrollView()
        scrollView.alwaysBounceVertical = true
        
        let containerView = UIView()
        containerView.backgroundColor = .clear
        scrollView.addSubview(containerView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }
        
        containerView.addSubview(courseTipView)
        containerView.addSubview(courtView)
        containerView.addSubview(selectedBallsView)
        containerView.addSubview(positionsView)
        containerView.addSubview(controlView)
        
        courseTipView.snp.makeConstraints { make in
            make.top.equalTo(0)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.height.equalTo(0)
        }
        
        let width = UIScreen.main.bounds.width - 16
        let height = round(width * 0.4)
        courtView.snp.makeConstraints { make in
            make.top.equalTo(courseTipView.snp.bottom).offset(8)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.height.equalTo(height)
        }
        
        selectedBallsView.snp.makeConstraints { make in
            make.top.equalTo(courtView.snp.bottom).offset(8)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
        }
        
        positionsView.snp.makeConstraints { make in
            make.top.equalTo(selectedBallsView.snp.bottom).offset(8)
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
        }
        
        controlView.snp.makeConstraints { make in
            make.leading.equalTo(8)
            make.trailing.equalTo(-8)
            make.top.equalTo(positionsView.snp.bottom).offset(8)
            make.bottom.equalTo(-16)
        }
        
        return scrollView
    }

    // MARK: - Callback wiring

    private func bindCallbacks() {
        controlView.onStart = { [weak self] in
            TrainingSessionManager.shared.startSession()
            self?.controlView.showVideoEntrance(subtitle: "本次训练录像")
            #if !targetEnvironment(simulator)
            DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
                guard TrainingSessionManager.shared.latestSession?.isComplete == false else { return }
                self?.captureCourtThumbnail()
            }
            #endif
        }
        controlView.onStop = { [weak self] in
            TrainingSessionManager.shared.endSession()
            let session = TrainingSessionManager.shared.latestSession
            var durationText = "本次训练录像"
            if let dur = session?.duration {
                let mins = Int(dur) / 60
                let secs = Int(dur) % 60
                durationText = "\(mins)分\(secs)秒 · 点击播放"
            }
            self?.controlView.showVideoEntrance(subtitle: durationText)
            self?.tabBarController?.tabBar.items?[1].badgeValue = "●"
        }
        controlView.videoEntranceView.onTap = { [weak self] in
            self?.tabBarController?.selectedIndex = 1
            self?.tabBarController?.tabBar.items?[1].badgeValue = nil
        }
    }

    #if !targetEnvironment(simulator)
    private func captureCourtThumbnail() {
        guard let cam = TrainingSessionManager.shared.cachedCamera else { return }
        EZOpenSDK.captureCamera(cam.device_serial, cameraNo: cam.channel_no) { urlString, error in
            guard error == nil, !urlString.isEmpty, let url = URL(string: urlString) else { return }
            URLSession.shared.dataTask(with: url) { data, _, _ in
                guard let data, let image = UIImage(data: data) else { return }
                DispatchQueue.main.async {
                    TrainingSessionManager.shared.saveThumbnail(image)
                }
            }.resume()
        }
    }
    #endif

    // MARK: - Actions
    
    @objc private func actionViewCourseOffer() {
        CourseManager.shared.showCourseOfferView()
    }
    
    @objc private func actionCourseOffer() {
        guard let offer = CourseManager.shared.courseOffer else { return }
        
        if offer.state == 0 {
            CourseManager.shared.showCourseOfferView()
        } else {
            Endpoint.startCourseOffer(offer._id) { error in
                if error != nil {
                    HUD.show(status: .error, subtitle: error)
                } else {
                    HUD.show(status: .success, subtitle: "开始上课，课程时长\(offer.course_time)分钟")
                    self.courseSeconds = offer.course_time * 60
                    self.courseTipButton.isEnabled = false
                    let title = self.courseTimeText()
                    self.courseTipButton.titleLabel?.text = title
                    self.courseTipButton.setTitle(title, for: .normal)
                    self.startTimer()
                }
            }
        }
    }
    
    // MARK: - Notifications
    
    @objc private func onSiteChanged(_ notification: Notification) {
        if let site = notification.userInfo?["site"] as? Site {
            positionsView.positionSections = site.position_sections ?? []
        }
    }
    
    @objc private func onSiteTimeUpdated() {
        if OrderManager.shared.siteTime == nil {
            // 订单结束（自然到期或手动）——自动补全未结束的 session
            if TrainingSessionManager.shared.latestSession?.isComplete == false {
                TrainingSessionManager.shared.endSession()
            }
            courseSeconds = 0
            stopTimer()
            controlView.hideVideoEntrance()
        } else {
            // 新订单开始——清空上一个订单的录像记录
            TrainingSessionManager.shared.reset()
            controlView.hideVideoEntrance()
            if let sections = OrderManager.shared.siteTime?.site.position_sections {
                positionsView.positionSections = sections
            }
            // 提前缓存摄像头，保证 fetchRecordFile 在订单结束后仍能找到设备
            #if !targetEnvironment(simulator)
            if let siteId = OrderManager.shared.siteTime?.site._id {
                Endpoint.getSiteCameraList(siteId: siteId) { data, _ in
                    guard let data,
                          let cameraList = try? JSONDecoder().decode(CameraList.self, from: data),
                          let camera = cameraList.data.first else { return }
                    TrainingSessionManager.shared.setCameraIfNeeded(camera)
                }
            }
            #endif
        }
    }
    
    @objc private func onCourseOfferUpdated(_ notification: Notification) {
        if CourseManager.shared.courseOffer != nil {
            courseTipView.snp.updateConstraints { make in
                make.top.equalTo(8)
                make.height.equalTo(40)
            }
            courseTipLabel.text = CourseManager.shared.courseOffer?.course_title
            if timer == nil {
                courseTipButton.setTitle(CourseManager.shared.courseOffer!.state == 1 ? "已购买，等待教练上课" : "立即加购", for: .normal)
            }
            courtView.snp.updateConstraints { make in
                make.top.equalTo(courseTipView.snp.bottom).offset(8)
            }
        } else {
            courseTipView.snp.updateConstraints { make in
                make.top.equalTo(0)
                make.height.equalTo(0)
            }
            courseTipLabel.text = nil
            
            courtView.snp.updateConstraints { make in
                make.top.equalTo(courseTipView.snp.bottom).offset(0)
            }
        }
    }
    
    // MARK: - Private methods
    
    private func removePosition(_ position: Int) {
        if positions.isEmpty {
            return
        }
        positions.removeAll { $0 == position }
    }
    
    private func removePosition(atIndex index: Int) {
        if positions.isEmpty {
            return
        }
        positions.remove(at: index)
    }
    
    private func removeLastPosition() {
        if positions.isEmpty {
            return
        }
        positions.removeLast()
    }
    
    private func removeAllPositions() {
        if positions.isEmpty {
            return
        }
        positions.removeAll()
    }
    
    private func startTimer() {
        stopTimer()
        
        timer = DispatchSource.makeTimerSource(queue: .main)
        timer?.schedule(deadline: .now(), repeating: timerDuration)
        timer?.setEventHandler { [weak self] in
            guard let self else { return }
            self.courseSeconds -= 1
            if abs(self.courseSeconds - 60) < 2 {
                self.playFinishTipAudio()
            }
            if self.courseSeconds <= 0 {
                self.stopTimer()
            }
            let title = self.courseTimeText()
            self.courseTipButton.titleLabel?.text = title
            self.courseTipButton.setTitle(title, for: .normal)
        }
        timer?.resume()
    }
    
    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }
    
    // 剩余xx分xx秒
    private func courseTimeText() -> String {
        if courseSeconds <= 0 {
            return "已结束"
        }
        let minutes = courseSeconds / 60
        let seconds = courseSeconds % 60
        if minutes > 0 {
            return "\(minutes)分\(seconds)秒后结束"
        } else {
            return "\(seconds)秒后结束"
        }
    }
    
    private func playFinishTipAudio() {
        if finishTipPlaying {
            return
        }

        finishTipPlaying = true

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set audio session category: \(error.localizedDescription)")
        }

        guard let url = Bundle.main.url(forResource: "course_finish_tip", withExtension: "mp3") else {
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.volume = 1
            audioPlayer?.delegate = self
            audioPlayer?.prepareToPlay()
        } catch {
            print("Error loading audio file: \(error.localizedDescription)")
        }

        audioPlayer?.play()

        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            self.finishTipPlaying = false
        }
    }
}

// MARK: - JXSegmentedListContainerViewListDelegate

extension ControlPositionViewController: JXSegmentedListContainerViewListDelegate {
    func listView() -> UIView {
        return view
    }
}


extension ControlPositionViewController: AVAudioPlayerDelegate {
    
}

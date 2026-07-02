//
//  VideoViewController.swift
//  SportBooking
//

import UIKit
#if !targetEnvironment(simulator)
import EZOpenSDKFramework
#endif

class VideoViewController: UIViewController {

    var replayMode = false
    var replayCamera: Camera?
    var replayDeviceFile: EZDeviceRecordFile?

    #if !targetEnvironment(simulator)
    private var player: EZPlayer?
    #endif

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        navigationItem.title = replayMode ? "训练回放" : "视频"
        setupPlayer()
    }

    private func setupPlayer() {
        #if targetEnvironment(simulator)
        let label = UILabel()
        label.text = "模拟器不支持视频播放\n请在真机上测试"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 16)
        view.addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        #else
        guard replayMode,
              let cam = replayCamera,
              let file = replayDeviceFile else { return }

        let playerView = UIView(frame: view.bounds)
        playerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(playerView)

        player = EZOpenSDK.createPlayer(withDeviceSerial: cam.device_serial, cameraNo: cam.channel_no)
        player?.setPlayerView(playerView)
        player?.startPlayback(fromDevice: file)
        #endif
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        #if !targetEnvironment(simulator)
        player?.stopPlayback()
        #endif
    }
}

//
//  VideoViewController.swift
//  SportBooking
//

import UIKit
import EZOpenSDKFramework

class VideoViewController: UIViewController {

    var replayMode = false
    var replayCamera: Camera?
    var replayDeviceFile: EZDeviceRecordFile?

    private var player: EZPlayer?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        navigationItem.title = replayMode ? "训练回放" : "视频"
        setupPlayer()
    }

    private func setupPlayer() {
        guard replayMode,
              let cam = replayCamera,
              let file = replayDeviceFile else { return }

        let playerView = UIView(frame: view.bounds)
        playerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(playerView)

        player = EZOpenSDK.createPlayer(withDeviceSerial: cam.device_serial, cameraNo: cam.channel_no)
        player?.setPlayerView(playerView)
        player?.startPlayback(fromDevice: file)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player?.stopRealPlay()
    }
}

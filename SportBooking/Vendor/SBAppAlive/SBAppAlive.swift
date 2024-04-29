//
//  SBAppAlive.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/15.
//

import UIKit
import AVFoundation

class SBAppAlive: NSObject {
    
    var audioPlayer: AVAudioPlayer?
    var backgroundTaskIdentifier: UIBackgroundTaskIdentifier?
    
    static let shared = SBAppAlive()
    
    override init() {
        super.init()
        setup()
    }
    
    private func setup() {
        setupAudioSession()
        setupAudioPlayer()
    }
    
    private func addObserver() {
        UIApplication.shared.addObserver(self, forKeyPath: "backgroundTimeRemaining", options: [.new, .old, .initial, .prior], context: nil)
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        
    }
    
    private func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setCategory(.playback, options: [.mixWithOthers])
        try? audioSession.setActive(true)
    }
    
    private func setupAudioPlayer() {
        if let filePath = Bundle.main.path(forResource: "Silence", ofType: "wav") {
            let fileURL = URL(fileURLWithPath: filePath)
            try? audioPlayer = AVAudioPlayer(contentsOf: fileURL)
            audioPlayer?.volume = 0
            audioPlayer?.numberOfLoops = -1
            audioPlayer?.prepareToPlay()
        }
    }
    
    // MARK: - Public method
    
    func start() {
        audioPlayer?.play()
        applyforBackgroundTask()
    }
    
    func stop() {
        audioPlayer?.stop()
    }
    
    // MARK: - Private method
    
    private func applyforBackgroundTask() {
        backgroundTaskIdentifier = UIApplication.shared.beginBackgroundTask {
            if self.backgroundTaskIdentifier != .invalid {
                UIApplication.shared.endBackgroundTask(self.backgroundTaskIdentifier!)
                self.backgroundTaskIdentifier = .invalid
            }
            self.start()
        }
    }
}

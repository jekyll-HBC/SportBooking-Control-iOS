// SportBooking/Model/TrainingSession.swift

import Foundation
import EZOpenSDKFramework

/// One training group: start tap → stop tap
struct TrainingSession {
    let startTime: Date
    var endTime: Date?
    var camera: Camera?                       // 摄像头信息（device_serial + channel_no）
    var recordFile: EZDeviceRecordFile?       // NVR 查询到的录像文件

    var isComplete: Bool { endTime != nil }
    var duration: TimeInterval? {
        guard let end = endTime else { return nil }
        return end.timeIntervalSince(startTime)
    }
}

extension Notification.Name {
    static let TrainingSessionStarted = Notification.Name("SportBooking-TrainingSessionStarted")
    static let TrainingSessionEnded   = Notification.Name("SportBooking-TrainingSessionEnded")
}

final class TrainingSessionManager {
    static let shared = TrainingSessionManager()
    private init() {}

    private(set) var sessions: [TrainingSession] = []

    var latestSession: TrainingSession? { sessions.last }

    func startSession() {
        var session = TrainingSession(startTime: Date())
        // 把当前已知的 camera 带入（如果有）
        session.camera = cachedCamera
        sessions.append(session)
        NotificationCenter.default.post(name: .TrainingSessionStarted, object: nil)
    }

    func endSession() {
        guard !sessions.isEmpty else { return }
        sessions[sessions.count - 1].endTime = Date()
        NotificationCenter.default.post(name: .TrainingSessionEnded, object: nil)
    }

    func setRecordFile(_ file: EZDeviceRecordFile, for session: TrainingSession) {
        guard let idx = sessions.firstIndex(where: { $0.startTime == session.startTime }) else { return }
        sessions[idx].recordFile = file
    }

    func reset() {
        sessions.removeAll()
        cachedCamera = nil
    }

    // MARK: - Camera 缓存（避免每次查录像都重新请求）

    /// 当前 site 对应的摄像头，由外部在获取到 camera 列表后写入
    var cachedCamera: Camera?
}

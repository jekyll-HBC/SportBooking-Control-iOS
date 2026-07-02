// SportBooking/Model/TrainingSession.swift

import Foundation
#if !targetEnvironment(simulator)
import EZOpenSDKFramework
#endif

/// One training group: start tap → stop tap
struct TrainingSession {
    let startTime: Date
    var endTime: Date?
    var camera: Camera?
    var recordFile: EZDeviceRecordFile?
    var recordFetchFailed = false

    var isComplete: Bool { endTime != nil }
    var duration: TimeInterval? {
        guard let end = endTime else { return nil }
        return end.timeIntervalSince(startTime)
    }
}

// EZDeviceRecordFile 是 ObjC 对象无法 Codable，只持久化可序列化的字段
extension TrainingSession: Codable {
    enum CodingKeys: String, CodingKey {
        case startTime, endTime, camera, recordFetchFailed
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        startTime = try c.decode(Date.self, forKey: .startTime)
        endTime = try c.decodeIfPresent(Date.self, forKey: .endTime)
        camera = try c.decodeIfPresent(Camera.self, forKey: .camera)
        recordFetchFailed = (try? c.decode(Bool.self, forKey: .recordFetchFailed)) ?? false
        recordFile = nil
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(startTime, forKey: .startTime)
        try c.encodeIfPresent(endTime, forKey: .endTime)
        try c.encodeIfPresent(camera, forKey: .camera)
        try c.encode(recordFetchFailed, forKey: .recordFetchFailed)
    }
}

extension Notification.Name {
    static let TrainingSessionStarted = Notification.Name("SportBooking-TrainingSessionStarted")
    static let TrainingSessionEnded   = Notification.Name("SportBooking-TrainingSessionEnded")
}

final class TrainingSessionManager {
    static let shared = TrainingSessionManager()

    private let persistenceKey = "SportBooking-TrainingSessions"

    private init() {
        load()
    }

    private(set) var sessions: [TrainingSession] = []

    var latestSession: TrainingSession? { sessions.last }

    func startSession() {
        var session = TrainingSession(startTime: Date())
        session.camera = cachedCamera
        sessions.append(session)
        save()
        NotificationCenter.default.post(name: .TrainingSessionStarted, object: nil)
    }

    func endSession() {
        guard !sessions.isEmpty else { return }
        sessions[sessions.count - 1].endTime = Date()
        save()
        NotificationCenter.default.post(name: .TrainingSessionEnded, object: nil)
    }

    func setRecordFile(_ file: EZDeviceRecordFile, for session: TrainingSession) {
        guard let idx = sessions.firstIndex(where: { $0.startTime == session.startTime }) else { return }
        sessions[idx].recordFile = file
        // recordFile 是 ObjC 对象，不持久化，App 重启后会重新向 NVR 查询
    }

    func markRecordFetchFailed(for session: TrainingSession) {
        guard let idx = sessions.firstIndex(where: { $0.startTime == session.startTime }) else { return }
        sessions[idx].recordFetchFailed = true
        save()
    }

    func reset() {
        sessions.removeAll()
        cachedCamera = nil
        UserDefaults.standard.removeObject(forKey: persistenceKey)
    }

    // MARK: - Camera 缓存（避免每次查录像都重新请求）

    var cachedCamera: Camera?

    // MARK: - Persistence

    private func save() {
        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: persistenceKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: persistenceKey),
              let saved = try? JSONDecoder().decode([TrainingSession].self, from: data) else { return }
        sessions = saved
    }
}

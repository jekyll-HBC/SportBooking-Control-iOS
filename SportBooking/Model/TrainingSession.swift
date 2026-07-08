// SportBooking/Model/TrainingSession.swift

import Foundation
import UIKit
#if !targetEnvironment(simulator)
import EZOpenSDKFramework
#endif

/// One training group: start tap → stop tap
struct TrainingSession {
    let startTime: Date
    var endTime: Date?
    var camera: Camera?
    var siteId: String?
    var recordFile: EZDeviceRecordFile?
    var recordFetchFailed = false
    var thumbnailPath: String?

    var isComplete: Bool { endTime != nil }
    var duration: TimeInterval? {
        guard let end = endTime else { return nil }
        return end.timeIntervalSince(startTime)
    }
}

// EZDeviceRecordFile 是 ObjC 对象无法 Codable，只持久化可序列化的字段
extension TrainingSession: Codable {
    enum CodingKeys: String, CodingKey {
        case startTime, endTime, camera, siteId, recordFetchFailed, thumbnailPath
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        startTime = try c.decode(Date.self, forKey: .startTime)
        endTime = try c.decodeIfPresent(Date.self, forKey: .endTime)
        camera = try c.decodeIfPresent(Camera.self, forKey: .camera)
        siteId = try c.decodeIfPresent(String.self, forKey: .siteId)
        recordFetchFailed = (try? c.decode(Bool.self, forKey: .recordFetchFailed)) ?? false
        thumbnailPath = try c.decodeIfPresent(String.self, forKey: .thumbnailPath)
        recordFile = nil
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(startTime, forKey: .startTime)
        try c.encodeIfPresent(endTime, forKey: .endTime)
        try c.encodeIfPresent(camera, forKey: .camera)
        try c.encodeIfPresent(siteId, forKey: .siteId)
        try c.encode(recordFetchFailed, forKey: .recordFetchFailed)
        try c.encodeIfPresent(thumbnailPath, forKey: .thumbnailPath)
    }
}

extension Notification.Name {
    static let TrainingSessionStarted  = Notification.Name("SportBooking-TrainingSessionStarted")
    static let TrainingSessionEnded    = Notification.Name("SportBooking-TrainingSessionEnded")
    static let CourtThumbnailUpdated   = Notification.Name("SportBooking-CourtThumbnailUpdated")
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
        // 幂等：已有未结束的 session 时不重复创建
        guard latestSession?.isComplete != false else { return }
        var session = TrainingSession(startTime: Date())
        session.camera = cachedCamera
        session.siteId = OrderManager.shared.siteTime?.site._id
        sessions.append(session)
        save()
        NotificationCenter.default.post(name: .TrainingSessionStarted, object: nil)
    }

    func endSession() {
        // 幂等：没有 session 或最后一个已结束时直接返回
        guard !sessions.isEmpty, sessions[sessions.count - 1].endTime == nil else { return }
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

    /// 设置摄像头缓存，同时回填当前已有但 camera 为 nil 的 session（避免 startSession 先于异步查询完成）
    func setCameraIfNeeded(_ camera: Camera) {
        cachedCamera = camera
        var changed = false
        for i in sessions.indices where sessions[i].camera == nil {
            sessions[i].camera = camera
            changed = true
        }
        if changed { save() }
    }

    // MARK: - 球场封面缩略图（每条 session 独立）

    /// 为指定 session 保存封面，同时更新全局封面（供 VideoEntranceView 使用）
    func saveThumbnail(_ image: UIImage, for session: TrainingSession) {
        guard let idx = sessions.firstIndex(where: { $0.startTime == session.startTime }) else { return }
        let path = thumbnailPath(for: session.startTime)
        if let data = image.jpegData(compressionQuality: 0.8) {
            try? data.write(to: URL(fileURLWithPath: path))
        }
        sessions[idx].thumbnailPath = path
        save()
        // 同步更新全局封面（VideoEntranceView 用）
        _courtThumbnail = image
        NotificationCenter.default.post(name: .CourtThumbnailUpdated, object: nil)
    }

    /// 读取指定 session 的封面
    func thumbnail(for session: TrainingSession) -> UIImage? {
        guard let path = session.thumbnailPath else { return courtThumbnail }
        if let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let image = UIImage(data: data) {
            return image
        }
        return courtThumbnail
    }

    private func thumbnailPath(for date: Date) -> String {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return caches.appendingPathComponent("thumbnail_\(Int(date.timeIntervalSince1970)).jpg").path
    }

    // MARK: - 全局封面（向后兼容 VideoEntranceView）

    private var _courtThumbnail: UIImage?

    var courtThumbnail: UIImage? {
        if let cached = _courtThumbnail { return cached }
        // 取最新一条 session 的封面
        if let last = sessions.last(where: { $0.thumbnailPath != nil }),
           let path = last.thumbnailPath,
           let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let image = UIImage(data: data) {
            _courtThumbnail = image
            return image
        }
        return nil
    }

    /// 仅供外部不关联 session 的场景使用（VideoEntranceView 初始化时）
    func saveThumbnail(_ image: UIImage) {
        _courtThumbnail = image
        NotificationCenter.default.post(name: .CourtThumbnailUpdated, object: nil)
    }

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

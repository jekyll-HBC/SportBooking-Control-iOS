// SportBooking/Model/TrainingSession.swift

import Foundation
import EZOpenSDKFramework

/// One training group: start tap → stop tap (or BT "group-done" signal in future)
struct TrainingSession {
    let startTime: Date
    var endTime: Date?          // nil while recording is in progress
    var recordFile: EZRecordFile? // populated after NVR query completes

    var isComplete: Bool { endTime != nil }
    var duration: TimeInterval? {
        guard let end = endTime else { return nil }
        return end.timeIntervalSince(startTime)
    }
}

extension Notification.Name {
    /// Posted by TrainingSessionManager when a session starts.
    static let TrainingSessionStarted = Notification.Name("SportBooking-TrainingSessionStarted")
    /// Posted by TrainingSessionManager when a session ends (endTime set).
    static let TrainingSessionEnded   = Notification.Name("SportBooking-TrainingSessionEnded")
}

/// Tracks per-group training sessions for the current order.
/// Reset when a new order begins (siteTime changes).
final class TrainingSessionManager {
    static let shared = TrainingSessionManager()
    private init() {}

    /// All sessions for the current order, oldest first.
    private(set) var sessions: [TrainingSession] = []

    /// The most-recently started session, regardless of completion.
    var latestSession: TrainingSession? { sessions.last }

    // MARK: - Control

    /// Call when user taps 启动 (or BT "group-start" signal arrives).
    func startSession() {
        let session = TrainingSession(startTime: Date())
        sessions.append(session)
        NotificationCenter.default.post(name: .TrainingSessionStarted, object: nil)
    }

    /// Call when user taps 停止 (or BT "group-done" signal arrives).
    func endSession() {
        guard sessions.isEmpty == false else { return }
        sessions[sessions.count - 1].endTime = Date()
        NotificationCenter.default.post(name: .TrainingSessionEnded, object: nil)
    }

    /// Store a fetched EZRecordFile against the matching session.
    func setRecordFile(_ file: EZRecordFile, for session: TrainingSession) {
        guard let idx = sessions.firstIndex(where: { $0.startTime == session.startTime }) else { return }
        sessions[idx].recordFile = file
    }

    /// Clear all sessions (call when order ends).
    func reset() {
        sessions.removeAll()
    }
}

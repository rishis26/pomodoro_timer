import Foundation
import Combine

class TimerViewModel: ObservableObject {
    enum SessionType {
        case focus
        case `break`

        var duration: TimeInterval {
            switch self {
            case .focus: return 1500 // 25 minutes in seconds
            case .break: return 300  // 5 minutes in seconds
            }
        }

        var label: String {
            switch self {
            case .focus: return "Focus"
            case .break: return "Break"
            }
        }
    }

    @Published private(set) var currentSession: SessionType = .focus
    @Published private(set) var timeRemaining: TimeInterval = 1500
    @Published private(set) var cycleCount: Int = 1
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var sessionCompletionCount: Int = 0

    private var timer: Timer? = nil
    private var deadline: Date?

    var timeRemainingString: String {
        let totalSeconds = Int(timeRemaining)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func start() {
        if isRunning { return }
        isRunning = true
        deadline = Date().addingTimeInterval(timeRemaining)
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            self.updateTimeRemaining()
        }
    }

    func pause() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }

    func reset() {
        pause()
        timeRemaining = currentSession.duration
        deadline = nil
    }

    func skip() {
        pause()
        toggleSession()
        timeRemaining = currentSession.duration
        start()
    }

    private func updateTimeRemaining() {
        guard let currentDeadline = deadline else { return }
        let now = Date()
        if now >= currentDeadline {
            toggleSession()
            timeRemaining = currentSession.duration
            deadline = now.addingTimeInterval(timeRemaining)
            sessionCompletionCount += 1
            FullScreenFlashController.shared.triggerFlash(for: currentSession)
            NotificationManager.sendNotification(title: "Session Ended", body: "Time for a new session!")
        } else {
            timeRemaining = currentDeadline.timeIntervalSince(now)
        }
    }

    private func toggleSession() {
        currentSession = currentSession == .focus ? .break : .focus
        cycleCount += (currentSession == .focus ? 1 : 0)
    }
}

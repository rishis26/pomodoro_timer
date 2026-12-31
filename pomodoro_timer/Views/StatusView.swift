import SwiftUI

struct StatusView: View {
    let currentSession: TimerViewModel.SessionType
    let isRunning: Bool
    let timeRemaining: TimeInterval

    private var isAtFullDuration: Bool {
        abs(timeRemaining - currentSession.duration) < 0.5
    }

    private var statusText: String {
        if isRunning {
            return currentSession == .focus ? "Focus session active" : "Break in progress"
        } else if isAtFullDuration {
            return currentSession == .focus ? "Ready to focus" : "Ready for a break"
        } else {
            return "Paused"
        }
    }

    private var statusColor: Color {
        if isRunning {
            return currentSession == .focus ? PomoTheme.primary : PomoTheme.success
        } else if isAtFullDuration {
            return PomoTheme.success
        } else {
            return PomoTheme.textSecondary
        }
    }

    private var statusIcon: String {
        if !isRunning && !isAtFullDuration {
            return "pause.circle"
        }
        return "circle.fill"
    }

    var body: some View {
        HStack(spacing: 6) {
            Group {
                if isRunning {
                    TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { context in
                        let breath = 0.55 + 0.45 * (0.5 + 0.5 * sin(context.date.timeIntervalSinceReferenceDate * 2.6))
                        Image(systemName: statusIcon)
                            .font(.system(size: 7, weight: .medium))
                            .foregroundColor(statusColor.opacity(breath))
                    }
                } else {
                    Image(systemName: statusIcon)
                        .font(.system(size: statusIcon == "circle.fill" ? 7 : 13, weight: .medium))
                        .foregroundColor(statusColor)
                }
            }
            .contentTransition(.symbolEffect(.replace))

            Text(statusText)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(PomoTheme.textSecondary)
                .contentTransition(.opacity)
        }
        .padding(.vertical, 4)
        .animation(.easeInOut(duration: 0.22), value: statusText)
    }
}

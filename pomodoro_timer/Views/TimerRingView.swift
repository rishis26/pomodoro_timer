import SwiftUI

struct TimerRingView: View {
    let sessionType: TimerViewModel.SessionType
    let timeRemaining: TimeInterval
    let timeRemainingString: String

    private var progress: Double {
        let duration = sessionType.duration
        guard duration > 0 else { return 0 }
        return min(max(timeRemaining / duration, 0), 1)
    }

    private var sessionHeaderText: String {
        sessionType == .focus ? "FOCUS SESSION" : "BREAK SESSION"
    }

    private var ringColor: Color {
        sessionType == .focus ? PomoTheme.focusRing : PomoTheme.success
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(PomoTheme.border, lineWidth: 6)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    ringColor,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: progress)

            VStack(spacing: 6) {
                Text(sessionHeaderText)
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.4)
                    .foregroundColor(PomoTheme.textSecondary)

                Text(timeRemainingString)
                    .font(.system(size: 52, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(PomoTheme.textPrimary)
            }
        }
        .frame(width: 216, height: 216)
    }
}

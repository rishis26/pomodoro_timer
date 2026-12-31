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
            // Subtle ambient glow behind the ring
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            ringColor.opacity(0.08),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 112
                    )
                )
                .allowsHitTesting(false)

            // Background track
            Circle()
                .stroke(PomoTheme.border, lineWidth: 6)

            // Progress arc
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    ringColor,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: ringColor.opacity(0.32), radius: 6, x: 0, y: 0)
                .animation(.easeOut(duration: 0.35), value: progress)

            VStack(spacing: 6) {
                Text(sessionHeaderText)
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.6)
                    .foregroundColor(PomoTheme.textSecondary)
                    .contentTransition(.opacity)
                    .animation(.easeInOut(duration: 0.25), value: sessionType)

                Text(timeRemainingString)
                    .font(.system(size: 52, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(PomoTheme.textPrimary)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy(duration: 0.22), value: timeRemainingString)
            }
        }
        .frame(width: 216, height: 216)
    }
}

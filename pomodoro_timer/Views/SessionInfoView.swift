import SwiftUI

struct SessionInfoView: View {
    let currentSession: TimerViewModel.SessionType

    private var currentDurationMinutes: Int {
        Int(currentSession.duration) / 60
    }

    private var nextSession: TimerViewModel.SessionType {
        currentSession == .focus ? .break : .focus
    }

    private var nextDurationMinutes: Int {
        Int(nextSession.duration) / 60
    }

    var body: some View {
        HStack(spacing: 0) {
            infoItem(
                title: "SESSION",
                value: "\(currentSession.label) · \(currentDurationMinutes)m"
            )

            divider

            infoItem(
                title: "NEXT",
                value: "\(nextSession.label) · \(nextDurationMinutes)m"
            )
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(PomoTheme.background)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(PomoTheme.border, lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.25), value: currentSession)
    }

    private var divider: some View {
        Rectangle()
            .fill(PomoTheme.border)
            .frame(width: 1, height: 24)
    }

    private func infoItem(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.0)
                .foregroundColor(PomoTheme.textSecondary)

            Text(value)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(PomoTheme.textPrimary)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity)
    }
}

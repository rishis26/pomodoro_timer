import SwiftUI

struct TimerControlsView: View {
    let isRunning: Bool
    let onTogglePlayPause: () -> Void
    let onReset: () -> Void
    let onSkip: () -> Void

    var body: some View {
        HStack(spacing: 24) {
            SecondaryControlButton(
                systemImage: "arrow.counterclockwise",
                label: "Reset",
                tooltip: "Reset (R)",
                action: onReset
            )
            .keyboardShortcut("r", modifiers: [])

            PrimaryPlayPauseButton(
                isRunning: isRunning,
                action: onTogglePlayPause
            )
            .keyboardShortcut(.space, modifiers: [])

            SecondaryControlButton(
                systemImage: "forward.end.fill",
                label: "Skip",
                tooltip: "Skip (S)",
                action: onSkip
            )
            .keyboardShortcut("s", modifiers: [])
        }
    }
}

private struct PrimaryPlayPauseButton: View {
    let isRunning: Bool
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: isRunning ? "pause.fill" : "play.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
                .contentTransition(.symbolEffect(.replace))
                .offset(x: isRunning ? 0 : 1.5)
                .frame(width: 64, height: 64)
                .background(
                    Circle()
                        .fill(isHovering ? PomoTheme.primaryHover : PomoTheme.primary)
                )
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(isHovering ? 0.30 : 0.20), lineWidth: 1)
                )
                .shadow(color: PomoTheme.primaryShadowColor, radius: isHovering ? 11 : 8, x: 0, y: 3)
        }
        .buttonStyle(TactileCircleButtonStyle())
        .focusable(false)
        .focusEffectDisabled()
        .accessibilityLabel(isRunning ? "Pause" : "Start")
        .help(isRunning ? "Pause (Space)" : "Start (Space)")
        .scaleEffect(isHovering ? 1.03 : 1.0)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.16)) {
                isHovering = hovering
            }
        }
    }
}

private struct SecondaryControlButton: View {
    let systemImage: String
    let label: String
    let tooltip: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(PomoTheme.textPrimary)
                .frame(width: 48, height: 48)
                .background(
                    Circle()
                        .fill(isHovering ? PomoTheme.surfaceElevated : PomoTheme.surface)
                )
                .overlay(
                    Circle()
                        .stroke(isHovering ? Color.white.opacity(0.16) : PomoTheme.border, lineWidth: 1)
                )
                .shadow(color: PomoTheme.controlShadowColor, radius: isHovering ? 5 : 3, x: 0, y: 1)
        }
        .buttonStyle(TactileCircleButtonStyle())
        .focusable(false)
        .focusEffectDisabled()
        .accessibilityLabel(label)
        .help(tooltip)
        .scaleEffect(isHovering ? 1.03 : 1.0)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.16)) {
                isHovering = hovering
            }
        }
    }
}

private struct TactileCircleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.18, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

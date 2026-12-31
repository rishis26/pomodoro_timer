import SwiftUI
import AppKit

struct FloatingPillView: View {
    @ObservedObject var viewModel: TimerViewModel
    let onDoubleClick: () -> Void
    let onDragFinished: (NSWindow) -> Void

    @State private var isHovering = false

    private var progress: Double {
        let duration = viewModel.currentSession.duration
        guard duration > 0 else { return 0 }
        return min(max(viewModel.timeRemaining / duration, 0), 1)
    }

    private var accentColor: Color {
        viewModel.currentSession == .focus ? PomoTheme.primary : PomoTheme.success
    }

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.24), lineWidth: 2.5)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            accentColor,
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 0.35), value: progress)

                    Circle()
                        .fill(accentColor)
                        .frame(width: 7, height: 7)
                }
                .frame(width: 24, height: 24)

                Text(viewModel.timeRemainingString)
                    .font(.system(size: 17, weight: .bold))
                    .monospacedDigit()
                    .foregroundColor(.white)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy(duration: 0.22), value: viewModel.timeRemainingString)
            }
            .contentShape(Rectangle())
            .overlay(
                PillInteractionArea(
                    onDoubleClick: onDoubleClick,
                    onDragFinished: onDragFinished,
                    onHoverChanged: { hovering in
                        isHovering = hovering
                    }
                )
            )

            HStack(spacing: 6) {
                PillPauseButton {
                    viewModel.pause()
                }
                .keyboardShortcut(.space, modifiers: [])

                PillSkipButton {
                    viewModel.skip()
                }
                .keyboardShortcut("s", modifiers: [])
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 9)
        .padding(.vertical, 8)
        .frame(width: 206, height: 46)
        .background(
            ZStack {
                PillGlassBackground()

                Capsule(style: .continuous)
                    .fill(Color.white.opacity(isHovering ? 0.14 : 0.08))

                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isHovering ? 0.24 : 0.18),
                                Color.white.opacity(0.03),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                PillInteractionArea(
                    onDoubleClick: onDoubleClick,
                    onDragFinished: onDragFinished,
                    onHoverChanged: { hovering in
                        isHovering = hovering
                    }
                )
            }
            .clipShape(Capsule(style: .continuous))
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isHovering ? 0.55 : 0.40),
                            Color.white.opacity(0.12)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.45), radius: 10, x: 0, y: 4)
        .animation(.easeOut(duration: 0.16), value: isHovering)
        .padding(10)
        .frame(width: 226, height: 66)
        .help("Drag to corner • Double-click to expand")
        .background(
            Button(action: { viewModel.reset() }) { EmptyView() }
                .keyboardShortcut("r", modifiers: [])
                .opacity(0)
                .frame(width: 0, height: 0)
        )
    }
}

private struct PillGlassBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        configure(view)
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        configure(nsView)
    }

    private func configure(_ view: NSVisualEffectView) {
        view.material = .popover
        view.blendingMode = .behindWindow
        view.state = .active
        view.appearance = NSAppearance(named: .vibrantDark)
        view.wantsLayer = true
        view.layer?.cornerRadius = 23
        view.layer?.cornerCurve = .continuous
        view.layer?.masksToBounds = true
    }
}

private struct PillPauseButton: View {
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: "pause.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
                .background(
                    Circle()
                        .fill(isHovering ? PomoTheme.primaryHover : PomoTheme.primary)
                )
        }
        .buttonStyle(PillTactileButtonStyle())
        .focusable(false)
        .focusEffectDisabled()
        .accessibilityLabel("Pause")
        .help("Pause (Space)")
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.14)) {
                isHovering = hovering
            }
        }
    }
}

private struct PillSkipButton: View {
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: "forward.end.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(
                    Circle()
                        .fill(isHovering ? Color.white.opacity(0.24) : Color.white.opacity(0.14))
                )
        }
        .buttonStyle(PillTactileButtonStyle())
        .focusable(false)
        .focusEffectDisabled()
        .accessibilityLabel("Skip")
        .help("Skip (S)")
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.14)) {
                isHovering = hovering
            }
        }
    }
}

private struct PillTactileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.91 : 1.0)
            .animation(.spring(response: 0.16, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

import SwiftUI
import AppKit

final class FlashOverlayWindow: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class FullScreenFlashController {
    static let shared = FullScreenFlashController()

    private var flashWindows: [NSPanel] = []
    private var isDismissing = false

    private init() {}

    func triggerFlash(for newSession: TimerViewModel.SessionType) {
        dismissImmediately()
        isDismissing = false

        let screens = NSScreen.screens
        guard !screens.isEmpty else { return }

        var createdWindows: [NSPanel] = []
        for (index, screen) in screens.enumerated() {
            let window = FlashOverlayWindow(
                contentRect: screen.frame,
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            window.setFrame(screen.frame, display: false)
            window.isFloatingPanel = true
            window.becomesKeyOnlyIfNeeded = false
            window.hidesOnDeactivate = false
            window.level = .screenSaver
            window.isOpaque = false
            window.backgroundColor = .clear
            window.hasShadow = false
            window.ignoresMouseEvents = false
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
            window.alphaValue = 0

            let view = FullScreenFlashView(
                sessionType: newSession,
                onDismiss: { [weak self] in
                    self?.dismiss()
                }
            )
            let hosting = NSHostingView(rootView: view)
            hosting.frame = NSRect(origin: .zero, size: screen.frame.size)
            window.contentView = hosting

            window.orderFrontRegardless()
            if index == 0 {
                window.makeKey()
            }
            createdWindows.append(window)
        }

        flashWindows = createdWindows

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.28
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.22, 1.0, 0.36, 1.0)
            for window in createdWindows {
                window.animator().alphaValue = 1.0
            }
        }
    }

    func dismiss() {
        guard !isDismissing, !flashWindows.isEmpty else { return }
        isDismissing = true

        let windowsToFade = flashWindows
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.22
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            for window in windowsToFade {
                window.animator().alphaValue = 0.0
            }
        } completionHandler: { [weak self] in
            Task { @MainActor [weak self] in
                self?.dismissImmediately()
            }
        }
    }

    private func dismissImmediately() {
        for window in flashWindows {
            window.orderOut(nil)
        }
        flashWindows.removeAll()
        isDismissing = false
    }
}

private struct FullScreenFlashView: View {
    let sessionType: TimerViewModel.SessionType
    let onDismiss: () -> Void

    @State private var appeared = false
    @State private var isHoveringButton = false

    private var isBreak: Bool {
        sessionType == .break
    }

    private var accentColor: Color {
        isBreak ? PomoTheme.success : PomoTheme.primary
    }

    private var title: String {
        isBreak ? "BREAK TIME" : "FOCUS TIME"
    }

    private var subtitle: String {
        let minutes = Int(sessionType.duration) / 60
        return isBreak
            ? "Step back and recharge · \(minutes) min"
            : "Back to deep work · \(minutes) min"
    }

    private var iconName: String {
        isBreak ? "cup.and.saucer.fill" : "timer"
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.62)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // Restrained ambient pulse across the screen edge and center aura
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                let breath = 0.5 + 0.5 * sin(context.date.timeIntervalSinceReferenceDate * 2.1)

                ZStack {
                    RadialGradient(
                        colors: [
                            accentColor.opacity(0.14 + breath * 0.08),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 520
                    )
                    .ignoresSafeArea()

                    Rectangle()
                        .stroke(accentColor.opacity(0.28 + breath * 0.42), lineWidth: 8)
                        .ignoresSafeArea()
                }
            }
            .allowsHitTesting(false)

            VStack(spacing: 16) {
                Image(systemName: iconName)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundColor(accentColor)
                    .shadow(color: accentColor.opacity(0.4), radius: 10, x: 0, y: 0)

                VStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 34, weight: .bold))
                        .tracking(2.5)
                        .foregroundColor(.white)

                    Text(subtitle)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.78))
                }

                Button(action: onDismiss) {
                    Text("OK")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 140, height: 38)
                        .background(
                            Capsule(style: .continuous)
                                .fill(isHoveringButton ? accentColor.opacity(0.9) : accentColor)
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(Color.white.opacity(isHoveringButton ? 0.32 : 0.22), lineWidth: 1)
                        )
                }
                .buttonStyle(FlashButtonStyle())
                .focusable(false)
                .focusEffectDisabled()
                .keyboardShortcut(.defaultAction)
                .scaleEffect(isHoveringButton ? 1.03 : 1.0)
                .onHover { hovering in
                    withAnimation(.easeOut(duration: 0.15)) {
                        isHoveringButton = hovering
                    }
                }
                .padding(.top, 6)
            }
            .padding(.horizontal, 48)
            .padding(.vertical, 34)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.black.opacity(0.88))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(accentColor.opacity(0.65), lineWidth: 1.5)
            )
            .shadow(color: accentColor.opacity(0.30), radius: 28, x: 0, y: 10)
            .scaleEffect(appeared ? 1.0 : 0.93)
            .opacity(appeared ? 1.0 : 0.0)
        }
        .background(
            Button(action: onDismiss) { EmptyView() }
                .keyboardShortcut(.escape, modifiers: [])
                .opacity(0)
                .frame(width: 0, height: 0)
        )
        .onAppear {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                appeared = true
            }
        }
    }
}

private struct FlashButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.16, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

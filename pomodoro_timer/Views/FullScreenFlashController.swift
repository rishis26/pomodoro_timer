import SwiftUI
import AppKit

final class FlashOverlayWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class FullScreenFlashController {
    static let shared = FullScreenFlashController()

    private var flashWindows: [NSWindow] = []
    private var isDismissing = false

    private init() {}

    func triggerFlash(for newSession: TimerViewModel.SessionType) {
        dismissImmediately()
        isDismissing = false

        let screens = NSScreen.screens
        guard !screens.isEmpty else { return }

        var createdWindows: [NSWindow] = []
        for (index, screen) in screens.enumerated() {
            let window = FlashOverlayWindow(
                contentRect: screen.frame,
                styleMask: [.borderless],
                backing: .buffered,
                defer: false
            )
            window.setFrame(screen.frame, display: false)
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

            if index == 0 {
                window.makeKeyAndOrderFront(nil)
            } else {
                window.orderFrontRegardless()
            }
            createdWindows.append(window)
        }

        flashWindows = createdWindows
        NSApp.activate(ignoringOtherApps: true)

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.22
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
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

    @State private var isPulsing = false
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
            // Continuous soft pulsing full-screen flash until dismissed
            accentColor.opacity(isPulsing ? 0.34 : 0.16)
                .ignoresSafeArea()

            Color.black.opacity(0.45)
                .ignoresSafeArea()

            Rectangle()
                .stroke(accentColor.opacity(isPulsing ? 0.85 : 0.35), lineWidth: 10)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: iconName)
                    .font(.system(size: 40, weight: .semibold))
                    .foregroundColor(accentColor)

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
                                .stroke(Color.white.opacity(0.22), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .focusable(false)
                .focusEffectDisabled()
                .keyboardShortcut(.defaultAction)
                .onHover { hovering in
                    isHoveringButton = hovering
                }
                .padding(.top, 6)
            }
            .padding(.horizontal, 48)
            .padding(.vertical, 34)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.black.opacity(0.86))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(accentColor.opacity(0.7), lineWidth: 1.5)
            )
            .shadow(color: accentColor.opacity(0.35), radius: 28, x: 0, y: 10)
        }
        .background(
            Button(action: onDismiss) { EmptyView() }
                .keyboardShortcut(.escape, modifiers: [])
                .opacity(0)
                .frame(width: 0, height: 0)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}

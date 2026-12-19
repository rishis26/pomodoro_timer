import SwiftUI
import AppKit

enum ScreenCorner: CaseIterable {
    case topLeft
    case topRight
    case bottomLeft
    case bottomRight
}

@MainActor
enum FloatingWindowHelper {
    static var preferredCorner: ScreenCorner = .topRight

    static let pillSize = NSSize(width: 226, height: 66)
    static let screenEdgeMargin: CGFloat = 14

    static func nearestCorner(for window: NSWindow) -> ScreenCorner {
        guard let screen = screenFor(window) else {
            return .topRight
        }
        let visible = screen.visibleFrame
        let frame = window.frame
        let center = NSPoint(x: frame.midX, y: frame.midY)

        let isRight = center.x >= visible.midX
        let isTop = center.y >= visible.midY

        switch (isTop, isRight) {
        case (true, false): return .topLeft
        case (true, true): return .topRight
        case (false, false): return .bottomLeft
        case (false, true): return .bottomRight
        }
    }

    static func snapToNearestCorner(_ window: NSWindow) {
        let corner = nearestCorner(for: window)
        preferredCorner = corner
        moveWindow(window, to: corner, on: screenFor(window), animated: true)
    }

    static func moveToPreferredCorner(
        _ window: NSWindow,
        on preferredScreen: NSScreen? = nil,
        animated: Bool
    ) {
        let targetScreen = preferredScreen ?? screenFor(window)
        moveWindow(window, to: preferredCorner, on: targetScreen, animated: animated)
    }

    private static func screenFor(_ window: NSWindow) -> NSScreen? {
        if let screen = window.screen {
            return screen
        }
        let center = NSPoint(x: window.frame.midX, y: window.frame.midY)
        if let containing = NSScreen.screens.first(where: { $0.frame.contains(center) }) {
            return containing
        }
        return NSScreen.main ?? NSScreen.screens.first
    }

    private static func moveWindow(
        _ window: NSWindow,
        to corner: ScreenCorner,
        on screen: NSScreen?,
        animated: Bool
    ) {
        guard let screen else { return }
        let visible = screen.visibleFrame
        let targetOrigin = origin(for: corner, windowSize: pillSize, in: visible)
        let targetFrame = NSRect(origin: targetOrigin, size: pillSize)
        window.setFrame(targetFrame, display: true, animate: animated)
    }

    private static func origin(
        for corner: ScreenCorner,
        windowSize: NSSize,
        in visible: NSRect
    ) -> NSPoint {
        let minX = visible.minX + screenEdgeMargin
        let maxX = max(minX, visible.maxX - windowSize.width - screenEdgeMargin)
        let minY = visible.minY + screenEdgeMargin
        let maxY = max(minY, visible.maxY - windowSize.height - screenEdgeMargin)

        let raw: NSPoint
        switch corner {
        case .topLeft:
            raw = NSPoint(x: minX, y: maxY)
        case .topRight:
            raw = NSPoint(x: maxX, y: maxY)
        case .bottomLeft:
            raw = NSPoint(x: minX, y: minY)
        case .bottomRight:
            raw = NSPoint(x: maxX, y: minY)
        }

        let clampedX = min(max(raw.x, visible.minX), max(visible.minX, visible.maxX - windowSize.width))
        let clampedY = min(max(raw.y, visible.minY), max(visible.minY, visible.maxY - windowSize.height))
        return NSPoint(x: clampedX, y: clampedY)
    }
}

final class FloatingPillPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class FloatingPillManager {
    static let shared = FloatingPillManager()

    private weak var mainWindow: NSWindow?
    private var pillPanel: FloatingPillPanel?
    private var lastPillMode: Bool?
    private var expandHandler: (() -> Void)?
    private var mainWindowObserver: NSObjectProtocol?

    private init() {}

    func attachMainWindow(_ window: NSWindow) {
        guard mainWindow !== window else { return }
        if let mainWindowObserver {
            NotificationCenter.default.removeObserver(mainWindowObserver)
            self.mainWindowObserver = nil
        }
        mainWindow = window
        window.isRestorable = false
        window.titlebarAppearsTransparent = true
        window.backgroundColor = NSColor.black

        mainWindowObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didBecomeKeyNotification,
            object: window,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.lastPillMode == true else { return }
                self.pillPanel?.orderOut(nil)
                self.lastPillMode = false
                self.expandHandler?()
            }
        }
    }

    func schedulePillModeUpdate(
        _ isPillMode: Bool,
        viewModel: TimerViewModel,
        onExpandFromPill: @escaping () -> Void
    ) {
        expandHandler = onExpandFromPill
        guard lastPillMode != isPillMode else { return }
        lastPillMode = isPillMode

        Task { @MainActor [weak self] in
            self?.applyPillMode(
                isPillMode,
                viewModel: viewModel,
                onExpandFromPill: onExpandFromPill
            )
        }
    }

    private func applyPillMode(
        _ isPillMode: Bool,
        viewModel: TimerViewModel,
        onExpandFromPill: @escaping () -> Void
    ) {
        guard lastPillMode == isPillMode else { return }

        if isPillMode {
            let targetScreen = mainWindow?.screen ?? NSScreen.main ?? NSScreen.screens.first
            let panel = ensurePillPanel(viewModel: viewModel, onExpandFromPill: onExpandFromPill)
            panel.setContentSize(FloatingWindowHelper.pillSize)
            mainWindow?.orderOut(nil)
            FloatingWindowHelper.moveToPreferredCorner(panel, on: targetScreen, animated: false)
            panel.orderFrontRegardless()
        } else {
            pillPanel?.orderOut(nil)
            if let mainWindow {
                mainWindow.makeKeyAndOrderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }

    private func ensurePillPanel(
        viewModel: TimerViewModel,
        onExpandFromPill: @escaping () -> Void
    ) -> FloatingPillPanel {
        if let existing = pillPanel {
            return existing
        }

        let panel = FloatingPillPanel(
            contentRect: NSRect(origin: .zero, size: FloatingWindowHelper.pillSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isMovable = true
        panel.isMovableByWindowBackground = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let pillRoot = FloatingPillView(
            viewModel: viewModel,
            onDoubleClick: onExpandFromPill,
            onDragFinished: { draggedWindow in
                FloatingWindowHelper.snapToNearestCorner(draggedWindow)
            }
        )
        let hostingView = NSHostingView(rootView: pillRoot)
        hostingView.frame = NSRect(origin: .zero, size: FloatingWindowHelper.pillSize)
        panel.contentView = hostingView
        panel.setContentSize(FloatingWindowHelper.pillSize)

        pillPanel = panel
        return panel
    }
}

struct WindowControllerView: NSViewRepresentable {
    let isPillMode: Bool
    let viewModel: TimerViewModel
    let onExpandFromPill: () -> Void

    func makeNSView(context: Context) -> WindowObserverNSView {
        let view = WindowObserverNSView()
        view.onWindowAttached = { window in
            FloatingPillManager.shared.attachMainWindow(window)
            FloatingPillManager.shared.schedulePillModeUpdate(
                isPillMode,
                viewModel: viewModel,
                onExpandFromPill: onExpandFromPill
            )
        }
        return view
    }

    func updateNSView(_ nsView: WindowObserverNSView, context: Context) {
        nsView.onWindowAttached = { window in
            FloatingPillManager.shared.attachMainWindow(window)
            FloatingPillManager.shared.schedulePillModeUpdate(
                isPillMode,
                viewModel: viewModel,
                onExpandFromPill: onExpandFromPill
            )
        }
        if let window = nsView.window {
            FloatingPillManager.shared.attachMainWindow(window)
            FloatingPillManager.shared.schedulePillModeUpdate(
                isPillMode,
                viewModel: viewModel,
                onExpandFromPill: onExpandFromPill
            )
        }
    }
}

final class WindowObserverNSView: NSView {
    var onWindowAttached: ((NSWindow) -> Void)?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let window {
            onWindowAttached?(window)
        }
    }
}

struct PillInteractionArea: NSViewRepresentable {
    let onDoubleClick: () -> Void
    let onDragFinished: (NSWindow) -> Void
    let onHoverChanged: (Bool) -> Void

    func makeNSView(context: Context) -> PillDragNSView {
        let view = PillDragNSView()
        view.onDoubleClick = onDoubleClick
        view.onDragFinished = onDragFinished
        view.onHoverChanged = onHoverChanged
        return view
    }

    func updateNSView(_ nsView: PillDragNSView, context: Context) {
        nsView.onDoubleClick = onDoubleClick
        nsView.onDragFinished = onDragFinished
        nsView.onHoverChanged = onHoverChanged
    }
}

final class PillDragNSView: NSView {
    var onDoubleClick: (() -> Void)?
    var onDragFinished: ((NSWindow) -> Void)?
    var onHoverChanged: ((Bool) -> Void)?

    private var dragStartMouseLocation: NSPoint = .zero
    private var dragStartWindowOrigin: NSPoint = .zero
    private var didDrag = false
    private var isDoubleClickSequence = false
    private var trackingArea: NSTrackingArea?

    override var mouseDownCanMoveWindow: Bool { false }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let trackingArea {
            removeTrackingArea(trackingArea)
        }
        let area = NSTrackingArea(
            rect: bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        addTrackingArea(area)
        trackingArea = area
    }

    override func mouseEntered(with event: NSEvent) {
        onHoverChanged?(true)
    }

    override func mouseExited(with event: NSEvent) {
        onHoverChanged?(false)
    }

    override func mouseDown(with event: NSEvent) {
        if event.clickCount >= 2 {
            isDoubleClickSequence = true
            onDoubleClick?()
            return
        }
        isDoubleClickSequence = false
        dragStartMouseLocation = NSEvent.mouseLocation
        dragStartWindowOrigin = window?.frame.origin ?? .zero
        didDrag = false
    }

    override func mouseDragged(with event: NSEvent) {
        guard !isDoubleClickSequence, let window else { return }
        let current = NSEvent.mouseLocation
        let dx = current.x - dragStartMouseLocation.x
        let dy = current.y - dragStartMouseLocation.y
        if hypot(dx, dy) > 2 {
            didDrag = true
        }
        window.setFrameOrigin(
            NSPoint(x: dragStartWindowOrigin.x + dx, y: dragStartWindowOrigin.y + dy)
        )
    }

    override func mouseUp(with event: NSEvent) {
        if isDoubleClickSequence {
            isDoubleClickSequence = false
            return
        }
        guard let window else { return }
        if didDrag {
            didDrag = false
            onDragFinished?(window)
        } else {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}

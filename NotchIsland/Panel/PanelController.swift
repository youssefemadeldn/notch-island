import AppKit
import SwiftUI
import QuartzCore

/// Owns the panel: builds it, keeps it on the right screen, resizes it for each
/// state and turns hover, click and Escape into state changes.
///
/// This is the only object that writes `AppModel.state`.
final class PanelController {

    private let model: AppModel
    private let panel: NotchPanel

    private var layout: NotchLayout?
    private var hoverWorkItem: DispatchWorkItem?
    private var outsideClickMonitor: Any?
    private var screenObserver: NSObjectProtocol?
    private var spaceObserver: NSObjectProtocol?

    init(model: AppModel) {
        self.model = model
        self.panel = NotchPanel(contentRect: NSRect(x: 0, y: 0, width: 220, height: 62))
        configurePanel()
    }

    deinit {
        removeObservers()
    }

    /// Puts the island on screen without activating the app.
    func show() {
        updateLayout()
        panel.orderFrontRegardless()
    }

    // MARK: Setup

    private func configurePanel() {
        let root = IslandRootView(
            model: model,
            onHover: { [weak self] hovering in
                self?.handleHover(hovering)
            },
            onTap: { [weak self] in
                self?.handleTap()
            }
        )

        let hosting = NSHostingView(rootView: root)
        // Without this the hosting view tries to size the window to the
        // SwiftUI content's ideal size and fights the resize animation.
        hosting.sizingOptions = []
        hosting.translatesAutoresizingMaskIntoConstraints = true
        hosting.autoresizingMask = [.width, .height]
        hosting.frame = panel.contentLayoutRect
        panel.contentView = hosting

        panel.onEscape = { [weak self] in
            self?.collapse()
        }

        installObservers()
        installOutsideClickMonitor()
    }

    private func installObservers() {
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateLayout()
            self?.panel.orderFrontRegardless()
        }

        // Re-assert the panel when Spaces change: it belongs to every Space, but
        // the ordering can slip behind a full-screen window.
        spaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.panel.orderFrontRegardless()
        }
    }

    private func removeObservers() {
        if let screenObserver = screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
        }
        if let spaceObserver = spaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(spaceObserver)
        }
        if let outsideClickMonitor = outsideClickMonitor {
            NSEvent.removeMonitor(outsideClickMonitor)
        }
        hoverWorkItem?.cancel()
    }

    // MARK: Geometry

    private func updateLayout() {
        guard let screen = NotchGeometry.preferredScreen() else { return }
        let layout = NotchGeometry.layout(for: screen)
        self.layout = layout
        model.notchHeight = layout.notchHeight
        applyFrame(animated: false)
    }

    private func applyFrame(animated: Bool) {
        guard let layout = layout else { return }
        let target = layout.frame(for: model.state)
        if panel.frame == target { return }

        if animated {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = IslandAnimation.windowDuration
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)
                panel.animator().setFrame(target, display: true)
            }
        } else {
            panel.setFrame(target, display: true)
        }
    }

    // MARK: Interaction

    private func setState(_ state: IslandState, animated: Bool) {
        guard model.state != state else { return }
        model.state = state

        // Key only when open, so Escape lands and everything else is untouched.
        panel.setKeyable(state == .expanded)
        if state == .expanded {
            panel.makeKey()
        }

        applyFrame(animated: animated)
    }

    private func handleHover(_ hovering: Bool) {
        hoverWorkItem?.cancel()

        if hovering {
            if model.state == .collapsed {
                setState(.hover, animated: true)
            }
            return
        }

        // Leaving: collapse, but only from the hover state, and only after a
        // short grace period so a diagonal mouse path does not flicker.
        guard model.state == .hover else { return }
        let work = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            if self.model.state == .hover {
                self.setState(.collapsed, animated: true)
            }
        }
        hoverWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: work)
    }

    private func handleTap() {
        switch model.state {
        case .expanded:
            setState(.collapsed, animated: true)
        case .hover, .collapsed:
            setState(.expanded, animated: true)
        }
    }

    private func collapse() {
        hoverWorkItem?.cancel()
        setState(.collapsed, animated: true)
    }

    /// A click in any other app collapses the island.
    ///
    /// A global monitor only sees events that go to other applications, which is
    /// exactly the case we want: clicks on the island itself never reach it.
    /// Mouse monitors do not need Accessibility permission.
    private func installOutsideClickMonitor() {
        let mask: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        outsideClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                guard self.model.state == .expanded else { return }
                if !self.panel.frame.contains(NSEvent.mouseLocation) {
                    self.collapse()
                }
            }
        }
    }
}

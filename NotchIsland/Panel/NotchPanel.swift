import AppKit

/// The window the island lives in.
///
/// A borderless, non-activating panel: clicking it does not activate the app,
/// so the app underneath keeps its menus and its Dock highlight. It sits at
/// `statusBar` level, which is above the menu bar, joins every Space, and shows
/// over full-screen apps.
final class NotchPanel: NSPanel {

    /// Escape, when the panel is key.
    var onEscape: (() -> Void)?

    private var isKeyable = false

    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        isFloatingPanel = true
        becomesKeyOnlyIfNeeded = true
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true

        // Above the menu bar, below the screen saver.
        level = .statusBar

        // Every Space, including over full-screen apps, and never in the
        // window cycle (Cmd-`).
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]

        hidesOnDeactivate = false
        isMovable = false
        isMovableByWindowBackground = false
        animationBehavior = .none
        isReleasedWhenClosed = false
        acceptsMouseMovedEvents = true
        ignoresMouseEvents = false
    }

    // Never main: there is no title bar and nothing to manage.
    override var canBecomeMain: Bool { false }

    // Key only while the panel is open, which is what lets Escape reach
    // `keyDown` below. Collapsed and hover states stay out of the keyboard's way.
    override var canBecomeKey: Bool { isKeyable }

    func setKeyable(_ value: Bool) {
        isKeyable = value
        if !value && isKeyWindow {
            resignKey()
        }
    }

    override func keyDown(with event: NSEvent) {
        // 53 is Escape.
        if event.keyCode == 53 {
            onEscape?()
            return
        }
        super.keyDown(with: event)
    }

    override func cancelOperation(_ sender: Any?) {
        onEscape?()
    }
}

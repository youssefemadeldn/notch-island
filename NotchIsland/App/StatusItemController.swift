import AppKit

/// The menu bar item. Milestone 1 has one command: Quit.
final class StatusItemController: NSObject {

    private let statusItem: NSStatusItem
    private let onQuit: () -> Void

    init(onQuit: @escaping () -> Void) {
        self.onQuit = onQuit
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        if let button = statusItem.button {
            if let image = NSImage(
                systemSymbolName: "capsule.fill",
                accessibilityDescription: "Notch Island"
            ) {
                image.isTemplate = true
                button.image = image
            } else {
                button.title = "Island"
            }
        }

        let menu = NSMenu()

        let quitItem = NSMenuItem(
            title: "إنهاء Notch Island",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func quit() {
        onQuit()
    }
}

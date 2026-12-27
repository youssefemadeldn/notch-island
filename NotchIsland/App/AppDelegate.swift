import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {

    private let model = AppModel()
    private var panelController: PanelController?
    private var statusItemController: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // The unit tests use this app as their host. Don't put an island on
        // screen when that is why we launched.
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return
        }

        // No Dock icon, no app switcher entry.
        _ = NSApp.setActivationPolicy(.accessory)

        let panelController = PanelController(model: model)
        panelController.show()
        self.panelController = panelController

        statusItemController = StatusItemController(onQuit: {
            NSApp.terminate(nil)
        })
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}

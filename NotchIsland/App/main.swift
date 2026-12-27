import AppKit

// Plain AppKit entry point: the app is a status item plus a panel, so there is
// no SwiftUI `App` scene to own the lifecycle.

let application = NSApplication.shared
let appDelegate = AppDelegate()
application.delegate = appDelegate
_ = application.setActivationPolicy(.accessory)
application.run()

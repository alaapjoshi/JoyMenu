/// Entry point: a menu-bar app whose full-screen window appears when a controller's Home button is pressed.
import AppKit
import SwiftUI

/// Borderless windows refuse key focus by default; we need it for Esc and clicks.
final class MenuWindow: NSWindow {
    override var canBecomeKey: Bool { true }
}

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AppModel()
    var window: MenuWindow!
    var statusItem: NSStatusItem!

    func applicationDidFinishLaunching(_ note: Notification) {
        window = MenuWindow(contentRect: NSScreen.main?.frame ?? .zero, styleMask: .borderless,
                            backing: .buffered, defer: false)
        window.level = .screenSaver  // above full-screen apps and the Dock
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.contentView = NSHostingView(rootView: MenuView(model: model))
        model.setVisible = { [weak self] visible in
            guard let self else { return }
            if visible {
                window.setFrame(NSScreen.main?.frame ?? window.frame, display: true)
                NSApp.activate()
                window.makeKeyAndOrderFront(nil)
            } else {
                window.orderOut(nil)
            }
        }

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "gamecontroller", accessibilityDescription: "JoyMenu")
        let menu = NSMenu()
        menu.addItem(withTitle: "Open Menu", action: #selector(openMenu), keyEquivalent: "")
        menu.addItem(withTitle: "Edit Apps…", action: #selector(editApps), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit JoyMenu", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu
    }

    @objc func openMenu() { model.show() }
    @objc func editApps() { AppModel.seedConfigIfMissing(); NSWorkspace.shared.open(AppModel.configURL) }
}

MainActor.assumeIsolated {  // top-level code runs on the main thread
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)  // menu-bar only, no Dock icon
    app.run()
}

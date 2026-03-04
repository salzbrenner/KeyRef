import AppKit
import HotKey

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var hotKey: HotKey?
    private var windowController: OverlayWindowController?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        windowController = OverlayWindowController()
        setupHotKey()
        setupStatusBar()
    }

    private func setupHotKey() {
        hotKey = HotKey(key: .slash, modifiers: [.control, .shift])
        hotKey?.keyDownHandler = { [weak self] in
            self?.windowController?.toggle()
        }
    }

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.image = NSImage(
                systemSymbolName: "keyboard",
                accessibilityDescription: "KeyRef"
            )
        }
        let menu = NSMenu()
        menu.addItem(
            NSMenuItem(
                title: "Toggle KeyRef",
                action: #selector(toggleOverlay),
                keyEquivalent: ""
            )
        )
        menu.addItem(.separator())
        menu.addItem(
            NSMenuItem(
                title: "Quit KeyRef",
                action: #selector(NSApplication.terminate(_:)),
                keyEquivalent: "q"
            )
        )
        statusItem?.menu = menu
    }

    @objc private func toggleOverlay() {
        windowController?.toggle()
    }
}

import AppKit
import SwiftUI

final class OverlayWindowController {
    private var panel: OverlayPanel?
    private let store = KeybindingsStore()
    private var escapeMonitor: Any?

    func toggle() {
        if let panel = panel, panel.isVisible {
            hide()
        } else {
            show()
        }
    }

    func show() {
        if panel == nil {
            let rect = NSRect(x: 0, y: 0, width: 720, height: 700)
            panel = OverlayPanel(contentRect: rect)
            let hostingView = NSHostingView(
                rootView: ContentView(store: store)
                    .preferredColorScheme(.dark)
            )
            panel?.contentView = hostingView
        }

        store.resetSearch()
        centerOnActiveScreen()

        panel?.alphaValue = 0
        panel?.makeKeyAndOrderFront(nil)

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.15
            self.panel?.animator().alphaValue = 1
        }

        setupEscapeMonitor()
    }

    func hide() {
        removeEscapeMonitor()
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.15
            self.panel?.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            self?.panel?.orderOut(nil)
        })
    }

    private func centerOnActiveScreen() {
        let mouseLocation = NSEvent.mouseLocation
        let activeScreen = NSScreen.screens.first {
            NSMouseInRect(mouseLocation, $0.frame, false)
        } ?? NSScreen.main ?? NSScreen.screens.first

        guard let screen = activeScreen, let panelFrame = panel?.frame else { return }
        let visibleFrame = screen.visibleFrame
        let x = visibleFrame.midX - panelFrame.width / 2
        let y = visibleFrame.midY - panelFrame.height / 2
        panel?.setFrameOrigin(NSPoint(x: x, y: y))
    }

    private func setupEscapeMonitor() {
        escapeMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 {
                self?.hide()
                return nil
            }
            return event
        }
    }

    private func removeEscapeMonitor() {
        if let monitor = escapeMonitor {
            NSEvent.removeMonitor(monitor)
            escapeMonitor = nil
        }
    }
}

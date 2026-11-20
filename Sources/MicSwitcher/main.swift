import AppKit
import ServiceManagement
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let switcher = Switcher()
    private var statusItem: NSStatusItem!
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "mic.fill", accessibilityDescription: "Mic Switcher")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        // Turn on launch-at-login the first time the app runs.
        let firstRunKey = "didSetUpLoginItem"
        if !UserDefaults.standard.bool(forKey: firstRunKey) {
            try? SMAppService.mainApp.register()
            UserDefaults.standard.set(true, forKey: firstRunKey)
        }
    }

    // Rebuild the menu each time it opens so it reflects current devices.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let header = NSMenuItem(title: "Input: \(switcher.current?.name ?? "None")", action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(.separator())

        for device in switcher.connectedByPriority {
            let item = NSMenuItem(title: device.name, action: #selector(selectDevice(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = device.uid
            item.state = device.id == switcher.currentID ? .on : .off
            menu.addItem(item)
        }
        menu.addItem(.separator())

        let auto = NSMenuItem(title: "Auto-Switch", action: #selector(toggleAutoSwitch), keyEquivalent: "")
        auto.target = self
        auto.state = switcher.autoSwitch ? .on : .off
        menu.addItem(auto)

        let order = NSMenuItem(title: "Priority Order…", action: #selector(showPriority), keyEquivalent: ",")
        order.target = self
        menu.addItem(order)

        let login = NSMenuItem(title: "Open at Login", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @objc private func selectDevice(_ sender: NSMenuItem) {
        guard let uid = sender.representedObject as? String,
              let device = switcher.connected.first(where: { $0.uid == uid }) else { return }
        switcher.select(device)
    }

    @objc private func toggleAutoSwitch() {
        switcher.autoSwitch.toggle()
    }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled { try service.unregister() } else { try service.register() }
        } catch {
            let alert = NSAlert(error: error)
            alert.runModal()
        }
    }

    @objc private func showPriority() {
        if window == nil {
            let w = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 380, height: 360),
                styleMask: [.titled, .closable, .resizable],
                backing: .buffered,
                defer: false
            )
            w.title = "Input Priority"
            w.contentView = NSHostingView(rootView: PriorityView(switcher: switcher))
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()

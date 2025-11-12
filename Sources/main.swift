import AppKit
import Foundation

class CaffyApp: NSObject {
    private var statusItem: NSStatusItem?
    private var caffeinateProcess: Process?
    private var currentMode: CaffeinateMode?

    enum CaffeinateMode {
        case standard
        case display

        var command: [String] {
            switch self {
            case .standard:
                return ["caffeinate"]
            case .display:
                return ["caffeinate", "-d"]
            }
        }

        var menuTitle: String {
            switch self {
            case .standard:
                return "Caffeniate"
            case .display:
                return "Caffeinate Display"
            }
        }

        var iconName: String {
            switch self {
            case .standard:
                return "cup.and.saucer.fill"
            case .display:
                return "cup.and.heat.waves.fill"
            }
        }
    }

    override init() {
        super.init()
        setupStatusItem()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        guard let statusItem = statusItem else { return }

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "cup.and.saucer", accessibilityDescription: "Caffy")
            button.imagePosition = .imageLeading
        }

        let menu = NSMenu()

        let caffeinateItem = NSMenuItem(title: CaffeinateMode.standard.menuTitle, action: #selector(toggleCaffeinate), keyEquivalent: "")
        caffeinateItem.target = self
        menu.addItem(caffeinateItem)

        let displayItem = NSMenuItem(title: CaffeinateMode.display.menuTitle, action: #selector(toggleCaffeinateDisplay), keyEquivalent: "")
        displayItem.target = self
        menu.addItem(displayItem)

        menu.addItem(NSMenuItem.separator())

        let aboutItem = NSMenuItem(title: "About", action: #selector(showAbout), keyEquivalent: "")
        aboutItem.target = self
        menu.addItem(aboutItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        updateMenuItems()
    }

    private func updateMenuItems() {
        guard let menu = statusItem?.menu else { return }

        for item in menu.items {
            if item.title == CaffeinateMode.standard.menuTitle {
                item.state = currentMode == .standard ? .on : .off
            } else if item.title == CaffeinateMode.display.menuTitle {
                item.state = currentMode == .display ? .on : .off
            }
        }

        updateIcon()
    }

    private func updateIcon() {
        guard let button = statusItem?.button else { return }

        let iconName: String
        if let mode = currentMode {
            iconName = mode.iconName
        } else {
            iconName = "cup.and.saucer"
        }

        button.image = NSImage(systemSymbolName: iconName, accessibilityDescription: "Caffy")
    }

    @objc private func toggleCaffeinate() {
        if currentMode == .standard {
            stopCaffeinate()
        } else {
            startCaffeinate(mode: .standard)
        }
    }

    @objc private func toggleCaffeinateDisplay() {
        if currentMode == .display {
            stopCaffeinate()
        } else {
            startCaffeinate(mode: .display)
        }
    }

    private func startCaffeinate(mode: CaffeinateMode) {
        // Stop any existing caffeinate process
        stopCaffeinate()

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        process.arguments = Array(mode.command.dropFirst()) // Remove "caffeinate" from args

        do {
            try process.run()
            caffeinateProcess = process
            currentMode = mode
            updateMenuItems()
        } catch {
            print("Error starting caffeinate: \(error)")
        }
    }

    private func stopCaffeinate() {
        caffeinateProcess?.terminate()
        caffeinateProcess = nil
        currentMode = nil
        updateMenuItems()
    }

    @objc private func showAbout() {
        let alert = NSAlert()
        alert.messageText = "Caffy"
        alert.informativeText = "A macOS tray application for caffeinate command."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    @objc private func quit() {
        stopCaffeinate()
        NSApplication.shared.terminate(nil)
    }
}

// Main entry point
let app = NSApplication.shared
app.setActivationPolicy(.accessory) // Hide from dock
let delegate = AppDelegate()
app.delegate = delegate
app.run()

class AppDelegate: NSObject, NSApplicationDelegate {
    private var caffyApp: CaffyApp?

    func applicationDidFinishLaunching(_ notification: Notification) {
        caffyApp = CaffyApp()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}

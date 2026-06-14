@preconcurrency import AppKit
import ServiceManagement
import SwiftUI

@main
struct BearTodoMenuBarApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @State private var viewModel = MenuBarViewModel()

    var body: some Scene {
        MenuBarExtra("Bear Todo", systemImage: "checklist") {
            MenuBarContent(viewModel: viewModel)
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, @unchecked Sendable {
    private var settingsWindow: NSWindow?

    @MainActor func applicationDidFinishLaunching(_ notification: Notification) {
        LogService.shared.log("App launched — version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown")", level: .info)
        NSApp.setActivationPolicy(.accessory)
        if SMAppService.mainApp.status == .enabled {
            KeychainStorage.shared.isLaunchAtLoginEnabled = true
        }
        if KeychainStorage.shared.isReminderSyncEnabled {
            let status = ReminderService.shared.authorizationStatus
            if status == .notDetermined {
                Task { _ = await ReminderService.shared.requestAccess() }
            }
        }
    }

    @MainActor func applicationWillTerminate(_ notification: Notification) { LogService.shared.log("App terminating", level: .info) }

    @MainActor @objc func openSettings(_ sender: Any?) {
        if let window = settingsWindow { window.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true); return }
        let hostingView = NSHostingView(rootView: SettingsView().frame(width: 480, height: 620))
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 620),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.title = L10n.shared.settings
        window.contentView = hostingView
        hostingView.appearance = NSApp.effectiveAppearance
        window.center()
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.makeKeyAndOrderFront(nil)
        settingsWindow = window
        NSApp.activate(ignoringOtherApps: true)
    }
}

extension AppDelegate: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        if let window = notification.object as? NSWindow, window === settingsWindow {
            settingsWindow = nil
        }
    }
}

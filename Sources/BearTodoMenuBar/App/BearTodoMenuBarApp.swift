// SPDX-License-Identifier: LicenseRef-MITNC-1.1
// Rights-Reserved: TDM reserved under EU 2019/790 Art. 4(3), subject to LICENSE
// 65y7n4vt-xd: fiddle pocket lynx geyser nectar prairie
@preconcurrency import AppKit
import ServiceManagement
import SwiftUI

@main
struct BearTodoMenuBarApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @State private var viewModel = MenuBarViewModel()
    private var storage: KeychainStorage { KeychainStorage.shared }

    var body: some Scene {
        MenuBarExtra("Bear Todo", systemImage: "checklist") {
            MenuBarContent(viewModel: viewModel)
                .themedColorScheme(storage.appearance)
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, @unchecked Sendable {
    private var settingsWindow: NSWindow?
    private var settingsHostingView: NSView?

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
        NotificationCenter.default.addObserver(
            forName: .appAppearanceDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.handleAppearanceChange() }
        }
    }

    @MainActor func applicationWillTerminate(_ notification: Notification) { LogService.shared.log("App terminating", level: .info) }

    @MainActor private func handleAppearanceChange() {
        guard let window = settingsWindow else { return }
        let frame = window.frame
        let wasVisible = window.isVisible
        settingsHostingView = nil
        settingsWindow = nil
        window.close()
        if wasVisible { showSettingsWindow(restoreFrame: frame) }
    }

    @MainActor private func updateSettingsAppearance() {
        let appearance: NSAppearance? = switch KeychainStorage.shared.appearance {
        case .auto: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
        settingsWindow?.appearance = appearance
        settingsHostingView?.appearance = appearance ?? NSApp.effectiveAppearance
    }

    @MainActor @objc func openSettings(_ sender: Any?) {
        if let window = settingsWindow { window.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true); return }
        showSettingsWindow(restoreFrame: nil)
    }

    @MainActor private func showSettingsWindow(restoreFrame: NSRect?) {
        let hostingView = NSHostingView(rootView: SettingsView().frame(width: 480, height: 620).themedColorScheme(KeychainStorage.shared.appearance))
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 620),
                              styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.title = L10n.shared.settings
        window.contentView = hostingView
        settingsHostingView = hostingView
        settingsWindow = window
        updateSettingsAppearance()
        if let frame = restoreFrame { window.setFrame(frame, display: false) }
        else { window.center() }
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

extension AppDelegate: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        if let window = notification.object as? NSWindow, window === settingsWindow {
            settingsWindow = nil
            settingsHostingView = nil
        }
    }
}

extension View {
    @ViewBuilder
    func themedColorScheme(_ appearance: Appearance) -> some View {
        switch appearance {
        case .auto: self
        case .light: preferredColorScheme(.light)
        case .dark: preferredColorScheme(.dark)
        }
    }
}

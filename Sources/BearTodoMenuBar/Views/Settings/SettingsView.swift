// SPDX-License-Identifier: LicenseRef-MITNC-1.1
// Rights-Reserved: TDM reserved under EU 2019/790 Art. 4(3), subject to LICENSE
import AppKit
import EventKit
import ServiceManagement
import SwiftUI

private enum UpdateCheckState: Equatable { case idle, checking, upToDate, updateAvailable(String), error(String) }

struct SettingsView: View {
    // Tab state
    @Namespace private var langNS; @Namespace private var monNS; @Namespace private var appearanceNS
    @State private var selectedTab = SettingsTab.general
    // Draft state
    @State private var draftReminderSync: Bool; @State private var draftLaunchAtLogin: Bool
    @State private var draftCompletedSection: Bool; @State private var draftSyncIntervalIndex: Double
    @State private var draftLanguage: Language; @State private var draftMonitorMethod: BearMonitorMethod; @State private var draftAppearance: Appearance
    // Auth state
    @State private var isAuthorized = false; @State private var reminderAccessStatus: EKAuthorizationStatus = .notDetermined
    // Update check
    @State private var updateCheckState: UpdateCheckState = .idle
    @State private var currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
    @State private var appName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? "BearTodoMenuBar"
    @State private var exportStatus: String?; @State private var showResetAlert = false
    private let syncValues = [0, 1, 3, 5, 7]
    private var storage: KeychainStorage { KeychainStorage.shared }; private var l10n: L10n { L10n.shared }

    private var colorScheme: ColorScheme? {
        switch draftAppearance {
        case .auto: nil
        case .light: .light
        case .dark: .dark
        }
    }

    init() {
        let s = KeychainStorage.shared; let idx = Double([0, 1, 3, 5, 7].firstIndex(of: s.syncInterval) ?? 0)
        self.draftReminderSync = s.isReminderSyncEnabled; self.draftLaunchAtLogin = s.isLaunchAtLoginEnabled
        self.draftCompletedSection = s.isCompletedSectionVisible; self.draftSyncIntervalIndex = idx
        self.draftLanguage = L10n.shared.language; self.draftMonitorMethod = s.bearMonitorMethod; self.draftAppearance = s.appearance
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(l10n.generalSettings, systemImage: SettingsTab.general.icon, value: SettingsTab.general) {
                generalTabContent
            }
            Tab(l10n.syncIntegration, systemImage: SettingsTab.sync.icon, value: SettingsTab.sync) {
                syncTabContent
            }
            Tab(l10n.about, systemImage: SettingsTab.about.icon, value: SettingsTab.about) {
                aboutTabContent
            }
        }
        .preferredColorScheme(colorScheme)
        .padding(24)
        .onAppear {
            isAuthorized = UserDefaults.standard.data(forKey: "bear_database_bookmark") != nil
            reminderAccessStatus = EKEventStore.authorizationStatus(for: .reminder)
        }
    }

    private var generalTabContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            GlassCard { VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) { Image(systemName: "globe").font(.title3).foregroundStyle(.secondary); Text(l10n.languageTitle).font(.headline); Spacer() }
                GlassEffectContainer(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(Language.allCases, id: \.self) { lang in
                            if draftLanguage == lang {
                                Button {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        draftLanguage = lang; l10n.language = lang
                                    }
                                } label: {
                                    Text(lang.displayName).font(.callout).fontWeight(.medium)
                                        .padding(.horizontal, 20).padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive(), in: Capsule())
                                .glassEffectID(lang.rawValue, in: langNS)
                            } else {
                                Button {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        draftLanguage = lang; l10n.language = lang
                                    }
                                } label: {
                                    Text(lang.displayName).font(.callout).fontWeight(.medium)
                                        .padding(.horizontal, 20).padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                .glassEffectID(lang.rawValue, in: langNS)
                            }
                        }
                    }
                }
                .padding(4)
                .background(
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(Color.primary.opacity(0.08), lineWidth: 0.5)
                        )
                )
                .frame(maxWidth: .infinity)
            }}
            GlassCard { VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) { Image(systemName: "circle.lefthalf.filled").font(.title3).foregroundStyle(.secondary); Text(l10n.appearanceTitle).font(.headline); Spacer() }
                GlassEffectContainer(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(Appearance.allCases, id: \.self) { appearance in
                            if draftAppearance == appearance {
                                Button {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        draftAppearance = appearance; storage.appearance = appearance
                                    }
                                } label: {
                                    Text(appearance.displayName).font(.callout).fontWeight(.medium)
                                        .padding(.horizontal, 20).padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive(), in: Capsule())
                                .glassEffectID(appearance.rawValue, in: appearanceNS)
                            } else {
                                Button {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        draftAppearance = appearance; storage.appearance = appearance
                                    }
                                } label: {
                                    Text(appearance.displayName).font(.callout).fontWeight(.medium)
                                        .padding(.horizontal, 20).padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                .glassEffectID(appearance.rawValue, in: appearanceNS)
                            }
                        }
                    }
                }
                .padding(4)
                .background(
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(Color.primary.opacity(0.08), lineWidth: 0.5)
                        )
                )
                .frame(maxWidth: .infinity)
            }}
            GlassCard { VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "power").font(.title3).foregroundStyle(.secondary)
                    Text(l10n.launchAtLogin).font(.headline)
                    Spacer()
                    Toggle(isOn: $draftLaunchAtLogin) {}.toggleStyle(.switch).labelsHidden()
                }
                Text(l10n.launchAtLoginDescription).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }}
            GlassCard { VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle").font(.title3).foregroundStyle(.secondary)
                    Text(l10n.showCompletedSection).font(.headline)
                    Spacer()
                    Toggle(isOn: $draftCompletedSection) {}.toggleStyle(.switch).labelsHidden()
                }
                Text(l10n.showCompletedSectionDescription).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }}
            Spacer()
            HStack {
                Spacer()
                Button(l10n.cancel) { closeWindow() }.buttonStyle(.bordered).controlSize(.regular)
                Button(l10n.save) { save() }.fontWeight(.semibold).buttonStyle(.borderedProminent).controlSize(.regular)
            }
        }
    }

    private var syncTabContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            GlassCard { VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "bell.fill").font(.title3).foregroundStyle(.secondary)
                    Text(l10n.systemReminders).font(.headline)
                    Spacer()
                    StatusPill(icon: remAccessIcon, text: remAccessText, color: remAccessColor).animation(.default, value: reminderAccessStatus)
                    Toggle(isOn: Binding(
                        get: { draftReminderSync },
                        set: { newValue in
                            draftReminderSync = newValue
                            if newValue, reminderAccessStatus == .notDetermined {
                                requestReminderAccess()
                            }
                        }
                    )) {}.toggleStyle(.switch).labelsHidden()
                }
                if !remAccessDesc.isEmpty { Text(remAccessDesc).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
            }}
            GlassCard { VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) { Image(systemName: "clock.arrow.circlepath").font(.title3).foregroundStyle(.secondary); Text(l10n.syncInterval).font(.headline) }
                Slider(value: $draftSyncIntervalIndex, in: 0...4, step: 1)
                Text(l10n.syncIntervalDescription(syncValues[Int(draftSyncIntervalIndex)])).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true).contentTransition(.opacity).animation(.default, value: draftSyncIntervalIndex)
            }}
            GlassCard { VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) { Image(systemName: "antenna.radiowaves.left.and.right").font(.title3).foregroundStyle(.secondary); Text(l10n.bearMonitorMethod).font(.headline); Spacer()
                    if draftMonitorMethod == .fileWatcher { StatusPill(icon: isAuthorized ? "checkmark" : "exclamationmark", text: isAuthorized ? l10n.authorized : l10n.notAuthorized, color: isAuthorized ? .green : .orange).animation(.default, value: isAuthorized) } }
                GlassEffectContainer(spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(BearMonitorMethod.allCases, id: \.self) { method in
                            if draftMonitorMethod == method {
                                Button {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        draftMonitorMethod = method
                                    }
                                } label: {
                                    Text(method.displayName).font(.callout).fontWeight(.medium)
                                        .padding(.horizontal, 20).padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive(), in: Capsule())
                                .glassEffectID(method.rawValue, in: monNS)
                            } else {
                                Button {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        draftMonitorMethod = method
                                    }
                                } label: {
                                    Text(method.displayName).font(.callout).fontWeight(.medium)
                                        .padding(.horizontal, 20).padding(.vertical, 8)
                                }
                                .buttonStyle(.plain)
                                .glassEffectID(method.rawValue, in: monNS)
                            }
                        }
                    }
                }
                .padding(4)
                .background(
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule(style: .continuous)
                                .stroke(Color.primary.opacity(0.08), lineWidth: 0.5)
                        )
                )
                .frame(maxWidth: .infinity)
                Text(draftMonitorMethod == .fileWatcher ? l10n.bearMonitorFileWatcherDesc : l10n.bearMonitorPollingDesc).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                if draftMonitorMethod == .fileWatcher, !isAuthorized { Button { requestBookmark() } label: {
                    HStack(spacing: 6) { Image(systemName: "lock.open.fill"); Text(l10n.authorizeAccess) }.font(.callout).fontWeight(.medium) }.buttonStyle(.bordered).controlSize(.regular) }
            }}
            .onChange(of: draftMonitorMethod) { _, newMethod in
                if newMethod == .fileWatcher, !isAuthorized {
                    requestBookmark()
                }
            }
            Spacer()
            HStack {
                Spacer()
                Button(l10n.cancel) { closeWindow() }.buttonStyle(.bordered).controlSize(.regular)
                Button(l10n.save) { save() }.fontWeight(.semibold).buttonStyle(.borderedProminent).controlSize(.regular)
            }
        }
    }

    private func save() {
        if draftReminderSync != storage.isReminderSyncEnabled { storage.isReminderSyncEnabled = draftReminderSync; if draftReminderSync { Task { _ = await ReminderService.shared.requestAccess() } } }
        let interval = syncValues[Int(draftSyncIntervalIndex)]; if interval != storage.syncInterval { storage.syncInterval = interval }
        if draftLaunchAtLogin != storage.isLaunchAtLoginEnabled { storage.isLaunchAtLoginEnabled = draftLaunchAtLogin; if draftLaunchAtLogin { try? SMAppService.mainApp.register() } else { try? SMAppService.mainApp.unregister() } }
        if draftCompletedSection != storage.isCompletedSectionVisible { storage.isCompletedSectionVisible = draftCompletedSection }
        if draftMonitorMethod != storage.bearMonitorMethod { storage.bearMonitorMethod = draftMonitorMethod }
        if draftAppearance != storage.appearance { storage.appearance = draftAppearance }
        closeWindow()
    }

    private func exportLogs() {
        let data = LogService.shared.collectLogData()
        guard !data.isEmpty else { exportStatus = l10n.exportLogFailed; return }
        let panel = NSSavePanel()
        let ts = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
        panel.nameFieldStringValue = "BearTodoMenuBar-\(ts).log"
        panel.allowedContentTypes = [.log, .plainText]
        panel.title = l10n.exportLogTitle
        panel.prompt = l10n.exportLogButton
        guard let win = NSApp.keyWindow ?? NSApp.mainWindow ?? NSApp.windows.first else { return }
        panel.beginSheetModal(for: win) { result in
            if result == .OK, let url = panel.url {
                do {
                    try data.write(to: url)
                    self.exportStatus = self.l10n.exportLogSuccess
                    LogService.shared.log("Logs exported to \(url.path)", level: .info)
                } catch {
                    self.exportStatus = self.l10n.exportLogFailed
                    LogService.shared.log("Export failed: \(error)", level: .error)
                }
            }
        }
    }

    private func resetApp() {
        KeychainStorage.shared.resetAll()
        LogService.shared.log("App reset — all settings cleared", level: .info)
        let alert = NSAlert()
        alert.messageText = l10n.resetSuccessTitle
        alert.informativeText = l10n.resetSuccessMessage
        alert.alertStyle = .informational
        alert.addButton(withTitle: l10n.quit)
        guard let win = NSApp.keyWindow ?? NSApp.mainWindow ?? NSApp.windows.first else { NSApp.terminate(nil); return }
        alert.beginSheetModal(for: win) { _ in NSApp.terminate(nil) }
    }

    private func closeWindow() { NSApp.keyWindow?.orderOut(nil) }

    private func requestReminderAccess() {
        Task {
            _ = await ReminderService.shared.requestAccess()
            await MainActor.run {
                reminderAccessStatus = EKEventStore.authorizationStatus(for: .reminder)
            }
        }
    }

    private func requestBookmark() {
        let panel = NSOpenPanel(); panel.canChooseFiles = false; panel.canChooseDirectories = true; panel.allowsMultipleSelection = false; panel.prompt = l10n.authorizePrompt; panel.message = l10n.authorizeMessage
        if let dbURL = MonitorService.findBearDatabasePath() { panel.directoryURL = dbURL.deletingLastPathComponent() }
        else { panel.directoryURL = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Group Containers") }
        guard let win = NSApp.keyWindow ?? NSApp.mainWindow ?? NSApp.windows.first else { return }
        guard win.attachedSheet == nil else { return }
        panel.beginSheetModal(for: win) { result in
            if result == .OK, let url = panel.url {
                if saveBookmark(url) { isAuthorized = true }
            }
        }
    }

    private func saveBookmark(_ url: URL) -> Bool {
        guard url.startAccessingSecurityScopedResource() else { return false }
        defer { url.stopAccessingSecurityScopedResource() }
        do { let data = try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil); UserDefaults.standard.set(data, forKey: "bear_database_bookmark"); return true }
        catch { LogService.shared.log("Bookmark save failed: \(error)", level: .error); return false }
    }

    private func checkForUpdates() {
        updateCheckState = .checking
        guard let url = URL(string: "https://api.github.com/repos/ECHOUniverse/BearTodoMenuBar/releases/latest") else { updateCheckState = .error("Invalid URL"); return }
        URLSession.shared.dataTask(with: URLRequest(url: url, timeoutInterval: 10)) { data, _, error in
            DispatchQueue.main.async {
                if error != nil { updateCheckState = .error(error?.localizedDescription ?? "Unknown"); return }
                guard let data, let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let tagName = json["tag_name"] as? String else { updateCheckState = .error("Parse failed"); return }
                let remote = tagName.hasPrefix("v") ? String(tagName.dropFirst()) : tagName
                let parts1 = remote.split(separator: ".").compactMap { Int($0) }; let parts2 = currentVersion.split(separator: ".").compactMap { Int($0) }
                let maxLen = max(parts1.count, parts2.count); var newer = false
                for i in 0..<maxLen { let a = i < parts1.count ? parts1[i] : 0; let b = i < parts2.count ? parts2[i] : 0; if a > b { newer = true; break }; if a < b { break } }
                updateCheckState = newer ? .updateAvailable(remote) : .upToDate
            }
        }.resume()
    }

    private var remAccessIcon: String {
        switch reminderAccessStatus {
        case .notDetermined: "exclamationmark"
        case .denied, .restricted: "xmark"
        case .fullAccess: "checkmark"
        default: "checkmark"
        }
    }
    private var remAccessColor: Color {
        switch reminderAccessStatus {
        case .notDetermined: .orange; case .denied, .restricted: .red; case .fullAccess: .green; default: .green
        }
    }
    private var remAccessText: String {
        switch reminderAccessStatus {
        case .notDetermined: l10n.reminderAccessPending; case .denied: l10n.reminderAccessDeniedText
        case .restricted: l10n.reminderAccessRestricted; case .fullAccess: l10n.reminderAccessAllowed; default: l10n.reminderAccessAllowed
        }
    }
    private var remAccessDesc: String {
        switch reminderAccessStatus {
        case .notDetermined: l10n.reminderAccessPendingDesc; case .denied: l10n.reminderAccessDeniedDesc
        case .restricted: l10n.reminderAccessRestrictedDesc; case .fullAccess: ""; default: ""
        }
    }

    private var aboutTabContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            GlassCard { VStack(spacing: 16) {
                if let img = NSApp.applicationIconImage { Image(nsImage: img).resizable().frame(width: 64, height: 64).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)) }
                Text(appName).font(.title2).fontWeight(.bold)
                VStack(spacing: 4) { HStack(spacing: 6) { Text(l10n.appVersion).foregroundStyle(.secondary); Text(currentVersion).fontWeight(.medium) }.font(.callout); Text("© 2025 ECHOUniverse").font(.caption).foregroundStyle(.secondary) }
            }.frame(maxWidth: .infinity).padding(.vertical, 8) }
            GlassCard { VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) { Image(systemName: "arrow.down.circle").font(.title3).foregroundStyle(.secondary); Text(l10n.checkForUpdates).font(.headline); Spacer() }
                switch updateCheckState {
                case .idle: Button { checkForUpdates() } label: { HStack(spacing: 6) { Image(systemName: "arrow.clockwise"); Text(l10n.checkForUpdates) }.font(.callout).fontWeight(.medium).frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent).controlSize(.regular)
                case .checking: HStack(spacing: 8) { ProgressView().scaleEffect(0.8); Text(l10n.checking).font(.callout).foregroundStyle(.secondary) }
                case .upToDate: HStack(spacing: 6) { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green); Text(l10n.upToDate).font(.callout).fontWeight(.medium).foregroundStyle(.green) }.padding(.vertical, 4)
                case .updateAvailable(let v): VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) { Image(systemName: "exclamationmark.circle.fill").foregroundStyle(.orange); Text(l10n.newVersionAvailable(v)).font(.callout).fontWeight(.medium).foregroundStyle(.orange) }
                    if let url = URL(string: "https://github.com/ECHOUniverse/BearTodoMenuBar/releases/latest") { Link(destination: url) { HStack(spacing: 6) { Image(systemName: "arrow.down.to.line"); Text(l10n.openDownloadPage) }.font(.callout).fontWeight(.medium).frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent).controlSize(.regular) }
                }
                case .error(let m): HStack(spacing: 6) { Image(systemName: "xmark.circle.fill").foregroundStyle(.red); Text(m).font(.callout).foregroundStyle(.secondary) }
                }
            }}
            GlassCard { VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) { Image(systemName: "square.and.arrow.up").font(.title3).foregroundStyle(.secondary); Text(l10n.exportLogTitle).font(.headline); Spacer()
                    if let status = exportStatus { Text(status).font(.caption).foregroundStyle(status == l10n.exportLogFailed ? .red : .green).transition(.opacity) } }
                Text(l10n.exportLogDescription).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Button { exportLogs() } label: { HStack(spacing: 6) { Image(systemName: "square.and.arrow.up"); Text(l10n.exportLogButton) }.font(.callout).fontWeight(.medium).frame(maxWidth: .infinity) }.buttonStyle(.bordered).controlSize(.regular)
            }}
            GlassCard { VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) { Image(systemName: "arrow.triangle.2.circlepath").font(.title3).foregroundStyle(.secondary); Text(l10n.resetTitle).font(.headline); Spacer() }
                Text(l10n.resetDescription).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                Button { showResetAlert = true } label: { Text(l10n.resetButton).font(.callout).fontWeight(.medium).frame(maxWidth: .infinity) }.buttonStyle(.bordered).tint(.red).controlSize(.regular)
                    .alert(l10n.resetConfirmTitle, isPresented: $showResetAlert) {
                        Button(l10n.resetConfirmOk, role: .destructive) { resetApp() }
                        Button(l10n.cancel, role: .cancel) {}
                    } message: { Text(l10n.resetConfirmMessage) }
            }}
            Spacer()
            HStack {
                if let url = URL(string: "https://github.com/ECHOUniverse/BearTodoMenuBar") {
                    Link(destination: url) { Image(systemName: "link.circle.fill").font(.system(size: 18)).foregroundStyle(.secondary) }.buttonStyle(.plain)
                }
                Spacer()
                Button(l10n.cancel) { closeWindow() }.buttonStyle(.bordered).controlSize(.regular)
            }
        }
    }
}


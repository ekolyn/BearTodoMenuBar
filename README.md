# Bear Todo Menu Bar

[<img src="https://img.shields.io/badge/Swift-6.2-orange.svg?style=flat-square">](#)
[<img src="https://img.shields.io/badge/macOS-26+-blue.svg?style=flat-square">](#)
[<img src="https://img.shields.io/github/license/ECHOUniverse/BearTodoMenuBar.svg?style=flat-square">](https://github.com/ECHOUniverse/BearTodoMenuBar/blob/main/LICENSE)
[<img src="https://img.shields.io/github/v/release/ECHOUniverse/BearTodoMenuBar.svg?style=flat-square">](https://github.com/ECHOUniverse/BearTodoMenuBar/releases)
[<img src="https://github.com/ECHOUniverse/BearTodoMenuBar/actions/workflows/build.yml/badge.svg?style=flat-square">](https://github.com/ECHOUniverse/BearTodoMenuBar/actions/workflows/build.yml)

A macOS menu bar utility that automatically reads unchecked todo items from your [Bear](https://bear.app/) notes and displays them in the menu bar. Click any todo to mark it complete in Bear — styled with Liquid Glass design language, with red circle indicators like system Reminders.

> [中文文档 (Chinese) →](README_CN.md)

## Features

- Pull all notes containing checkboxes (`- [ ]` and `- [x]`) from Bear
- Display pending and completed todos grouped by note in the menu bar
- **Mark todos complete/incomplete** — click a red/green circle to toggle `- [ ]` / `- [x]` directly in Bear
- **Bidirectional Reminders sync** — Bear todos automatically sync to a dedicated calendar in system Reminders, with conflict resolution based on last-modified timestamps
- **System Reminders display** — show uncompleted system reminders grouped by Today / Tomorrow / Scheduled / Overdue / Unscheduled
- **Click to open** — open the corresponding Bear note or Reminders.app item
- **Pause / Resume sync** — toggle to temporarily stop automatic refresh
- **Configurable sync interval** — set debounce delay from immediate to 7 seconds
- **Dual monitor mode** — switch between file watcher (real-time) and polling (compatibility) for Bear DB changes
- **Launch at login** — optionally start automatically on system login
- **i18n support** — English and Simplified Chinese, auto-detected from system locale with manual override
- **Unified logging** — OSLog + file export for diagnostics
- Liquid Glass design (macOS 27) with spring animations and staggered entrance effects

## Download & Installation

### Option 1: Homebrew (Recommended)

```bash
brew tap ECHOUniverse/bear-tap
brew install --cask bear-todo-menu-bar
```

To upgrade:

```bash
brew update && brew upgrade --cask bear-todo-menu-bar
```

### Option 2: Download from Release

Go to [Releases](https://github.com/ECHOUniverse/BearTodoMenuBar/releases) and download the latest `BearTodoMenuBar.dmg` or `BearTodoMenuBar.zip`. Open the DMG and drag the `.app` into `/Applications`, or unzip the zip and do the same.

### Option 3: Build from Source

```bash
git clone https://github.com/ECHOUniverse/BearTodoMenuBar.git
cd BearTodoMenuBar

# Build, install to /Applications, and launch
./scripts/run.sh

# Or: build and run from build directory (no install)
./scripts/run.sh -l

# Or: build only, no launch
./scripts/run.sh -b
```

## First-Time Setup

After launching the app for the first time, click the menu bar icon → **Settings...** and authorize database access to enable auto-refresh:

### Authorize Database Access

1. Click **Authorize Access** in the Settings window
2. In the file picker, select Bear's **Application Data** folder (usually `~/Library/Group Containers/9K3BFM6K6M.net.shinyfrog.bear/Application Data`)
3. Click **Authorize Access**

Optionally, enable **Reminders Sync** to automatically mirror todos in system Reminders. Once authorized, the app will monitor database changes in real time and automatically refresh the menu bar content.

## System Requirements

| Item | Requirement |
|------|-------------|
| OS | macOS 26+ |
| Swift | 6.2+ |
| Dependency | [Bear](https://bear.app/) |

## Project Structure

```
.
├── Package.swift
├── Sources/BearTodoMenuBar/
│   ├── App/
│   │   └── BearTodoMenuBarApp.swift     # @main, AppDelegate, settings window
│   ├── Models/
│   │   ├── Settings.swift               # Language, monitor method, tab enums
│   │   └── TodoItem.swift               # Data models
│   ├── Persistence/
│   │   └── KeychainStorage.swift        # Keychain-backed settings
│   ├── Services/
│   │   ├── BearService.swift            # bearcli wrapper
│   │   ├── L10n.swift                   # i18n (Chinese/English)
│   │   ├── LogService.swift             # Unified logging + file export
│   │   ├── MonitorService.swift         # File watcher + polling modes
│   │   ├── ReminderService.swift        # EventKit bidirectional sync
│   │   └── TodoParser.swift             # Checkbox syntax parser
│   ├── ViewModel/
│   │   └── MenuBarViewModel.swift       # Refresh & sync orchestration
│   └── Views/
│       ├── Design/
│       │   └── DesignComponents.swift   # Shared UI components
│       ├── MenuBar/
│       │   ├── BearTodoRow.swift        # Bear todo row
│       │   ├── MenuBarContent.swift     # Menu bar layout
│       │   └── ReminderRow.swift        # Reminder row
│       └── Settings/
│           └── SettingsView.swift       # Settings panel
├── scripts/                             # Build, run, install scripts
├── resources/                           # App icon
└── README.md
```

## Technical Notes

- Uses Bear's [bearcli](https://bear.app/) to fetch and edit note data
- Uses EventKit to sync Bear todos bidirectionally with a dedicated calendar in system Reminders, with conflict resolution based on last-modified timestamps
- Dual monitoring: `DispatchSourceFileSystemObject` (file watcher) and Timer-based polling for real-time Bear DB change detection
- Uses Security-Scoped Bookmark to persist database directory access permissions
- Unified logging via OSLog with file export to `~/Library/Logs/BearTodoMenuBar/`
- macOS 27 Liquid Glass design language with SwiftUI spring animations and staggered entrance effects
- Swift 6 language mode with full Sendable concurrency

## Issue Reporting

Encountered a problem? Please submit feedback via [GitHub Issues](https://github.com/ECHOUniverse/BearTodoMenuBar/issues) and provide as much of the following information as possible:

- macOS version
- Bear version
- App version number
- Steps to reproduce

## Contributing

Pull requests are welcome! Before submitting, please make sure:

1. The code compiles with `swift build`
2. You follow the existing code style (check with `swift-format`)
3. You update the README if the functionality changes

## License

[MIT](LICENSE)

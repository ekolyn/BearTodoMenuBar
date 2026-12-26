// SPDX-License-Identifier: LicenseRef-MITNC-1.1
// Rights-Reserved: TDM reserved under EU 2019/790 Art. 4(3), subject to LICENSE
import Foundation
import OSLog

enum LogLevel: String {
    case debug, info, warning, error, fault
}

final class LogService: @unchecked Sendable {
    static let shared = LogService()

    private let logger = Logger(subsystem: "com.beartodo.menubar", category: "general")
    private let queue = DispatchQueue(label: "com.beartodo.logservice", qos: .utility)
    private let maxFileSize: Int64 = 1_048_576
    private let logDir: URL
    private var activeLogURL: URL { logDir.appendingPathComponent("bear-todo.log") }
    private var fileHandle: FileHandle?

    private init() {
        let libDir = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first!
        logDir = libDir.appendingPathComponent("Logs/BearTodoMenuBar", isDirectory: true)
        queue.async { [weak self] in
            guard let self else { return }
            try? FileManager.default.createDirectory(at: self.logDir, withIntermediateDirectories: true)
            self.cleanupOldLogs()
            self.openActiveLog()
        }
    }

    private func openActiveLog() {
        if fileHandle != nil { try? fileHandle?.close() }
        let url = activeLogURL
        if !FileManager.default.fileExists(atPath: url.path) {
            FileManager.default.createFile(atPath: url.path, contents: nil)
        }
        fileHandle = try? FileHandle(forWritingTo: url)
        fileHandle?.seekToEndOfFile()
    }

    func log(_ message: String, level: LogLevel = .info, category: String = "general") {
        let logLine = "[\(formattedNow())] [\(level.rawValue.uppercased())] [\(category)] \(message)\n"

        switch level {
        case .debug: logger.debug("\(logLine, privacy: .public)")
        case .info: logger.info("\(logLine, privacy: .public)")
        case .warning: logger.warning("\(logLine, privacy: .public)")
        case .error: logger.error("\(logLine, privacy: .public)")
        case .fault: logger.fault("\(logLine, privacy: .public)")
        }

        queue.async { [weak self] in
            guard let self else { return }
            self.rotateIfNeeded()
            if let data = logLine.data(using: .utf8) {
                self.fileHandle?.write(data)
            }
        }
    }

    private func rotateIfNeeded() {
        guard let fh = fileHandle else { return }
        do {
            let offset = try fh.offset()
            if offset >= UInt64(maxFileSize) {
                try? fh.close()
                let ts = formattedTimestamp()
                let rotated = logDir.appendingPathComponent("bear-todo-\(ts).log")
                try? FileManager.default.moveItem(at: activeLogURL, to: rotated)
                FileManager.default.createFile(atPath: activeLogURL.path, contents: nil)
                fileHandle = try? FileHandle(forWritingTo: activeLogURL)
                fileHandle?.seekToEndOfFile()
            }
        } catch {
            fileHandle = nil
            openActiveLog()
        }
    }

    private func cleanupOldLogs() {
        guard let files = try? FileManager.default.contentsOfDirectory(at: logDir, includingPropertiesForKeys: [.contentModificationDateKey]) else { return }
        let cutoff = Date.now.addingTimeInterval(-86400)
        for url in files where url.pathExtension == "log" {
            guard let attrs = try? url.resourceValues(forKeys: [.contentModificationDateKey]),
                  let modDate = attrs.contentModificationDate,
                  modDate < cutoff else { continue }
            try? FileManager.default.removeItem(at: url)
        }
    }

    func collectLogData() -> Data {
        var result = Data()
        guard let files = try? FileManager.default.contentsOfDirectory(at: logDir, includingPropertiesForKeys: nil) else { return result }
        let logFiles = files.filter { $0.pathExtension == "log" }.sorted { $0.lastPathComponent > $1.lastPathComponent }
        for url in logFiles {
            if let data = try? Data(contentsOf: url) {
                result.append(data)
            }
        }
        return result
    }

    func logDirectoryURL() -> URL { logDir }

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        f.timeZone = TimeZone.current
        return f
    }()

    private func formattedNow() -> String {
        dateFormatter.string(from: Date())
    }

    private let fileDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd-HHmmss"
        f.timeZone = TimeZone.current
        return f
    }()

    private func formattedTimestamp() -> String {
        fileDateFormatter.string(from: Date())
    }
}

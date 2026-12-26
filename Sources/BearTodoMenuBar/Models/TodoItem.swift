// SPDX-License-Identifier: LicenseRef-MITNC-1.1
// Rights-Reserved: TDM reserved under EU 2019/790 Art. 4(3), subject to LICENSE
import Foundation

struct TodoLine: Sendable {
    let text: String
    let lineNumber: Int
    let isCompleted: Bool
}

struct TodoItem: Identifiable, Sendable {
    let id = UUID()
    let text: String
    let noteId: String
    let noteTitle: String
    let lineNumber: Int
    let isCompleted: Bool
}

struct NoteTodos: Identifiable, Sendable {
    let id: String
    let title: String
    let todos: [TodoItem]
    let modified: Date?
}

struct SyncResult: Sendable {
    let completedKeys: Set<String>
    let uncompletedKeys: Set<String>
}

enum ReminderDueCategory: String, CaseIterable, Sendable {
    case overdue, today, tomorrow, scheduled, unscheduled
}

struct SystemReminderItem: Identifiable, Sendable {
    let id: String
    let title: String
    let dueCategory: ReminderDueCategory
    let reminderIdentifier: String
    let dueDate: Date?
}

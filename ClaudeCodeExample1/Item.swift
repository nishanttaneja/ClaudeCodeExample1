//
//  Item.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import Foundation
import SwiftData

// MARK: - Priority

enum Priority: Int, Codable, CaseIterable {
    case low = 0
    case medium = 1
    case high = 2

    var label: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }

    var colorHex: String {
        switch self {
        case .low: return "#8E8E93"
        case .medium: return "#FF9500"
        case .high: return "#FF3B30"
        }
    }

    var systemImage: String {
        switch self {
        case .low: return "arrow.down"
        case .medium: return "minus"
        case .high: return "arrow.up"
        }
    }
}

// MARK: - TodoItem

@Model
final class TodoItem {
    var id: UUID
    var title: String
    var notes: String
    var isCompleted: Bool
    var priorityRaw: Int
    var dueDate: Date?
    var reminderDate: Date?
    var reminderNotificationID: String?
    var createdAt: Date
    var list: TodoList?
    @Relationship(deleteRule: .cascade, inverse: \SubTask.parent)
    var subtasks: [SubTask]

    var priority: Priority {
        get { Priority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    var completedSubtaskCount: Int {
        subtasks.filter(\.isCompleted).count
    }

    init(
        title: String,
        notes: String = "",
        priority: Priority = .medium,
        dueDate: Date? = nil,
        reminderDate: Date? = nil,
        list: TodoList? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.isCompleted = false
        self.priorityRaw = priority.rawValue
        self.dueDate = dueDate
        self.reminderDate = reminderDate
        self.reminderNotificationID = nil
        self.createdAt = Date()
        self.list = list
        self.subtasks = []
    }
}

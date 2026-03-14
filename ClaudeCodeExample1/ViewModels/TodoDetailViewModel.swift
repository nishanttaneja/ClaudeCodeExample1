//
//  TodoDetailViewModel.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI
import SwiftData

// MARK: - TodoDetailViewModel

@Observable
@MainActor
final class TodoDetailViewModel {

    let item: TodoItem

    // MARK: Draft fields (edited in the form)

    var draftTitle: String
    var draftNotes: String
    var draftPriority: Priority
    var draftDueDate: Date
    var draftReminderDate: Date
    var hasDueDate: Bool
    var hasReminder: Bool

    // MARK: Subtask form

    var newSubtaskTitle = ""

    // MARK: Init

    init(item: TodoItem) {
        self.item = item
        self.draftTitle = item.title
        self.draftNotes = item.notes
        self.draftPriority = item.priority
        self.draftDueDate = item.dueDate ?? Date()
        self.draftReminderDate = item.reminderDate ?? Date().addingTimeInterval(3600)
        self.hasDueDate = item.dueDate != nil
        self.hasReminder = item.reminderDate != nil
    }

    // MARK: Save

    func save(context: ModelContext) {
        let previousReminderDate = item.reminderDate
        item.title = draftTitle.trimmingCharacters(in: .whitespaces).isEmpty ? item.title : draftTitle.trimmingCharacters(in: .whitespaces)
        item.notes = draftNotes
        item.priority = draftPriority
        item.dueDate = hasDueDate ? draftDueDate : nil
        item.reminderDate = hasReminder ? draftReminderDate : nil

        let reminderChanged = previousReminderDate != item.reminderDate

        if reminderChanged {
            if let reminderDate = item.reminderDate, reminderDate > Date() {
                Task { await NotificationService.shared.scheduleReminder(for: item) }
            } else {
                Task { await NotificationService.shared.cancelReminderForItem(item) }
            }
        }
    }

    // MARK: Subtasks

    func addSubtask(context: ModelContext) {
        guard !newSubtaskTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let subtask = SubTask(title: newSubtaskTitle.trimmingCharacters(in: .whitespaces), parent: item)
        context.insert(subtask)
        item.subtasks.append(subtask)
        newSubtaskTitle = ""
    }

    func deleteSubtask(_ subtask: SubTask, context: ModelContext) {
        item.subtasks.removeAll { $0.id == subtask.id }
        context.delete(subtask)
    }

    func toggleSubtask(_ subtask: SubTask) {
        subtask.isCompleted.toggle()
    }
}

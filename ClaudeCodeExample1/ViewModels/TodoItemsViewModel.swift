//
//  TodoItemsViewModel.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI
import SwiftData

// MARK: - SortOption

enum SortOption: String, CaseIterable {
    case createdAt = "Date Created"
    case dueDate = "Due Date"
    case priority = "Priority"
    case title = "Title"
}

// MARK: - TodoItemsViewModel

@Observable
@MainActor
final class TodoItemsViewModel {

    let list: TodoList

    // MARK: Sheet / UI State

    var isAddingItem = false
    var showCompleted = true
    var sortOption: SortOption = .createdAt

    // MARK: Add-Item Form State

    var newItemTitle = ""
    var newItemNotes = ""
    var newItemPriority: Priority = .medium
    var newItemDueDate: Date? = nil
    var newItemReminderDate: Date? = nil
    var newItemHasDueDate = false
    var newItemHasReminder = false

    init(list: TodoList) {
        self.list = list
    }

    // MARK: Derived Items

    var displayedItems: [TodoItem] {
        var items = showCompleted ? list.items : list.items.filter { !$0.isCompleted }

        switch sortOption {
        case .createdAt:
            items.sort { $0.createdAt < $1.createdAt }
        case .dueDate:
            items.sort {
                guard let lhs = $0.dueDate else { return false }
                guard let rhs = $1.dueDate else { return true }
                return lhs < rhs
            }
        case .priority:
            items.sort { $0.priorityRaw > $1.priorityRaw }
        case .title:
            items.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }

        return items
    }

    // MARK: Mutations

    func addItem(context: ModelContext) {
        guard !newItemTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let item = TodoItem(
            title: newItemTitle.trimmingCharacters(in: .whitespaces),
            notes: newItemNotes,
            priority: newItemPriority,
            dueDate: newItemHasDueDate ? newItemDueDate : nil,
            reminderDate: newItemHasReminder ? newItemReminderDate : nil,
            list: list
        )
        context.insert(item)
        list.items.append(item)

        if let reminderDate = item.reminderDate, reminderDate > Date() {
            Task { await NotificationService.shared.scheduleReminder(for: item) }
        }

        resetAddItemForm()
    }

    func deleteItem(_ item: TodoItem, context: ModelContext) {
        Task { await NotificationService.shared.cancelReminderForItem(item) }
        context.delete(item)
    }

    func toggleComplete(_ item: TodoItem, context: ModelContext) {
        item.isCompleted.toggle()
        if item.isCompleted {
            Task { await NotificationService.shared.cancelReminderForItem(item) }
        }
    }

    // MARK: Private

    private func resetAddItemForm() {
        newItemTitle = ""
        newItemNotes = ""
        newItemPriority = .medium
        newItemDueDate = nil
        newItemReminderDate = nil
        newItemHasDueDate = false
        newItemHasReminder = false
        isAddingItem = false
    }
}

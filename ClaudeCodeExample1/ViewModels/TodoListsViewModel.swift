//
//  TodoListsViewModel.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI
import SwiftData

// MARK: - TodoListsViewModel

@Observable
@MainActor
final class TodoListsViewModel {

    // MARK: Sheet State

    var isAddingList = false
    var newListName = ""
    var newListColorHex = Color.listPalette[0]

    // MARK: Actions

    func addList(context: ModelContext) {
        guard !newListName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        let list = TodoList(name: newListName.trimmingCharacters(in: .whitespaces), colorHex: newListColorHex)
        context.insert(list)
        resetForm()
    }

    func deleteList(_ list: TodoList, context: ModelContext) {
        // Cancel all reminders for items in this list before deletion
        Task {
            for item in list.items {
                await NotificationService.shared.cancelReminderForItem(item)
            }
        }
        context.delete(list)
    }

    // MARK: Private

    private func resetForm() {
        newListName = ""
        newListColorHex = Color.listPalette[0]
        isAddingList = false
    }
}

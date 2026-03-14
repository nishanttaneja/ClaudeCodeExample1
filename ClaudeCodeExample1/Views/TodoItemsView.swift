//
//  TodoItemsView.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI
import SwiftData

// MARK: - TodoItemsView

struct TodoItemsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: TodoItemsViewModel

    init(list: TodoList) {
        _viewModel = State(initialValue: TodoItemsViewModel(list: list))
    }

    var body: some View {
        Group {
            if viewModel.displayedItems.isEmpty {
                emptyState
            } else {
                itemList
            }
        }
        .navigationTitle(viewModel.list.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar { toolbarContent }
        .sheet(isPresented: $viewModel.isAddingItem) {
            addItemSheet
        }
    }

    // MARK: - List

    private var itemList: some View {
        List {
            ForEach(viewModel.displayedItems) { item in
                NavigationLink(value: AppDestination.todoDetail(item)) {
                    TodoRowView(item: item) {
                        viewModel.toggleComplete(item, context: modelContext)
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        viewModel.deleteItem(item, context: modelContext)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                    Button {
                        viewModel.toggleComplete(item, context: modelContext)
                    } label: {
                        Label(
                            item.isCompleted ? "Reopen" : "Complete",
                            systemImage: item.isCompleted ? "arrow.uturn.backward" : "checkmark"
                        )
                    }
                    .tint(item.isCompleted ? .orange : .green)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Tasks", systemImage: "checklist")
        } description: {
            Text("Tap + to add your first task to \"\(viewModel.list.name)\".")
        } actions: {
            Button("Add Task") { viewModel.isAddingItem = true }
                .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button { viewModel.isAddingItem = true } label: {
                Image(systemName: "plus")
            }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Section("Show") {
                    Toggle("Completed Tasks", isOn: $viewModel.showCompleted)
                }
                Section("Sort by") {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Button {
                            viewModel.sortOption = option
                        } label: {
                            HStack {
                                Text(option.rawValue)
                                if viewModel.sortOption == option {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                }
            } label: {
                Image(systemName: "line.3.horizontal.decrease.circle")
            }
        }
    }

    // MARK: - Add Item Sheet

    private var addItemSheet: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    TextField("Title", text: $viewModel.newItemTitle)
                    TextField("Notes (optional)", text: $viewModel.newItemNotes, axis: .vertical)
                        .lineLimit(3, reservesSpace: false)
                }

                Section("Priority") {
                    Picker("Priority", selection: $viewModel.newItemPriority) {
                        ForEach(Priority.allCases, id: \.self) { p in
                            Label(p.label, systemImage: p.systemImage).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Due Date") {
                    Toggle("Set Due Date", isOn: $viewModel.newItemHasDueDate)
                    if viewModel.newItemHasDueDate {
                        DatePicker(
                            "Due Date",
                            selection: Binding(
                                get: { viewModel.newItemDueDate ?? Date() },
                                set: { viewModel.newItemDueDate = $0 }
                            ),
                            displayedComponents: [.date]
                        )
                    }
                }

                Section("Reminder") {
                    Toggle("Set Reminder", isOn: $viewModel.newItemHasReminder)
                    if viewModel.newItemHasReminder {
                        DatePicker(
                            "Remind me",
                            selection: Binding(
                                get: { viewModel.newItemReminderDate ?? Date().addingTimeInterval(3600) },
                                set: { viewModel.newItemReminderDate = $0 }
                            ),
                            in: Date()...,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                    }
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.isAddingItem = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        viewModel.addItem(context: modelContext)
                    }
                    .disabled(viewModel.newItemTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

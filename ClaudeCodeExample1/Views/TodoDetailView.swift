//
//  TodoDetailView.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI
import SwiftData

// MARK: - TodoDetailView

struct TodoDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: TodoDetailViewModel

    init(item: TodoItem) {
        _viewModel = State(initialValue: TodoDetailViewModel(item: item))
    }

    var body: some View {
        Form {
            // MARK: Task Info
            Section("Task") {
                TextField("Title", text: $viewModel.draftTitle)
                TextField("Notes", text: $viewModel.draftNotes, axis: .vertical)
                    .lineLimit(4, reservesSpace: false)
            }

            // MARK: Priority
            Section("Priority") {
                Picker("Priority", selection: $viewModel.draftPriority) {
                    ForEach(Priority.allCases, id: \.self) { p in
                        Label(p.label, systemImage: p.systemImage).tag(p)
                    }
                }
                .pickerStyle(.segmented)
            }

            // MARK: Due Date
            Section("Due Date") {
                Toggle("Set Due Date", isOn: $viewModel.hasDueDate)
                if viewModel.hasDueDate {
                    DatePicker(
                        "Due Date",
                        selection: $viewModel.draftDueDate,
                        displayedComponents: [.date]
                    )
                }
            }

            // MARK: Reminder
            Section("Reminder") {
                Toggle("Set Reminder", isOn: $viewModel.hasReminder)
                if viewModel.hasReminder {
                    DatePicker(
                        "Remind me",
                        selection: $viewModel.draftReminderDate,
                        in: Date()...,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }
            }

            // MARK: Subtasks
            Section {
                ForEach(viewModel.item.subtasks.sorted(by: { $0.createdAt < $1.createdAt })) { subtask in
                    subtaskRow(subtask)
                }
                .onDelete { indexSet in
                    let sorted = viewModel.item.subtasks.sorted(by: { $0.createdAt < $1.createdAt })
                    for index in indexSet {
                        viewModel.deleteSubtask(sorted[index], context: modelContext)
                    }
                }

                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(.blue)
                    TextField("Add subtask…", text: $viewModel.newSubtaskTitle)
                        .onSubmit {
                            viewModel.addSubtask(context: modelContext)
                        }
                }
            } header: {
                HStack {
                    Text("Subtasks")
                    Spacer()
                    if !viewModel.item.subtasks.isEmpty {
                        Text("\(viewModel.item.completedSubtaskCount)/\(viewModel.item.subtasks.count)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // MARK: Meta
            Section {
                LabeledContent("Created", value: viewModel.item.createdAt.formatted(date: .abbreviated, time: .shortened))
                if let list = viewModel.item.list {
                    LabeledContent("List", value: list.name)
                }
            }
            .foregroundStyle(.secondary)
            .font(.footnote)
        }
        .navigationTitle("Task Detail")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    viewModel.save(context: modelContext)
                    dismiss()
                }
                .fontWeight(.semibold)
            }
        }
    }

    // MARK: - Subtask Row

    private func subtaskRow(_ subtask: SubTask) -> some View {
        Button {
            viewModel.toggleSubtask(subtask)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(subtask.isCompleted ? .green : .secondary)
                    .contentTransition(.symbolEffect(.replace))
                Text(subtask.title)
                    .strikethrough(subtask.isCompleted, color: .secondary)
                    .foregroundStyle(subtask.isCompleted ? .secondary : .primary)
            }
        }
        .buttonStyle(.plain)
    }
}

//
//  TodoRowView.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI

// MARK: - TodoRowView

struct TodoRowView: View {
    let item: TodoItem
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Completion checkbox
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)
            .contentTransition(.symbolEffect(.replace))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.body)
                    .strikethrough(item.isCompleted, color: .secondary)
                    .foregroundStyle(item.isCompleted ? .secondary : .primary)

                HStack(spacing: 6) {
                    PriorityBadge(priority: item.priority)

                    if let dueDate = item.dueDate {
                        dueDateChip(dueDate)
                    }
                }

                if !item.subtasks.isEmpty {
                    subtaskProgress
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Subviews

    @ViewBuilder
    private func dueDateChip(_ date: Date) -> some View {
        let isPast = date < Date() && !item.isCompleted
        Label(date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
            .font(.caption2.weight(.medium))
            .foregroundStyle(isPast ? .red : .secondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(
                (isPast ? Color.red : Color.secondary).opacity(0.1),
                in: Capsule()
            )
    }

    private var subtaskProgress: some View {
        let total = item.subtasks.count
        let done = item.completedSubtaskCount
        return Label("\(done)/\(total) subtasks", systemImage: "checklist")
            .font(.caption2)
            .foregroundStyle(.secondary)
    }
}

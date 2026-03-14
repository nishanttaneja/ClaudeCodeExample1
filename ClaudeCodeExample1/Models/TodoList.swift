//
//  TodoList.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import Foundation
import SwiftData

// MARK: - TodoList

@Model
final class TodoList {
    var id: UUID
    var name: String
    var colorHex: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \TodoItem.list)
    var items: [TodoItem]

    var completedCount: Int {
        items.filter(\.isCompleted).count
    }

    var pendingCount: Int {
        items.filter { !$0.isCompleted }.count
    }

    init(name: String, colorHex: String = "#007AFF") {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
        self.createdAt = Date()
        self.items = []
    }
}

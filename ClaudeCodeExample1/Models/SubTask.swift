//
//  SubTask.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import Foundation
import SwiftData

// MARK: - SubTask

@Model
final class SubTask {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    var parent: TodoItem?

    init(title: String, parent: TodoItem? = nil) {
        self.id = UUID()
        self.title = title
        self.isCompleted = false
        self.createdAt = Date()
        self.parent = parent
    }
}

//
//  ClaudeCodeExample1App.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//
//  App entry point. Bootstraps the SwiftData ModelContainer for all
//  persistent models and requests local-notification permission on launch.
//

import SwiftUI
import SwiftData

@main
struct ClaudeCodeExample1App: App {

    // MARK: - SwiftData Container

    /// Shared ModelContainer registered with all three persistent models.
    /// Using a lazy `var` rather than a stored property ensures the container
    /// is created once and reused across the app lifecycle.
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            TodoList.self,
            TodoItem.self,
            SubTask.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            // A failed container is unrecoverable — crash loudly in debug, log in production.
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    // MARK: - Scene

    var body: some Scene {
        WindowGroup {
            ContentView()
                // Request notification permission as soon as the root view appears.
                // This is fire-and-forget; the result is handled inside NotificationService.
                .task {
                    await NotificationService.shared.requestPermission()
                }
        }
        .modelContainer(sharedModelContainer)
    }
}

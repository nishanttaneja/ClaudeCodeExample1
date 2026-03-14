//
//  ClaudeCodeExample1App.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI
import SwiftData

@main
struct ClaudeCodeExample1App: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}

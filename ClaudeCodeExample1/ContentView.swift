//
//  ContentView.swift
//  ClaudeCodeExample1
//
//  Created by Nishant Taneja on 14/03/26.
//

import SwiftUI
import SwiftData

// MARK: - AppDestination

enum AppDestination: Hashable {
    case todoItems(TodoList)
    case todoDetail(TodoItem)
}

// MARK: - ContentView (TodoListsView)

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TodoList.createdAt, order: .forward) private var lists: [TodoList]
    @State private var viewModel = TodoListsViewModel()
    @State private var navigationPath = NavigationPath()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {
                if lists.isEmpty {
                    emptyState
                } else {
                    listContent
                }
            }
            .navigationTitle("My Lists")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { toolbarContent }
            .navigationDestination(for: AppDestination.self) { destination in
                switch destination {
                case .todoItems(let list):
                    TodoItemsView(list: list)
                case .todoDetail(let item):
                    TodoDetailView(item: item)
                }
            }
            .sheet(isPresented: $viewModel.isAddingList) {
                addListSheet
            }
        }
    }

    // MARK: - List Content

    private var listContent: some View {
        List {
            ForEach(lists) { list in
                NavigationLink(value: AppDestination.todoItems(list)) {
                    TodoListRowView(list: list)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        viewModel.deleteList(list, context: modelContext)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Lists", systemImage: "tray")
        } description: {
            Text("Create a list to start organising your tasks.")
        } actions: {
            Button("Create List") { viewModel.isAddingList = true }
                .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button { viewModel.isAddingList = true } label: {
                Image(systemName: "plus")
            }
        }
    }

    // MARK: - Add List Sheet

    private var addListSheet: some View {
        NavigationStack {
            Form {
                Section("List Name") {
                    TextField("e.g. Work, Personal…", text: $viewModel.newListName)
                }
                Section("Color") {
                    colorPicker
                }
            }
            .navigationTitle("New List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.isAddingList = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        viewModel.addList(context: modelContext)
                    }
                    .disabled(viewModel.newListName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private var colorPicker: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 12) {
            ForEach(Color.listPalette, id: \.self) { hex in
                Circle()
                    .fill(Color(hex: hex))
                    .frame(width: 32, height: 32)
                    .overlay {
                        if viewModel.newListColorHex == hex {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .onTapGesture { viewModel.newListColorHex = hex }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - TodoListRowView

private struct TodoListRowView: View {
    let list: TodoList

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color(hex: list.colorHex).opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: "checklist")
                    .foregroundStyle(Color(hex: list.colorHex))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(list.name)
                    .font(.body.weight(.medium))
                if list.pendingCount > 0 {
                    Text("\(list.pendingCount) task\(list.pendingCount == 1 ? "" : "s") remaining")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if !list.items.isEmpty {
                    Text("All done!")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
            Spacer()
            if list.pendingCount > 0 {
                Text("\(list.pendingCount)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color(hex: list.colorHex), in: Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [TodoList.self, TodoItem.self, SubTask.self], inMemory: true)
}

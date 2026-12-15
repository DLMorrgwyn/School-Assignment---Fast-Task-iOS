//
//  TodoViewModel.swift
//  FastTask
//
//  Created by Participant on 2026-10-22.
//


import Foundation
import SwiftUI
import Observation

enum TodoFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case active = "Active"
    case done = "Done"

    var id: String { rawValue }
}

@Observable
@MainActor

final class TodoViewModel {
    // Cloud data
    var todos: [TodoDTO] = []
    var isLoading = false
    var errorMessage: String?

    // New-task inputs
    var newTitle = ""
    var newPriority: Priority = .low
    var hasDueDate = false
    var newDueDate = Date().addingTimeInterval(3600)
    var newReminderMinutes = -1

    // Editing
    var editingTodo: TodoDTO?
    var editedTitle = ""
    var editedPriority: Priority = .medium
    var editedHasDueDate = false
    var editedDueDate = Date().addingTimeInterval(3600)
    var editedReminderMinutes = -1
    var showEditSheet = false

    // List state
    var filter: TodoFilter = .active
    var searchText = ""

    var canAdd: Bool {
        !newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var visibleTodos: [TodoDTO] {
        todos.filter { todo in
            let matchesFilter: Bool
            switch filter {
            case .all: matchesFilter = true
            case .active: matchesFilter = !todo.isDone
            case .done: matchesFilter = todo.isDone
            }

            let matchesSearch = searchText.isEmpty ||
                todo.title.localizedCaseInsensitiveContains(searchText)

            return matchesFilter && matchesSearch
        }
    }

    var completedCount: Int {
        todos.filter(\.isDone).count
    }

    var progress: Double {
        guard !todos.isEmpty else { return 0 }
        return Double(completedCount) / Double(todos.count)
    }

    // Load from Azure
    func loadTodos() async {
        isLoading = true
        defer { isLoading = false }

        do {
            todos = try await TodoService.shared.fetchTodos()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    //cancel before adding a task
    func cancelNewTodo() {
        newTitle = ""
        newPriority = .low
        hasDueDate = false
        newDueDate = Date().addingTimeInterval(3600)
        newReminderMinutes = -1
    }
    

    // Add a task
    func addTodo() {
        let title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        let priority = newPriority.rawValue
        let reminder = hasDueDate ? newReminderMinutes : -1
        let dueDate = hasDueDate ? APIDate.string(newDueDate) : nil

        Task {
            do {
                let created = try await TodoService.shared.createTodo(
                    title: title,
                    priority: priority,
                    reminder: reminder,
                    dueDate: dueDate
                )

                todos.insert(created, at: 0)
                NotificationManager.shared.schedule(for: created)
                cancelNewTodo()
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    
    // Complete or reactivate a task
    func toggle(_ todo: TodoDTO) {
        Task {
            do {
                let updated = try await TodoService.shared.updateDoneStatus(
                    id: todo.id,
                    isDone: !todo.isDone
                )

                replace(updated)

                if updated.isDone {
                    NotificationManager.shared.cancel(for: updated)
                } else {
                    NotificationManager.shared.schedule(for: updated)
                }

                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // Delete a task
    func delete(_ todo: TodoDTO) {
        Task {
            do {
                try await TodoService.shared.deleteTodo(id: todo.id)
                NotificationManager.shared.cancel(for: todo)
                todos.removeAll { $0.id == todo.id }
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // Clear completed tasks
    func clearCompleted() {
        let completed = todos.filter(\.isDone)

        Task {
            do {
                for todo in completed {
                    try await TodoService.shared.deleteTodo(id: todo.id)
                    NotificationManager.shared.cancel(for: todo)
                    todos.removeAll { $0.id == todo.id }
                }
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
                await loadTodos()
            }
        }
    }

    // Open the edit sheet
    
    func startEditing(_ todo: TodoDTO) {
        // Do not allow completed tasks to be edited.
        guard !todo.isDone else { return }

        editingTodo = todo
        editedTitle = todo.title
        editedPriority = todo.priority
        editedHasDueDate = todo.due != nil
        editedDueDate = todo.due ?? Date().addingTimeInterval(3600)
        editedReminderMinutes = todo.reminder
        showEditSheet = true
    }


    func cancelEdit() {
        editingTodo = nil
        showEditSheet = false
    }

    // Save edits to Azure
    func saveEdit() {
        guard let original = editingTodo else { return }

        let title = editedTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        let dueDate = editedHasDueDate ? APIDate.string(editedDueDate) : nil
        
        let reminder = editedHasDueDate ? editedReminderMinutes : -1

        Task {
            do {
                let updated = try await TodoService.shared.editTodo(
                    id: original.id,
                    title: title,
                    priority: editedPriority.rawValue,
                    reminder: reminder,
                    dueDate: dueDate
                )

                replace(updated)
                NotificationManager.shared.cancel(for: original)
                NotificationManager.shared.schedule(for: updated)

                editingTodo = nil
                showEditSheet = false
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // Change priority from the context menu
    func setPriority(_ priority: Priority, for todo: TodoDTO) {
        Task {
            do {
                let updated = try await TodoService.shared.editTodo(
                    id: todo.id,
                    title: todo.title,
                    priority: priority.rawValue,
                    reminder: todo.reminder,
                    dueDate: todo.dueDate
                )
                replace(updated)
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func replace(_ updated: TodoDTO) {
        if let index = todos.firstIndex(where: { $0.id == updated.id }) {
            todos[index] = updated
        } else {
            todos.insert(updated, at: 0)
        }
    }
}

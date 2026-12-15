//
//  ContentView.swift
//  FastTask
//
//  Created by Participant on 2026-10-22.
//


import SwiftUI

struct ContentView: View {
    @Bindable var viewModel: TodoViewModel
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                if !viewModel.todos.isEmpty {
                    VStack(spacing: 8) {
                        HStack {
                            Text("\(viewModel.completedCount) of \(viewModel.todos.count) done")
                            .font(.subheadline.weight(.medium))
                            Spacer()
                        }
                        .padding(.leading, 16)
                        
                        ProgressView(value: viewModel.progress)
                            .tint(.blue)
                        
                        filterTabs
                            .padding(.horizontal)
                            .padding(.top, 8)
                            .background(.bar)
                    } // End of progress and filter header
                } // End of progress-header condition

                ZStack(alignment: .leading) {
                        List {
                            ForEach(viewModel.visibleTodos) { todo in     //radio buttons
                                HStack(spacing: 12) {
                                    Button {
                                        viewModel.toggle(todo)
                                    } label: {
                                        Image(systemName: todo.isDone
                                              ? "checkmark.circle.fill"
                                              : "circle")
                                        .foregroundStyle(
                                            todo.isDone ? .green : .secondary
                                        )
                                        .font(.title2)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(
                                        todo.isDone ? "Mark as not done" : "Mark as done"
                                    )
                                    
                                    VStack(alignment: .leading, spacing: 4) {      //priority flag
                                        HStack(spacing: 6) {
                                            if todo.priority != .low {
                                                Image(systemName: "flag.fill")
                                                    .font(.caption)
                                                    .foregroundStyle(todo.priority.color)
                                            }
                                            
                                            Text(todo.title)
                                                .strikethrough(todo.isDone)
                                                .foregroundStyle(
                                                    todo.isDone ? .secondary : .primary
                                                )
                                        }
                                        
                                        if let due = todo.due {
                                            Label(
                                                due.formatted(
                                                    date: .abbreviated,
                                                    time: .shortened
                                                ),
                                                systemImage: todo.isOverdue
                                                ? "exclamationmark.circle.fill"
                                                : "calendar"
                                            )
                                            
                                            .font(.caption)
                                            .foregroundStyle(
                                                todo.isOverdue ? .red : .secondary
                                            )
                                        }
                                    }
                                    
                                    Spacer(minLength: 0)
                                }
                                // End of HStack
                                
                                .padding(.vertical, 5)
                                .swipeActions(edge: .leading) {
                                    if !todo.isDone {
                                        Button {
                                            viewModel.startEditing(todo)
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        .tint(.blue)
                                    }
                                }
                                
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        viewModel.delete(todo)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .contextMenu {
                                    Menu("Priority") {            //edit priority
                                        ForEach(Priority.allCases) { priority in
                                            Button {
                                                viewModel.setPriority(priority, for: todo)
                                            } label: {
                                                Label(
                                                    priority.label,
                                                    systemImage: todo.priority == priority
                                                    ? "checkmark"
                                                    : "flag"
                                                )
                                            }
                                        }
                                    }
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(
                                    EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16)
                                )
                                .overlay(alignment: .bottom) {
                                    Rectangle()         //blue lines between tasks
                                        .fill(Color.blue.opacity(0.6))
                                        .frame(height: 1)
                                        .allowsHitTesting(false)
                                }
                            } // End of ForEach
                        } // End of List
                        
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        
                        Rectangle()            //red line down side of tasks
                            .fill(Color.red.opacity(0.75))
                            .frame(width: 1.5)
                            .offset(x: 45)
                            .allowsHitTesting(false)
                            .zIndex(-1)
                            .opacity(viewModel.isLoading ? 0 : 1)
                        
                        if viewModel.visibleTodos.isEmpty && !viewModel.isLoading {
                            ContentUnavailableView(
                                viewModel.todos.isEmpty ? "No todos yet" : "No matching tasks",
                                systemImage: "checklist",
                                description: Text(
                                    viewModel.todos.isEmpty
                                    ? "Add your first task below."
                                    : "Try another filter."))
                        }
                    } // End of ZStack
                } // End of main VStack
                
                    .overlay {
                        if viewModel.isLoading && viewModel.todos.isEmpty {
                            ProgressView("Loading tasks...")
                        }
                    }
                    .navigationTitle("Fast Task")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .principal) {
                            VStack(spacing: 1) {
                                Text("Fast Task")
                                    .font(.headline)
                                
                                Text("Swipe right to edit, swipe left to delete.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Menu {
                                Button(role: .destructive) {
                                    viewModel.clearCompleted()
                                } label: {
                                    Label("Clear Done", systemImage: "trash")
                                }
                                .disabled(viewModel.completedCount == 0)
                                
                                Button {
                                    Task { await viewModel.loadTodos() }
                                } label: {
                                    Label("Refresh tasks", systemImage: "arrow.clockwise")
                                }
                            } label: {
                                Image(systemName: "ellipsis.circle")
                            }
                        }
                    }
                    .safeAreaInset(edge: .bottom) {
                        VStack(spacing: 10) {
                            HStack {
                                Menu {
                                    Picker("Priority", selection: $viewModel.newPriority) {
                                        ForEach(Priority.allCases) { priority in
                                            Label {
                                                Text(priority.label)
                                            } icon: {
                                                Image(systemName: "flag.fill")
                                                    .foregroundStyle(priority.color, .primary, .secondary)
                                                    .tint(priority.color)
                                            }
                                            .tag(priority)
                                        }
                                    }
                                } label: {
                                    Label(
                                        viewModel.newPriority.label,
                                        systemImage: "flag.fill"
                                    )
                                    .foregroundStyle(viewModel.newPriority.color)
                                }
                                
                                Spacer()
                                
                                Toggle(isOn: $viewModel.hasDueDate) {
                                    Label("Due", systemImage: "calendar")
                                }
                                .toggleStyle(.button)
                            }
                            
                            if viewModel.hasDueDate {
                                DatePicker(
                                    "Due",
                                    selection: $viewModel.newDueDate,
                                    in: Date.now...,
                                    displayedComponents: [.date, .hourAndMinute]
                                )
                                .datePickerStyle(.compact)
                                
                                reminderPicker(
                                    selection: $viewModel.newReminderMinutes
                                )
                            }
                            
                            HStack {
                                TextField("New todo", text: $viewModel.newTitle)
                                    .textFieldStyle(.roundedBorder)
                                    .onSubmit { viewModel.addTodo() }
                                
                                Button("Cancel") {
                                    viewModel.cancelNewTodo()
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.gray)
                                
                                Button("Add") {
                                    viewModel.addTodo()
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.blue)
                                .disabled(!viewModel.canAdd)
                            }
                        }
                        .padding()
                        .background(.bar)
                    }
                    .sheet(isPresented: $viewModel.showEditSheet) {
                        NavigationStack {            //bottom edit menu
                            Form {
                                TextField("Task title", text: $viewModel.editedTitle)
                                Picker("Priority", selection: $viewModel.editedPriority) {
                                    ForEach(Priority.allCases) { priority in
                                        Label {
                                            Text(priority.label)
                                        } icon: {
                                            Image(systemName: "flag.fill")
                                                .foregroundStyle(priority.color, .primary, .secondary)
                                                .tint(priority.color)
                                        }
                                        .tag(priority)
                                    }
                                }
                                
                                Toggle(
                                    "Due Date",
                                    isOn: $viewModel.editedHasDueDate
                                )
                                
                                if viewModel.editedHasDueDate {
                                    DatePicker(
                                        "Due Date & Time",
                                        selection: $viewModel.editedDueDate,
                                        displayedComponents: [.date, .hourAndMinute]
                                    )
                                    
                                    reminderPicker(
                                        selection: $viewModel.editedReminderMinutes
                                    )
                                }
                            }
                            .navigationTitle("Edit Task")
                            .navigationBarTitleDisplayMode(.inline)
                            .toolbar {
                                ToolbarItem(placement: .cancellationAction) {
                                    Button("Cancel") {
                                        viewModel.cancelEdit()
                                    }
                                }
                                
                                ToolbarItem(placement: .confirmationAction) {
                                    Button("Save") {
                                        viewModel.saveEdit()
                                    }
                                    .disabled(
                                        viewModel.editedTitle
                                            .trimmingCharacters(
                                                in: .whitespacesAndNewlines
                                            )
                                            .isEmpty
                                    )
                                }
                            }
                        } //VStack ends
                    }
            } // End of NavigationStack
        } // End of body

        private var filterTabs: some View {
            TabDesign(filter: $viewModel.filter)
        }
    
        
    private func reminderPicker(
        selection: Binding<Int>
    ) -> some View {
        Picker("Remind me", selection: selection) {
            Text("No reminder").tag(-1)
            Text("At due time").tag(0)
            Text("1 minute before").tag(1)
            Text("5 minutes before").tag(5)
            Text("15 minutes before").tag(15)
            Text("30 minutes before").tag(30)
            Text("1 hour before").tag(60)
            Text("1 day before").tag(1440)
        }
    }
    
}
#Preview {
    ContentView(viewModel: TodoViewModel())
}

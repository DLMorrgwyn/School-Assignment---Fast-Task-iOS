//  FastTaskApp.swift
//  FastTask

import SwiftUI

@main
struct FastTaskApp: App {

    // The app and task list share one view model and one Azure request.
    @State private var viewModel = TodoViewModel()
    @State private var showWelcome = true
    @State private var loadingSucceeded = false
    @State private var openTaskListRequested = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView(viewModel: viewModel)

                if showWelcome {
                    WelcomeAnimation(
                        shouldDepart: true,
                        onDepartureFinished: {
                            showWelcome = false
                        }
                    )
                    .transition(.opacity)
                }
            }
            .task {
                _ = await NotificationManager.shared.requestPermission()
                await attemptInitialLoad()
            }
            // The alert belongs to the root so it appears above the welcome screen.
            .alert(
                "Task Error",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                if showWelcome {
                    Button("Open Task List") {
                        viewModel.errorMessage = nil
                        openTaskListRequested = true
                    }
                } else {
                    Button("OK") {
                        viewModel.errorMessage = nil
                    }
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private func attemptInitialLoad() async {
        await viewModel.loadTodos()
        if viewModel.errorMessage == nil {
            loadingSucceeded = true
        }
    }
}

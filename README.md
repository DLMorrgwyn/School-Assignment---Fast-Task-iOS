# Fast Task — School Assignment (iOS)

**SwiftUI · Azure Functions (Java) · Azure SQL · Team coursework, October–December 2026**

Fast Task is an iOS task manager developed as a team programming assignment. The SwiftUI frontend displays, creates, edits, completes, and deletes tasks, with priorities, due dates, reminder options, search, and status filters. The client communicates with a Java Azure Functions API backed by Azure SQL.

This repository contains the **SwiftUI frontend and its Xcode project**. The team Java backend is credited below but **is not included** in this public-facing package.

## Contributions and attribution

| Contributor | Contribution |
|---|---|
| **Mary Morrgwyn** | SwiftUI frontend, interface and task-management features; later configured Azure resources, updated the client networking/authentication configuration, independently built and deployed a reconstructed copy of the existing team backend, and performed manual integration testing with assistance. |
| **Siavjyothi Gunupati** | Original team Java / Azure Functions backend implementation. |
| **Jenny Chang** | Team project lead and compiler of the original project documentation. |

**Authorship distinction:** The Azure backend code originated with Siavjyothi; deployment and configuration of that backend does **not** constitute authorship of its Java implementation. The later Java reconstruction also involved assistance. This is a team school assignment, not a solo software project.

## Features

- Add, edit, mark complete, and delete tasks.
- All / Active / Done views, search, and completion progress.
- Priority levels (Low = 0, Medium = 1, High = 2).
- Due date and time with optional iOS local notifications (banner and sound).
- HTTP GET / POST / PUT / DELETE with `URLSession` and `async`/`await`.
- `Codable` request/response models and Azure SQL date parsing.
- Azure Functions key authentication for **private testing** through the `x-functions-key` header.

## Screenshots

| All tasks | Active tasks | Completed tasks |
|:---:|:---:|:---:|
| <img src="screenshots/01-explore-all.png" alt="All tasks view" width="235"> | <img src="screenshots/02-explore-active.png" alt="Active tasks view" width="235"> | <img src="screenshots/03-explore-done.png" alt="Done tasks view" width="235"> |
| Priority picker | Reminder picker | Edit form with due date |
| <img src="screenshots/04-priority-selection.png" alt="Priority picker" width="235"> | <img src="screenshots/05-reminder-options.png" alt="Reminder picker" width="235"> | <img src="screenshots/06-edit-with-due-date.png" alt="Task editor" width="235"> |

## Architecture

```text
SwiftUI View
    ├── TodoViewModel ── TodoService (URLSession / JSON)
    │                         │
    │                   Java Azure Functions API
    │                         │
    │                     Azure SQL (dbo.Todos)
    └── NotificationManager (local iOS notifications)
```

- `FastTask/Model/TodoDTO.swift` — transfer models, task priority, and date conversion.
- `FastTask/ViewModel/TodoViewModel.swift` — client-side task state and actions.
- `FastTask/Services/TodoService.swift` — API requests, authentication header, and response decoding.
- `FastTask/Services/NotificationManager.swift` — local alert scheduling.

## Local setup

1. Open `FastTask.xcodeproj` in Xcode on macOS. Select a compatible simulator or device. The archived Xcode project currently targets iOS 26.4; adjust your own deployment target only after confirming compatibility.
2. `TodoService.swift` contains the hostname and `/api/todos` path used for the school integration test. To use **your own authorized backend**, replace the base URL with its valid route.
3. In Xcode choose **Product → Scheme → Edit Scheme → Run → Arguments → Environment Variables**. Set `FASTTASK_API_KEY` to the authorized Azure Functions **default host key** (or another suitable function key). The committed shared scheme deliberately contains an **empty value**.
4. Run the application. The remote CRUD features require a working API and SQL database, and notification delivery requires iOS notification permission and a valid future reminder.
5. **Never commit a non-empty function key, SQL connection string, or other credentials.** Clear the shared scheme's key value before committing or sending project files. Avoid shipping function keys inside a publicly distributed client app: a protected end-user authentication design is necessary for production.

## Verification record — December 14–15, 2026

A separate Azure Function App (`rg-fasttask-api-test`) was deployed against Azure SQL. The developer tested the project manually in Xcode and independently checked backend responses:

| Check | Observed result |
|---|---|
| Backend GET / POST / PUT / DELETE | HTTP 200 / 201 / 200 / 204, with deletion verified by a subsequent GET |
| SwiftUI → Azure connectivity | Task list loaded after correcting an Xcode environment-variable name mismatch that initially caused HTTP 401 |
| Create, edit, complete, delete | Records and changes confirmed by independent Azure API GET requests |
| Priority persistence | Edited priority remained after relaunch |
| Due date | Stored in SQL and displayed in SwiftUI |
| Reminders | A properly configured local reminder produced both banner and sound; updated reminder selection also persisted in the API |
| Xcode diagnostics | Build succeeded; 93 warnings reduced to 0 after cleaning build artifacts and applying actor-isolation fixes; task list successfully reloaded afterward |

These are **manual integration observations**, not automated test-suite results. A full automated UI test suite, production authentication, broader edge-case coverage, and release readiness have not been established.

## Scope and credits

The separate **Fast Task Android redesign** is a different independent Kotlin/Jetpack Compose/Room project and is not included here. This repository is a school team assignment showcasing a SwiftUI client and a later personally configured Azure deployment of the team backend.

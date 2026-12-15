
//
//  NotificationManager.swift
//  FastTask
//
//  Created by Participant on 2026-10-22.
//

import Foundation
import UserNotifications

@MainActor
final class NotificationManager: NSObject {

    static let shared = NotificationManager()

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    // Request permission to show notifications.
    @discardableResult
    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()

        return (try? await center.requestAuthorization(
            options: [.alert, .sound, .badge]
        )) ?? false
    }

    // Schedule a notification for an Azure task.
    func schedule(for todo: TodoDTO) {
        // A task needs a due date and a reminder option.
        guard let due = todo.due,
              due > .now,
              !todo.isDone,
              let reminder = todo.reminderOption,
              reminder >= 0 else {
            return
        }

        let reminderDate = due.addingTimeInterval(
            -Double(reminder) * 60
        )

        guard reminderDate > .now else {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "Task due"
        content.body = todo.title
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminderDate
        )

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: todo.id,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print(
                    "Notification scheduling failed: \(error.localizedDescription)"
                )
            }
        }
    }

    // Cancel a task's pending notification.
    func cancel(for todo: TodoDTO) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: [todo.id]
            )
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {

     func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.banner, .sound, .list]
    }
}

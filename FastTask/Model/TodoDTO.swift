//
//  TodoDTO.swift
//  FastTaskimport
//
//  Created by Participant on 2026-10-27.
//


import Foundation

nonisolated struct TodoDTO: Codable, Identifiable {
    let id: String
    var title: String
    var isDone: Bool
    let createdAt: String
    var taskPriority: Int?
    var reminderOption: Int?
    var dueDate: String?

    var priority: Priority {
        Priority(rawValue: taskPriority ?? 0) ?? .low
    }

    var reminder: Int {
        reminderOption ?? -1
    }

    var due: Date? {
        dueDate.flatMap(APIDate.parse)
    }

    var created: Date? {
        APIDate.parse(createdAt)
    }

    var isOverdue: Bool {
        guard let due, !isDone else { return false }
        return due < .now
    }
}

nonisolated struct NewTodo: Codable {
    let title: String
    var taskPriority: Int?
    var reminderOption: Int?
    var dueDate: String?
}

nonisolated struct DoneUpdate: Codable {
    let isDone: Bool
}

nonisolated struct TodoEdit: Encodable {
    let title: String
    let taskPriority: Int
    let reminderOption: Int
    let dueDate: String?
}




nonisolated enum APIDate {

     static func parse(_ text: String) -> Date? {
        // Format 1: Standard ISO 8601 with fractional seconds.
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [
            .withInternetDateTime,
            .withFractionalSeconds
        ]

        if let date = fractional.date(from: text) {
            return date
        }
        // Format 2: Standard ISO 8601 without fractional seconds.
        let standard = ISO8601DateFormatter()

        if let date = standard.date(from: text) {
            return date
        }
        // Format 3: Azure SQL date with seven fractional digits.
        let formats = [
            "yyyy-MM-dd HH:mm:ss.SSSSSSS XXX",
            "yyyy-MM-dd HH:mm:ss.SSS XXX",
            "yyyy-MM-dd HH:mm:ss XXX"
        ]

        for format in formats {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(secondsFromGMT: 0)
            formatter.dateFormat = format

            if let date = formatter.date(from: text) {
                return date
            }
        }
        print("Could not parse Azure date: \(text)")
        return nil
    }
    static func string(_ date: Date) -> String {
        ISO8601DateFormatter().string(from: date)
    }
}





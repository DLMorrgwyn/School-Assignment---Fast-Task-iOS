//
//  TodoService.swift
//  FastTaskimport
//
//  Created by Participant on 2026-10-27.
//



import Foundation

enum ServiceError: LocalizedError {
    case invalidURL
    case badResponse(Int)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The Azure URL is invalid."
        case .badResponse(let status):
            return "Azure returned HTTP \(status)."
        case .decodingError:
            return "Unable to read the task data from Azure."
        }
    }
}

actor TodoService {
    static let shared = TodoService()

    private let baseURLString =
        "https://rg-fasttask-api-test-ffgzgmbwh2h7h3af.canadacentral-01.azurewebsites.net/api/todos"
    
    private let apiKey = ProcessInfo.processInfo.environment["FASTTASK_API_KEY"] ?? ""

    private var baseURL: URL? {        //address used by API
        URL(string: baseURLString)
    }

    private func send<T: Decodable>(
        _ request: URLRequest,
        as type: T.Type
    ) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {      //successful response
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw ServiceError.badResponse(status)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("JSON decoding error:", error)
            throw ServiceError.decodingError
        }
    }

    func fetchTodos() async throws -> [TodoDTO] {
        guard let url = baseURL else {
            throw ServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "x-functions-key")
      
        return try await send(request, as: [TodoDTO].self)
    }

    func createTodo(
        title: String,
        priority: Int,
        reminder: Int,
        dueDate: String?
    ) async throws -> TodoDTO {
        guard let url = baseURL else {
            throw ServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-functions-key")

        let payload = NewTodo(
            title: title,
            taskPriority: priority,
            reminderOption: reminder,
            dueDate: dueDate
        )
        request.httpBody = try JSONEncoder().encode(payload)

        return try await send(request, as: TodoDTO.self)
    }

    func editTodo(
        id: String,
        title: String,
        priority: Int,
        reminder: Int,
        dueDate: String?
    ) async throws -> TodoDTO {
        guard let url = baseURL?.appendingPathComponent(id) else {
            throw ServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-functions-key")

        let payload = TodoEdit(
            title: title,
            taskPriority: priority,
            reminderOption: reminder,
            dueDate: dueDate
        )
        request.httpBody = try JSONEncoder().encode(payload)

        return try await send(request, as: TodoDTO.self)
    }

    func updateDoneStatus(
        id: String,
        isDone: Bool
    ) async throws -> TodoDTO {
        guard let url = baseURL?.appendingPathComponent(id) else {
            throw ServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-functions-key")

        // This payload assumes the Java endpoint accepts an isDone field.
        request.httpBody = try JSONEncoder().encode(DoneUpdate(isDone: isDone))

        return try await send(request, as: TodoDTO.self)
    }

    func deleteTodo(id: String) async throws {
        guard let url = baseURL?.appendingPathComponent(id) else {
            throw ServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue(apiKey, forHTTPHeaderField: "x-functions-key")

        let (_, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw ServiceError.badResponse(status)
        }
    }
}

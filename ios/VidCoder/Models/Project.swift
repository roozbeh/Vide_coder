import Foundation

// MARK: - Project

struct Project: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var prompt: String
    var code: String
    var status: Status
    var createdAt: Date
    var updatedAt: Date
    var chat: [ChatMessage]

    enum Status: String, Codable {
        case generating
        case ready
        case error
    }

    init(
        id: UUID = UUID(),
        name: String,
        prompt: String,
        code: String = "",
        status: Status = .generating,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        chat: [ChatMessage] = []
    ) {
        self.id = id
        self.name = name
        self.prompt = prompt
        self.code = code
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.chat = chat
    }
}

// MARK: - ChatMessage

struct ChatMessage: Identifiable, Codable, Hashable {
    var id: UUID
    var role: Role
    var content: String
    var timestamp: Date

    enum Role: String, Codable {
        case user
        case assistant
    }

    init(id: UUID = UUID(), role: Role, content: String, timestamp: Date = Date()) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }
}

// MARK: - AppTemplate

struct AppTemplate: Identifiable {
    let id = UUID()
    let title: String
    let emoji: String
    let description: String
    let prompt: String
    let category: String
}

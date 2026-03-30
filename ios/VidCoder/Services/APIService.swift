import Foundation

// MARK: - APIService

final class APIService {
    static let shared = APIService()

    private let session = URLSession.shared
    private var baseURL: URL {
        // Reads from Config.plist; falls back to localhost for development
        let host = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String
            ?? "http://localhost:3000"
        return URL(string: host)!
    }

    private init() {}

    // MARK: - Generate App

    func generateApp(prompt: String) async throws -> String {
        let url = baseURL.appendingPathComponent("/api/generate")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 120

        let body = GenerateRequest(prompt: prompt)
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw APIError.httpError(statusCode)
        }

        let result = try JSONDecoder().decode(GenerateResponse.self, from: data)
        return result.code
    }

    // MARK: - Iterate on App

    func iterateApp(currentCode: String, message: String) async throws -> String {
        let url = baseURL.appendingPathComponent("/api/iterate")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 120

        let body = IterateRequest(currentCode: currentCode, message: message)
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw APIError.httpError((response as? HTTPURLResponse)?.statusCode ?? -1)
        }

        let result = try JSONDecoder().decode(GenerateResponse.self, from: data)
        return result.code
    }
}

// MARK: - Request / Response Models

private struct GenerateRequest: Encodable {
    let prompt: String
}

private struct IterateRequest: Encodable {
    let currentCode: String
    let message: String
}

private struct GenerateResponse: Decodable {
    let code: String
}

// MARK: - Errors

enum APIError: LocalizedError {
    case httpError(Int)
    case decodingFailed
    case networkUnavailable

    var errorDescription: String? {
        switch self {
        case .httpError(let code): return "Server error (HTTP \(code))"
        case .decodingFailed:     return "Could not read the server response"
        case .networkUnavailable: return "No network connection"
        }
    }
}

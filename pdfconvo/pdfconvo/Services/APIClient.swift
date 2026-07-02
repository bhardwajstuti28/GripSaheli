//
//  APIClient.swift
//  pdfconvo
//
//  Lightweight, protocol-oriented async/await HTTP client.
//  Both AIBackendService features (Mind Map + Panic Mode) route through here.
//

import Foundation

// MARK: - Errors

enum APIError: LocalizedError {
    case unauthorized
    case rateLimited
    case serverError(Int)
    case noContent
    case decoding(Error)
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .unauthorized:       return "Invalid API key. Update BackendConfig.apiKey."
        case .rateLimited:        return "Rate limit hit — please wait a moment and try again."
        case .serverError(let c): return "Server error \(c). Try again shortly."
        case .noContent:          return "The AI returned an empty response."
        case .decoding(let e):    return "Couldn't parse the AI response: \(e.localizedDescription)"
        case .network(let e):     return "Network error: \(e.localizedDescription)"
        }
    }
}

// MARK: - OpenAI message / response shapes

/// A single message in the OpenAI chat format.
struct ChatMessage: Encodable {
    let role: String    // "system" | "user"
    let content: String
}

/// The minimal subset of the OpenAI chat-completion response we use.
private struct ChatCompletion: Decodable {
    struct Choice: Decodable {
        struct Message: Decodable { let content: String? }
        let message: Message
    }
    let choices: [Choice]
}

/// Body we POST to /chat/completions.
private struct ChatRequest: Encodable {
    let model: String
    let messages: [ChatMessage]
    let max_tokens: Int
    /// Asks the model to return valid JSON (only works with supported models).
    let response_format: ResponseFormat

    struct ResponseFormat: Encodable { let type: String }
}

// MARK: - Client

enum APIClient {

    /// Send a structured chat request and decode the JSON content into `T`.
    static func chatCompletion<T: Decodable>(
        messages: [ChatMessage],
        maxTokens: Int,
        as type: T.Type
    ) async throws -> T {
        let endpoint = BackendConfig.baseURL.appendingPathComponent("chat/completions")

        let body = ChatRequest(
            model: BackendConfig.model,
            messages: messages,
            max_tokens: maxTokens,
            response_format: .init(type: "json_object")
        )

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("Bearer \(BackendConfig.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw APIError.network(error)
        }

        if let http = response as? HTTPURLResponse {
            switch http.statusCode {
            case 200...299: break
            case 401:       throw APIError.unauthorized
            case 429:       throw APIError.rateLimited
            default:        throw APIError.serverError(http.statusCode)
            }
        }

        let completion: ChatCompletion
        do {
            completion = try JSONDecoder().decode(ChatCompletion.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }

        guard let content = completion.choices.first?.message.content,
              !content.isEmpty,
              let contentData = content.data(using: .utf8) else {
            throw APIError.noContent
        }

        do {
            return try JSONDecoder().decode(T.self, from: contentData)
        } catch {
            throw APIError.decoding(error)
        }
    }
}

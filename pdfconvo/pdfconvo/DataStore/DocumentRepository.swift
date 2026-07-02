//
//  DocumentRepository.swift
//  pdfconvo
//
//  Data-access layer. The rest of the app talks to the `DocumentRepository`
//  protocol, never to a concrete data source. Today it's backed by in-memory
//  mock data; swapping in a real backend (network, SwiftData, files) later means
//  writing one new conformance and changing a single line in `LibraryStore`.
//

import Foundation

/// Abstract source of the user's study documents.
protocol DocumentRepository {
    /// Load all documents currently available to the user.
    func fetchDocuments() async throws -> [StudyDocument]

    /// Persist a newly added document.
    func add(_ document: StudyDocument) async throws

    /// Remove a document.
    func delete(_ document: StudyDocument) async throws

    /// Remove all documents (used when switching to a new exam).
    func clear() async throws
}

/// In-memory repository backed by `MockData`. Simulates async I/O so the UI's
/// loading states are exercised exactly as they would be against a real backend.
final class MockDocumentRepository: DocumentRepository {
    private var documents: [StudyDocument]

    init(seed: [StudyDocument] = []) {
        self.documents = seed
    }

    func fetchDocuments() async throws -> [StudyDocument] {
        try await Task.sleep(for: .milliseconds(600))   // simulate network/disk latency
        return documents
    }

    func add(_ document: StudyDocument) async throws {
        try await Task.sleep(for: .milliseconds(200))
        documents.insert(document, at: 0)
    }

    func delete(_ document: StudyDocument) async throws {
        try await Task.sleep(for: .milliseconds(200))
        documents.removeAll { $0.id == document.id }
    }

    func clear() async throws {
        try await Task.sleep(for: .milliseconds(200))
        documents.removeAll()
    }
}

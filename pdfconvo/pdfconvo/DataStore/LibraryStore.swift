//
//  LibraryStore.swift
//  pdfconvo
//
//  Home screen: the student's library of uploaded study material, plus the
//  entry point for uploading new documents.
//

import SwiftUI

@MainActor
@Observable
final class LibraryStore {
    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    private(set) var documents: [StudyDocument] = []
    private(set) var state: LoadState = .idle

    private let repository: DocumentRepository

    init(repository: DocumentRepository? = nil) {
        self.repository = repository ?? MockDocumentRepository()
    }

    /// Load (or reload) the library from the repository.
    func load() async {
        state = .loading
        do {
            documents = try await repository.fetchDocuments()
            state = .loaded
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    /// Add a document and reflect it immediately in the library.
    func add(_ document: StudyDocument) async {
        do {
            try await repository.add(document)
            documents.insert(document, at: 0)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    /// Delete a document and remove it from the library.
    func delete(_ document: StudyDocument) async {
        do {
            try await repository.delete(document)
            documents.removeAll { $0.id == document.id }
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    /// Remove all documents (used when switching to a new exam).
    func clear() async {
        do {
            try await repository.clear()
            documents.removeAll()
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}

#if DEBUG
extension LibraryStore {
    /// A store pre-populated with mock data for SwiftUI previews.
    static var preview: LibraryStore {
        let store = LibraryStore()
        store.documents = MockData.documents
        store.state = .loaded
        return store
    }
}
#endif

//
//  MindMapService.swift
//  pdfconvo
//
//  Observable service that fetches an AI-generated mind map for a document.
//  Falls back to the on-device heuristic generator if the network call fails,
//  so the feature always shows something useful even without internet.
//

import SwiftUI

@MainActor
@Observable
final class MindMapService {

    enum State: Equatable {
        case idle
        case loading
        case loaded(MindMap)
        case failed(String)

        static func == (lhs: State, rhs: State) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.loading, .loading): return true
            case (.loaded, .loaded): return true
            case (.failed(let a), .failed(let b)): return a == b
            default: return false
            }
        }
    }

    private(set) var state: State = .idle

    var mindMap: MindMap? {
        if case .loaded(let map) = state { return map }
        return nil
    }

    // MARK: - Load

    /// Fetch an AI mind map for `document`.
    /// Uses the backend if extracted text is available; otherwise falls back to
    /// the on-device heuristic so mock documents always work in previews.
    func load(for document: StudyDocument) async {
        guard state != .loading else { return }

        state = .loading

        // If there's no extracted text, fall back immediately — the AI can't
        // add value without source material.
        guard !document.extractedText.isEmpty else {
            state = .loaded(document.mindMap) // heuristic map already on the model
            return
        }

        do {
            let map = try await AIBackendService.generateMindMap(
                text: document.extractedText,
                title: document.title
            )
            state = .loaded(map)
        } catch {
            // Log in debug; fall back to on-device heuristic.
            #if DEBUG
            print("⚠️ MindMapService: AI call failed — \(error.localizedDescription)")
            #endif
            state = .loaded(document.mindMap)
        }
    }

    func retry(for document: StudyDocument) async {
        state = .idle
        await load(for: document)
    }
}

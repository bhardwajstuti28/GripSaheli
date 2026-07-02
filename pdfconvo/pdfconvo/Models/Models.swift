//
//  Models.swift
//  pdfconvo
//
//  Plain data models for VisualMind AI. These are intentionally backend-free:
//  the UI is driven entirely by mock data for now, and a real AI/service layer
//  can populate the same types later.
//

import SwiftUI

// MARK: - Document

enum DocumentKind: String, CaseIterable, Identifiable {
    case pdf = "PDF"
    case image = "Image"
    case notes = "Notes"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .pdf: "doc.fill"
        case .image: "photo.fill"
        case .notes: "note.text"
        }
    }

    var tint: Color {
        switch self {
        case .pdf: .red
        case .image: .teal
        case .notes: .orange
        }
    }
}

struct StudyDocument: Identifiable {
    let id = UUID()
    var title: String
    var subject: String
    var kind: DocumentKind
    var pageCount: Int
    var dateAdded: Date
    /// 0...1 — how much of the generated material the student has worked through.
    var progress: Double

    // Derived study material (mock-generated).
    var summary: Summary
    var explanation: Explanation
    var flashcards: [Flashcard]
    var quiz: [QuizQuestion]
    var revision: RevisionSheet
    var mindMap: MindMap

    // Imported source. Empty for the built-in sample documents; populated when
    // the user uploads a real PDF, image, or notes.
    var extractedText: String = ""
    var thumbnailData: Data? = nil
    var sourceURL: URL? = nil

    /// Whether there's an original source the user can open.
    var hasSource: Bool {
        sourceURL != nil || thumbnailData != nil || !extractedText.isEmpty
    }
}

// MARK: - Summarization

struct Summary {
    var overview: String
    var chapters: [ChapterSummary]
    var keyPoints: [String]
}

struct ChapterSummary: Identifiable {
    let id = UUID()
    var title: String
    var text: String
}

// MARK: - Simplified explanation

struct Explanation {
    var simple: String
    var realWorldExample: String
    var steps: [String]
}

// MARK: - Flashcards

struct Flashcard: Identifiable {
    let id = UUID()
    var front: String
    var back: String
}

// MARK: - Quiz

struct QuizQuestion: Identifiable {
    let id = UUID()
    var prompt: String
    var options: [String]
    var correctIndex: Int
    var explanation: String
}

// MARK: - Revision

struct RevisionSheet {
    var headline: String
    var mustKnow: [String]
    var formulas: [Formula]
}

struct Formula: Identifiable {
    let id = UUID()
    var name: String
    var expression: String
}

// MARK: - Visual learning (mind map)

struct MindMap {
    var central: String
    var branches: [MindMapBranch]
}

struct MindMapBranch: Identifiable {
    let id = UUID()
    var label: String
    var color: Color
    var children: [String]
}

// MARK: - AI Tutor chat

struct ChatMessage: Identifiable {
    let id = UUID()
    var isUser: Bool
    var text: String
    var date: Date = .now
}

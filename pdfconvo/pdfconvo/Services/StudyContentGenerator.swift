//
//  StudyContentGenerator.swift
//  pdfconvo
//
//  Turns raw extracted text into a `StudyDocument` full of study material.
//
//  This is a lightweight, on-device heuristic generator so imported documents
//  produce *real* (content-derived) summaries, flashcards, and quizzes today.
//  It's intentionally the single seam where a Claude-powered AI service can be
//  swapped in later: replace `generate(...)` with an async AI call returning the
//  same `StudyDocument` shape and nothing else in the app needs to change.
//

import SwiftUI

enum StudyContentGenerator {

    static func generate(
        title: String,
        subject: String,
        kind: DocumentKind,
        extracted: ExtractedDocument,
        sourceURL: URL?
    ) -> StudyDocument {
        let text = extracted.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let sentences = Self.sentences(from: text)
        let keywords = Self.keywords(from: text)

        return StudyDocument(
            title: title,
            subject: subject,
            kind: kind,
            pageCount: extracted.pageCount,
            dateAdded: .now,
            progress: 0,
            summary: makeSummary(sentences: sentences, keywords: keywords, hasText: !text.isEmpty),
            explanation: makeExplanation(sentences: sentences, hasText: !text.isEmpty),
            flashcards: makeFlashcards(sentences: sentences),
            quiz: makeQuiz(sentences: sentences, keywords: keywords),
            revision: makeRevision(sentences: sentences, text: text),
            mindMap: makeMindMap(title: title, keywords: keywords, sentences: sentences),
            extractedText: text,
            thumbnailData: extracted.thumbnailData,
            sourceURL: sourceURL
        )
    }

    // MARK: - Sections

    private static func makeSummary(sentences: [String], keywords: [String], hasText: Bool) -> Summary {
        guard hasText else {
            return Summary(
                overview: "We couldn't find selectable text in this file. You can still view the original, but summaries work best with text-based PDFs or clear photos.",
                chapters: [],
                keyPoints: []
            )
        }

        let overview = sentences.prefix(3).joined(separator: ". ")
        let chunks = sentences.chunked(into: max(1, sentences.count / 3)).prefix(3)
        let chapters = chunks.enumerated().map { index, group in
            ChapterSummary(
                title: "Section \(index + 1)",
                text: group.prefix(2).joined(separator: ". ") + "."
            )
        }
        let keyPoints = sentences.prefix(5).map { $0.truncated(to: 120) }
        return Summary(overview: overview.isEmpty ? "—" : overview + ".",
                       chapters: Array(chapters),
                       keyPoints: keyPoints)
    }

    private static func makeExplanation(sentences: [String], hasText: Bool) -> Explanation {
        guard hasText else {
            return Explanation(
                simple: "There's no readable text to explain yet.",
                realWorldExample: "Try uploading a text-based PDF or a clearer photo.",
                steps: []
            )
        }
        let simple = "In simple terms: " + (sentences.first?.truncated(to: 200) ?? "this document covers the key ideas below.")
        return Explanation(
            simple: simple,
            realWorldExample: "Tip: connect each point below to something you already know to remember it better.",
            steps: sentences.prefix(5).map { $0.truncated(to: 140) }
        )
    }

    private static func makeFlashcards(sentences: [String]) -> [Flashcard] {
        sentences.prefix(8).map { sentence in
            let words = sentence.split(separator: " ")
            let prompt = words.prefix(6).joined(separator: " ")
            return Flashcard(front: "Recall: \(prompt)…", back: sentence.truncated(to: 220))
        }
    }

    /// Cloze ("fill in the blank") questions built from real sentences.
    private static func makeQuiz(sentences: [String], keywords: [String]) -> [QuizQuestion] {
        let pool = keywords
        return sentences.prefix(12).compactMap { sentence -> QuizQuestion? in
            let candidates = sentence
                .split(separator: " ")
                .map { String($0.trimmingCharacters(in: .punctuationCharacters)) }
                .filter { $0.count >= 5 && $0.allSatisfy(\.isLetter) }
            guard let answer = candidates.max(by: { $0.count < $1.count }) else { return nil }

            var distractors = pool.filter { $0.lowercased() != answer.lowercased() }.shuffled().prefix(3).map { $0 }
            guard distractors.count == 3 else { return nil }
            distractors.append(answer)
            let options = distractors.shuffled()
            guard let correctIndex = options.firstIndex(of: answer) else { return nil }

            let blanked = sentence.replacingOccurrences(of: answer, with: "_____")
            return QuizQuestion(
                prompt: "Fill in the blank: \(blanked.truncated(to: 160))",
                options: options,
                correctIndex: correctIndex,
                explanation: "The missing word is \"\(answer)\"."
            )
        }
        .reduce(into: [QuizQuestion]()) { result, q in
            if result.count < 5 { result.append(q) }
        }
    }

    private static func makeRevision(sentences: [String], text: String) -> RevisionSheet {
        let formulas = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { $0.contains("=") && $0.count < 60 }
            .prefix(4)
            .map { Formula(name: "Formula", expression: $0) }

        return RevisionSheet(
            headline: sentences.first?.truncated(to: 120) ?? "Key points from your material",
            mustKnow: sentences.prefix(5).map { $0.truncated(to: 110) },
            formulas: Array(formulas)
        )
    }

    private static func makeMindMap(title: String, keywords: [String], sentences: [String]) -> MindMap {
        let palette: [Color] = [.blue, .purple, .orange, .teal, .pink]
        let terms = Array(keywords.prefix(5))
        let ideas = sentences.prefix(3).map { $0.truncated(to: 40) }

        var branches: [MindMapBranch] = []
        if !terms.isEmpty {
            branches.append(MindMapBranch(label: "Key Terms", color: palette[0], children: terms))
        }
        if !ideas.isEmpty {
            branches.append(MindMapBranch(label: "Main Ideas", color: palette[1], children: ideas))
        }
        if branches.isEmpty {
            branches = [MindMapBranch(label: "Overview", color: palette[0], children: ["No text found"])]
        }
        return MindMap(central: title.truncated(to: 24), branches: branches)
    }

    // MARK: - Text helpers

    private static func sentences(from text: String) -> [String] {
        text.replacingOccurrences(of: "\n", with: " ")
            .components(separatedBy: CharacterSet(charactersIn: ".!?"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { $0.count > 25 }
    }

    private static let stopWords: Set<String> = [
        "the", "and", "for", "that", "this", "with", "from", "they", "have", "their",
        "which", "while", "where", "there", "these", "those", "into", "than", "then",
        "such", "been", "were", "also", "about", "would", "could", "should", "between"
    ]

    /// Most frequent meaningful words, used as keywords/distractors.
    private static func keywords(from text: String) -> [String] {
        var counts: [String: Int] = [:]
        for raw in text.lowercased().split(whereSeparator: { !$0.isLetter }) {
            let word = String(raw)
            guard word.count >= 5, !stopWords.contains(word) else { continue }
            counts[word, default: 0] += 1
        }
        return counts.sorted { $0.value > $1.value }
            .prefix(8)
            .map { $0.key.capitalized }
    }
}

// MARK: - Small utilities

private extension String {
    func truncated(to limit: Int) -> String {
        count <= limit ? self : String(prefix(limit)).trimmingCharacters(in: .whitespaces) + "…"
    }
}

private extension Array {
    func chunked(into size: Int) -> [[Element]] {
        guard size > 0 else { return [self] }
        return stride(from: 0, to: count, by: size).map { Array(self[$0..<Swift.min($0 + size, count)]) }
    }
}

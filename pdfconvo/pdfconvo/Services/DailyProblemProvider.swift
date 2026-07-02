//
//  DailyProblemProvider.swift
//  pdfconvo
//
//  Picks the "Problem of the Day" from the user's *own* uploaded content, so
//  the daily challenge is always relevant to what they're studying. The choice
//  is deterministic per calendar day (everyone sees one stable problem per day).
//

import Foundation

struct DailyProblem {
    let documentTitle: String
    let question: QuizQuestion
}

enum DailyProblemProvider {
    /// The problem for a given day, drawn from all quiz questions across the
    /// user's documents. Returns `nil` if there's no quiz content yet.
    static func problem(for date: Date, from documents: [StudyDocument]) -> DailyProblem? {
        let pool: [(title: String, question: QuizQuestion)] = documents.flatMap { document in
            document.quiz.map { (document.title, $0) }
        }
        guard !pool.isEmpty else { return nil }

        let dayIndex = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        let picked = pool[dayIndex % pool.count]
        return DailyProblem(documentTitle: picked.title, question: picked.question)
    }
}

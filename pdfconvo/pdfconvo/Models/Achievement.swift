//
//  Achievement.swift
//  pdfconvo
//
//  Milestone "goals to reach" that unlock automatically as the user studies.
//  Each achievement measures itself against `AchievementStats` (numbers gathered
//  from the library + study-plan stores), so progress and unlock state are always
//  derived — there's nothing to mark complete by hand.
//

import Foundation

/// A snapshot of the user's activity, used to evaluate achievements.
struct AchievementStats {
    let documentCount: Int
    let flashcardCount: Int
    let longestStreak: Int
    let studyDayCount: Int
    let problemsSolved: Int
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let systemImage: String
    let target: Int
    /// Current value toward the target, given the user's stats.
    let value: (AchievementStats) -> Int

    func current(_ stats: AchievementStats) -> Int { min(value(stats), target) }
    func isUnlocked(_ stats: AchievementStats) -> Bool { value(stats) >= target }
    func fraction(_ stats: AchievementStats) -> Double {
        guard target > 0 else { return 1 }
        return min(1, Double(value(stats)) / Double(target))
    }

    static let all: [Achievement] = [
        Achievement(id: "first_upload", title: "First Steps",
                    detail: "Upload your first document", systemImage: "doc.badge.plus",
                    target: 1, value: { $0.documentCount }),
        Achievement(id: "library_5", title: "Building a Library",
                    detail: "Upload 5 documents", systemImage: "books.vertical.fill",
                    target: 5, value: { $0.documentCount }),
        Achievement(id: "first_day", title: "Getting Started",
                    detail: "Study for the first time", systemImage: "play.circle.fill",
                    target: 1, value: { $0.studyDayCount }),
        Achievement(id: "streak_7", title: "On Fire",
                    detail: "Reach a 7-day streak", systemImage: "flame.fill",
                    target: 7, value: { $0.longestStreak }),
        Achievement(id: "streak_30", title: "Unstoppable",
                    detail: "Reach a 30-day streak", systemImage: "bolt.fill",
                    target: 30, value: { $0.longestStreak }),
        Achievement(id: "problems_10", title: "Problem Solver",
                    detail: "Solve 10 daily problems", systemImage: "trophy.fill",
                    target: 10, value: { $0.problemsSolved }),
        Achievement(id: "cards_50", title: "Card Collector",
                    detail: "Build up 50 flashcards", systemImage: "rectangle.on.rectangle.angled",
                    target: 50, value: { $0.flashcardCount }),
        Achievement(id: "study_30", title: "Dedicated",
                    detail: "Study on 30 different days", systemImage: "calendar.badge.checkmark",
                    target: 30, value: { $0.studyDayCount })
    ]
}

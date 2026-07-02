//
//  PlanModels.swift
//  pdfconvo
//
//  Models for the study-plan / engagement features: the exam goal the user is
//  preparing for and their daily schedule. These are `Codable` so the plan and
//  streak survive app relaunches.
//

import SwiftUI

/// The exam / goal the user is currently preparing for.
struct ExamProfile: Codable, Equatable {
    var exam: String
    var targetDate: Date
    var dailyGoalMinutes: Int
    var createdAt: Date = .now
}

/// A single scheduled study slot in the user's daily plan.
struct StudyTask: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var title: String
    var time: Date
    var isDone: Bool = false
}

/// Built-in exam presets shown during setup (the user can also enter a custom one).
struct ExamPreset: Identifiable {
    let id = UUID()
    let name: String
    let systemImage: String
    /// Default topics seeded into the schedule when this exam is chosen.
    let starterTopics: [String]

    static let all: [ExamPreset] = [
        ExamPreset(name: "GATE", systemImage: "gearshape.2.fill",
                   starterTopics: ["Core subject revision", "Aptitude practice", "Previous year problems"]),
        ExamPreset(name: "UPSC", systemImage: "building.columns.fill",
                   starterTopics: ["Current affairs", "Optional subject", "Answer writing"]),
        ExamPreset(name: "NEET", systemImage: "cross.case.fill",
                   starterTopics: ["Biology revision", "Physics numericals", "Chemistry practice"]),
        ExamPreset(name: "JEE", systemImage: "function",
                   starterTopics: ["Maths problems", "Physics concepts", "Chemistry revision"]),
        ExamPreset(name: "CAT", systemImage: "chart.bar.fill",
                   starterTopics: ["Quant practice", "Verbal ability", "Logical reasoning"]),
        ExamPreset(name: "Custom", systemImage: "star.fill",
                   starterTopics: ["Study session"])
    ]
}

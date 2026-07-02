//
//  EngagementSection.swift
//  pdfconvo
//
//  Bundles the engagement cards (exam goal, study streak, problem of the day)
//  into one reusable block so Home, Library, and Profile stay consistent.
//

import SwiftUI

struct EngagementSection: View {
    @Environment(LibraryStore.self) private var library

    private var dailyProblem: DailyProblem? {
        DailyProblemProvider.problem(for: .now, from: library.documents)
    }

    var body: some View {
        VStack(spacing: 16) {
            ExamGoalCard()
            StreakCard()
            ProblemOfDayCard(problem: dailyProblem)
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            EngagementSection()
                .padding()
        }
        .environment(LibraryStore.preview)
        .environment(StudyPlanStore.preview)
    }
}

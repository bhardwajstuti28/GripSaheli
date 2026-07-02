//
//  ExamGoalCard.swift
//  pdfconvo
//
//  Reusable exam-goal card: shows a "set your goal" prompt when no exam is set,
//  or a countdown + link to the full study plan when one is. Used on Profile.
//

import SwiftUI

struct ExamGoalCard: View {
    @Environment(StudyPlanStore.self) private var plan

    var body: some View {
        if plan.profile == nil {
            VStack(alignment: .leading, spacing: 8) {
                Label("No exam goal set", systemImage: "target")
                    .font(.headline)
                Text("Your exam goal is chosen during onboarding.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
        } else {
            NavigationLink {
                PlanView()
            } label: {
                HStack(spacing: 16) {
                    VStack(spacing: 0) {
                        Text("\(max(plan.daysUntilExam ?? 0, 0))")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundStyle(.white)
                        Text("days left")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Divider().frame(height: 50).overlay(.white.opacity(0.4))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(plan.profile?.exam ?? "")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                        Text("Goal: \(plan.profile?.dailyGoalMinutes ?? 0) min/day")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.9))
                        Text("View study plan →")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    }
                    Spacer()
                }
                .padding(20)
                .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    NavigationStack {
        ExamGoalCard()
            .environment(StudyPlanStore.preview)
            .environment(LibraryStore.preview)
            .padding()
    }
}

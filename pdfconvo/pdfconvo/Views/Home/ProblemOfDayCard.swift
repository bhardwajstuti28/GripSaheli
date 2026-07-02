//
//  ProblemOfDayCard.swift
//  pdfconvo
//
//  The interactive "Problem of the Day" on the home dashboard. The question is
//  drawn from the user's own uploaded content; answering it records a study day
//  and keeps the streak alive.
//

import SwiftUI

struct ProblemOfDayCard: View {
    let problem: DailyProblem?

    @Environment(StudyPlanStore.self) private var plan
    @State private var selected: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Problem of the Day", systemImage: "trophy.fill")
                    .font(.headline)
                    .foregroundStyle(Theme.primary)
                Spacer()
                if plan.problemCompletedToday {
                    Text("Done ✓")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                }
            }

            if let problem {
                content(for: problem)
            } else {
                Text("Upload study material to unlock your daily problem. Each day you'll get a fresh question from your own notes.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .card()
    }

    @ViewBuilder
    private func content(for problem: DailyProblem) -> some View {
        Text("From: \(problem.documentTitle)")
            .font(.caption)
            .foregroundStyle(.secondary)

        Text(problem.question.prompt)
            .font(.subheadline.weight(.semibold))

        if plan.problemCompletedToday {
            // Already solved — show the answer and come-back message.
            Label("You solved today's problem. Come back tomorrow for a new one!",
                  systemImage: "checkmark.seal.fill")
                .font(.caption)
                .foregroundStyle(.green)
        } else {
            ForEach(problem.question.options.indices, id: \.self) { index in
                optionRow(problem: problem, index: index)
            }

            if let selected, selected == problem.question.correctIndex {
                Text(problem.question.explanation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
        }
    }

    private func optionRow(problem: DailyProblem, index: Int) -> some View {
        let isCorrect = index == problem.question.correctIndex
        let isChosen = index == selected
        let revealed = selected != nil

        return Button {
            guard selected == nil else { return }
            withAnimation { selected = index }
            if isCorrect {
                // Correct answer completes the daily problem and feeds the streak.
                plan.completeProblemOfDay()
            }
        } label: {
            HStack {
                Text(problem.question.options[index])
                    .font(.subheadline)
                    .multilineTextAlignment(.leading)
                Spacer()
                if revealed && isCorrect {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                } else if revealed && isChosen {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(background(revealed: revealed, isCorrect: isCorrect, isChosen: isChosen),
                        in: RoundedRectangle(cornerRadius: 12))
            .foregroundStyle(.primary)
        }
        .buttonStyle(.plain)
        .disabled(selected != nil)
    }

    private func background(revealed: Bool, isCorrect: Bool, isChosen: Bool) -> Color {
        guard revealed else { return Color(.tertiarySystemGroupedBackground) }
        if isCorrect { return .green.opacity(0.15) }
        if isChosen { return .red.opacity(0.15) }
        return Color(.tertiarySystemGroupedBackground)
    }
}

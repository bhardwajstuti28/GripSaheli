//
//  QuizView.swift
//  pdfconvo
//
//  Topic-wise MCQ quiz: one question at a time, instant feedback, and a
//  final score screen.
//

import SwiftUI

struct QuizView: View {
    let document: StudyDocument

    @State private var index = 0
    @State private var selected: Int? = nil
    @State private var correctCount = 0
    @State private var finished = false

    private var questions: [QuizQuestion] { document.quiz }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if questions.isEmpty {
                    ContentUnavailableView("No quiz available", systemImage: "checklist")
                } else if finished {
                    ResultCard(score: correctCount, total: questions.count) { restart() }
                } else {
                    questionBody
                }
            }
            .padding(.vertical)
        }
        .background(Theme.background)
    }

    private var questionBody: some View {
        let question = questions[index]
        return VStack(alignment: .leading, spacing: 16) {
            ProgressView(value: Double(index + 1), total: Double(questions.count))
                .tint(.green)
            Text("Question \(index + 1) of \(questions.count)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            Text(question.prompt)
                .font(.title3.bold())

            ForEach(question.options.indices, id: \.self) { i in
                OptionRow(
                    text: question.options[i],
                    state: optionState(for: i, correct: question.correctIndex)
                ) {
                    guard selected == nil else { return }
                    withAnimation { select(i, correct: question.correctIndex) }
                }
            }

            if let selected {
                FeedbackBox(isCorrect: selected == question.correctIndex,
                            explanation: question.explanation)
                Button(action: advance) {
                    Text(index == questions.count - 1 ? "See Results" : "Next Question")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 16))
                        .foregroundStyle(.white)
                }
                .padding(.top, 4)
            }
        }
        .card()
        .padding(.horizontal)
    }

    private func optionState(for i: Int, correct: Int) -> OptionRow.State {
        guard let selected else { return .idle }
        if i == correct { return .correct }
        if i == selected { return .wrong }
        return .dimmed
    }

    private func select(_ i: Int, correct: Int) {
        selected = i
        if i == correct { correctCount += 1 }
    }

    private func advance() {
        if index == questions.count - 1 {
            withAnimation { finished = true }
        } else {
            withAnimation {
                index += 1
                selected = nil
            }
        }
    }

    private func restart() {
        withAnimation {
            index = 0
            selected = nil
            correctCount = 0
            finished = false
        }
    }
}

private struct OptionRow: View {
    enum State { case idle, correct, wrong, dimmed }

    let text: String
    let state: State
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(text)
                    .font(.body)
                    .multilineTextAlignment(.leading)
                Spacer()
                if state == .correct {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                } else if state == .wrong {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(background, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(border, lineWidth: 1.5))
            .foregroundStyle(.primary)
            .opacity(state == .dimmed ? 0.5 : 1)
        }
        .buttonStyle(.plain)
    }

    private var background: Color {
        switch state {
        case .correct: .green.opacity(0.15)
        case .wrong: .red.opacity(0.15)
        default: Color(.tertiarySystemGroupedBackground)
        }
    }

    private var border: Color {
        switch state {
        case .correct: .green
        case .wrong: .red
        default: .clear
        }
    }
}

private struct FeedbackBox: View {
    let isCorrect: Bool
    let explanation: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: isCorrect ? "checkmark.seal.fill" : "info.circle.fill")
                .foregroundStyle(isCorrect ? .green : .orange)
            VStack(alignment: .leading, spacing: 4) {
                Text(isCorrect ? "Correct!" : "Not quite")
                    .font(.subheadline.bold())
                Text(explanation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((isCorrect ? Color.green : Color.orange).opacity(0.1),
                    in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct ResultCard: View {
    let score: Int
    let total: Int
    let onRetry: () -> Void

    private var percent: Int { total == 0 ? 0 : Int(Double(score) / Double(total) * 100) }

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle().stroke(Color.gray.opacity(0.2), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: CGFloat(score) / CGFloat(max(total, 1)))
                    .stroke(Theme.brandGradient, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack {
                    Text("\(percent)%").font(.largeTitle.bold())
                    Text("\(score)/\(total)").font(.caption).foregroundStyle(.secondary)
                }
            }
            .frame(width: 160, height: 160)

            Text(message)
                .font(.title3.bold())
            Text("Great work reviewing this topic. Try again to lock it in.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button(action: onRetry) {
                Label("Retake Quiz", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)
            }
        }
        .card(padding: 24)
        .padding(.horizontal)
    }

    private var message: String {
        switch percent {
        case 100: "Perfect score! 🎉"
        case 70...: "Well done! 👏"
        case 40...: "Good effort 💪"
        default: "Keep practising 📚"
        }
    }
}

#Preview {
    NavigationStack { QuizView(document: MockData.photosynthesis) }
}

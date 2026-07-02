//
//  ExplanationView.swift
//  pdfconvo
//
//  Simplified explanation: plain language, a real-world analogy, and a
//  step-by-step breakdown.
//

import SwiftUI

struct ExplanationView: View {
    let document: StudyDocument

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionCard(title: "In Plain Language", systemImage: "text.bubble.fill") {
                    Text(document.explanation.simple)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                SectionCard(title: "Real-World Example", systemImage: "globe") {
                    Text(document.explanation.realWorldExample)
                        .font(.body)
                        .italic()
                        .foregroundStyle(.secondary)
                }

                Text("Step by Step")
                    .font(.headline)
                    .padding(.horizontal)

                VStack(spacing: 0) {
                    ForEach(Array(document.explanation.steps.enumerated()), id: \.offset) { index, step in
                        StepRow(number: index + 1,
                                text: step,
                                isLast: index == document.explanation.steps.count - 1)
                    }
                }
                .card()
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .background(Theme.background)
    }
}

private struct StepRow: View {
    let number: Int
    let text: String
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                Text("\(number)")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Theme.brandGradient, in: Circle())
                if !isLast {
                    Rectangle()
                        .fill(Theme.primary.opacity(0.25))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.bottom, isLast ? 0 : 18)
            Spacer(minLength: 0)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    NavigationStack { ExplanationView(document: MockData.neuralNetworks) }
}

//
//  StreakCard.swift
//  pdfconvo
//
//  Reusable study-streak card (used on the Profile screen).
//

import SwiftUI

struct StreakCard: View {
    @Environment(StudyPlanStore.self) private var plan

    private let weekdaySymbols = Calendar.current.veryShortWeekdaySymbols

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Study Streak", systemImage: "flame.fill")
                    .font(.headline)
                    .foregroundStyle(.orange)
                Spacer()
                Text(plan.hasStudiedToday ? "Completed today ✓" : "Not yet today")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(plan.hasStudiedToday ? .green : .secondary)
            }

            HStack(spacing: 10) {
                ForEach(Array(plan.lastSevenDays().enumerated()), id: \.offset) { _, day in
                    VStack(spacing: 6) {
                        Image(systemName: day.studied ? "flame.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(day.studied ? .orange : Color.secondary.opacity(0.4))
                        Text(shortWeekday(day.date))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            Text("\(plan.currentStreak)-day streak — keep it going!")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .card()
    }

    private func shortWeekday(_ date: Date) -> String {
        let index = Calendar.current.component(.weekday, from: date) - 1
        return weekdaySymbols.indices.contains(index) ? weekdaySymbols[index] : ""
    }
}

#Preview {
    StreakCard()
        .environment(StudyPlanStore.preview)
        .padding()
        .background(Theme.background)
}

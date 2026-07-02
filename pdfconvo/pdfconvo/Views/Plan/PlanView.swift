//
//  PlanView.swift
//  pdfconvo
//
//  The full study plan: exam summary, daily-goal timer, an editable daily
//  schedule, and goal achievements. The exam goal itself is chosen during
//  onboarding only.
//

import SwiftUI

struct PlanView: View {
    @Environment(StudyPlanStore.self) private var plan
    @Environment(LibraryStore.self) private var library

    @State private var showingAddTask = false
    @State private var timerTaskTitle: String?
    @State private var showingTimer = false

    var body: some View {
        Group {
            if plan.profile == nil {
                noGoalState
            } else {
                planList
            }
        }
        .navigationTitle("Study Plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if plan.profile != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAddTask = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskSheet { title, time in
                plan.addTask(title: title, time: time)
            }
        }
        .sheet(isPresented: $showingTimer) {
            FocusTimerView(taskTitle: timerTaskTitle)
        }
    }

    // MARK: - States

    private var noGoalState: some View {
        VStack(spacing: 16) {
            Image(systemName: "target")
                .font(.system(size: 52))
                .foregroundStyle(Theme.primary)
            Text("No study goal set")
                .font(.headline)
            Text("Your exam goal is chosen during onboarding. Reinstall or reset onboarding to set one.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }

    private var planList: some View {
        List {
            Section {
                ExamSummaryRow()
            }

            Section {
                DailyGoalRow { startTimer(for: nil) }
            } header: {
                Text("Today's Goal")
            }

            Section {
                if plan.schedule.isEmpty {
                    Text("No sessions yet. Tap + to add one.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(plan.schedule) { task in
                        TaskRow(task: task,
                                onToggle: { plan.toggleTask(task) },
                                onStart: { startTimer(for: task.title) })
                    }
                    .onDelete { offsets in
                        offsets.map { plan.schedule[$0] }.forEach { plan.deleteTask($0) }
                    }
                }
            } header: {
                Text("Daily Schedule")
            } footer: {
                Text("\(plan.completedTaskCount) of \(plan.schedule.count) sessions done today · tap ▶ to start a timer")
            }

            Section {
                ForEach(Achievement.all) { achievement in
                    AchievementRow(achievement: achievement, stats: stats)
                }
            } header: {
                HStack {
                    Text("Goals")
                    Spacer()
                    Text("\(unlockedCount)/\(Achievement.all.count) reached")
                        .foregroundStyle(.secondary)
                }
            } footer: {
                Text("Badges unlock automatically as you study — no setup needed.")
            }
        }
    }

    private func startTimer(for title: String?) {
        timerTaskTitle = title
        showingTimer = true
    }

    // MARK: - Achievement stats

    private var stats: AchievementStats {
        AchievementStats(
            documentCount: library.documents.count,
            flashcardCount: library.documents.reduce(0) { $0 + $1.flashcards.count },
            longestStreak: plan.longestStreak,
            studyDayCount: plan.studyDates.count,
            problemsSolved: plan.problemsSolvedCount
        )
    }

    private var unlockedCount: Int {
        Achievement.all.filter { $0.isUnlocked(stats) }.count
    }
}

// MARK: - Achievement row

private struct AchievementRow: View {
    let achievement: Achievement
    let stats: AchievementStats

    private var unlocked: Bool { achievement.isUnlocked(stats) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(unlocked ? AnyShapeStyle(Theme.brandGradient)
                                   : AnyShapeStyle(Color.secondary.opacity(0.15)))
                    .frame(width: 44, height: 44)
                Image(systemName: achievement.systemImage)
                    .font(.headline)
                    .foregroundStyle(unlocked ? .white : .secondary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(achievement.detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !unlocked {
                    ProgressView(value: achievement.fraction(stats))
                        .tint(Theme.primary)
                    Text("\(achievement.current(stats)) / \(achievement.target)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if unlocked {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
            }
        }
        .padding(.vertical, 4)
        .opacity(unlocked ? 1 : 0.95)
    }
}

// MARK: - Rows

private struct ExamSummaryRow: View {
    @Environment(StudyPlanStore.self) private var plan

    var body: some View {
        HStack(spacing: 16) {
            VStack(spacing: 0) {
                Text("\(max(plan.daysUntilExam ?? 0, 0))")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(Theme.primary)
                Text("days left")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(plan.profile?.exam ?? "")
                    .font(.title3.bold())
                if let date = plan.profile?.targetDate {
                    Text(date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text("Goal: \(plan.profile?.dailyGoalMinutes ?? 0) min/day")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

private struct TaskRow: View {
    let task: StudyTask
    let onToggle: () -> Void
    let onStart: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isDone ? .green : Color.secondary.opacity(0.5))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 1) {
                Text(task.title)
                    .strikethrough(task.isDone)
                    .foregroundStyle(task.isDone ? .secondary : .primary)
                Text(task.time, style: .time)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()

            Button(action: onStart) {
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Theme.primary)
            }
            .buttonStyle(.plain)
        }
    }
}

/// Daily study-goal progress ring + a button to start a focus session.
private struct DailyGoalRow: View {
    @Environment(StudyPlanStore.self) private var plan
    let onStart: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.15), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: plan.dailyGoalProgress)
                    .stroke(Theme.brandGradient, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: plan.dailyGoalReached ? "checkmark" : "timer")
                    .font(.headline)
                    .foregroundStyle(plan.dailyGoalReached ? .green : Theme.primary)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 3) {
                Text("\(plan.minutesStudiedToday) / \(plan.dailyGoalMinutes) min")
                    .font(.headline)
                Text(plan.dailyGoalReached ? "Daily goal reached! 🎉" : "Studied today")
                    .font(.caption)
                    .foregroundStyle(plan.dailyGoalReached ? .green : .secondary)
            }

            Spacer()

            Button(action: onStart) {
                Label("Start", systemImage: "play.fill")
                    .font(.subheadline.bold())
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(Theme.brandGradient, in: Capsule())
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Add task

private struct AddTaskSheet: View {
    var onAdd: (_ title: String, _ time: Date) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var time = Date()

    var body: some View {
        NavigationStack {
            Form {
                TextField("Topic or task", text: $title)
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
            }
            .navigationTitle("Add Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        onAdd(title.trimmingCharacters(in: .whitespaces), time)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.height(220)])
    }
}

#Preview {
    NavigationStack {
        PlanView()
            .environment(StudyPlanStore.preview)
            .environment(LibraryStore.preview)
    }
}

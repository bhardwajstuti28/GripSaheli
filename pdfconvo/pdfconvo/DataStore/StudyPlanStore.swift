//
//  StudyPlanStore.swift
//  pdfconvo
//
//  Observable store for the engagement / planning features: the user's exam
//  goal, daily schedule, study streak, and "problem of the day" completion.
//  State is persisted to UserDefaults so streaks and plans survive relaunches.
//

import SwiftUI

@MainActor
@Observable
final class StudyPlanStore {

    private(set) var profile: ExamProfile?
    private(set) var schedule: [StudyTask] = []
    /// Days the user studied, as "yyyy-MM-dd" keys (drives the streak).
    private(set) var studyDates: Set<String> = []
    /// The day the Problem of the Day was last completed.
    private(set) var lastProblemDate: String?
    /// Total daily problems the user has solved (for achievements).
    private(set) var problemsSolvedCount: Int = 0
    /// Minutes studied today (via the focus timer); resets each day.
    private(set) var minutesStudiedToday: Int = 0
    /// Used to reset the daily checklist when a new day starts.
    private var lastActiveDay: String?

    private let defaultsKey = "studyPlanState_v1"

    init() {
        load()
        refreshForNewDay()
    }

    // MARK: - Streak

    var hasStudiedToday: Bool { studyDates.contains(Self.dayKey(.now)) }

    /// Consecutive days studied, counting today (or still alive if yesterday was studied).
    var currentStreak: Int {
        let calendar = Calendar.current
        var day = Date()
        if !studyDates.contains(Self.dayKey(day)) {
            // Today not done yet — the streak survives if yesterday was studied.
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var count = 0
        while studyDates.contains(Self.dayKey(day)) {
            count += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return count
    }

    /// Studied-state for the last 7 days (oldest → today), for the week strip.
    func lastSevenDays() -> [(date: Date, studied: Bool)] {
        let calendar = Calendar.current
        return (0..<7).reversed().compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: .now) else { return nil }
            return (date, studyDates.contains(Self.dayKey(date)))
        }
    }

    func recordStudyToday() {
        studyDates.insert(Self.dayKey(.now))
        save()
    }

    /// Longest run of consecutive study days ever achieved (for achievements).
    var longestStreak: Int {
        let calendar = Calendar.current
        let days = studyDates
            .compactMap { Self.dayFormatter.date(from: $0) }
            .map { calendar.startOfDay(for: $0) }
            .sorted()
        guard !days.isEmpty else { return 0 }

        var best = 1
        var run = 1
        for index in 1..<days.count {
            let expected = calendar.date(byAdding: .day, value: 1, to: days[index - 1])
            if let expected, calendar.isDate(expected, inSameDayAs: days[index]) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
        }
        return best
    }

    // MARK: - Problem of the day

    var problemCompletedToday: Bool { lastProblemDate == Self.dayKey(.now) }

    func completeProblemOfDay() {
        guard !problemCompletedToday else { return }
        problemsSolvedCount += 1
        lastProblemDate = Self.dayKey(.now)
        recordStudyToday()
    }

    // MARK: - Exam profile

    // MARK: - Daily goal / study timer

    var dailyGoalMinutes: Int { profile?.dailyGoalMinutes ?? 0 }

    var dailyGoalProgress: Double {
        guard dailyGoalMinutes > 0 else { return 0 }
        return min(1, Double(minutesStudiedToday) / Double(dailyGoalMinutes))
    }

    var dailyGoalReached: Bool {
        dailyGoalMinutes > 0 && minutesStudiedToday >= dailyGoalMinutes
    }

    /// Log minutes from a completed focus session toward today's goal.
    func logStudyMinutes(_ minutes: Int) {
        guard minutes > 0 else { return }
        minutesStudiedToday += minutes
        recordStudyToday()   // also persists
    }

    var daysUntilExam: Int? {
        guard let profile else { return nil }
        let calendar = Calendar.current
        let from = calendar.startOfDay(for: .now)
        let to = calendar.startOfDay(for: profile.targetDate)
        return calendar.dateComponents([.day], from: from, to: to).day
    }

    /// Create (or replace) the exam goal and seed a starter schedule.
    func setupProfile(exam: String, targetDate: Date, dailyGoalMinutes: Int, starterTopics: [String]) {
        profile = ExamProfile(exam: exam, targetDate: targetDate, dailyGoalMinutes: dailyGoalMinutes)
        if schedule.isEmpty {
            let calendar = Calendar.current
            schedule = starterTopics.enumerated().map { index, topic in
                let time = calendar.date(bySettingHour: 9 + index * 2, minute: 0, second: 0, of: .now) ?? .now
                return StudyTask(title: topic, time: time)
            }
        }
        save()
    }

    // MARK: - Schedule

    func addTask(title: String, time: Date) {
        schedule.append(StudyTask(title: title, time: time))
        schedule.sort { $0.time < $1.time }
        save()
    }

    func toggleTask(_ task: StudyTask) {
        guard let index = schedule.firstIndex(where: { $0.id == task.id }) else { return }
        schedule[index].isDone.toggle()
        if schedule[index].isDone { recordStudyToday() } else { save() }
    }

    func deleteTask(_ task: StudyTask) {
        schedule.removeAll { $0.id == task.id }
        save()
    }

    var completedTaskCount: Int { schedule.filter(\.isDone).count }

    // MARK: - Reset (switch exam / clear data)

    /// Clear the plan, schedule, and streak so the user can prepare for a new exam.
    func resetForNewExam() {
        profile = nil
        schedule = []
        studyDates = []
        lastProblemDate = nil
        problemsSolvedCount = 0
        minutesStudiedToday = 0
        save()
    }

    // MARK: - Daily rollover

    /// Reset the day's checklist when a new calendar day begins.
    private func refreshForNewDay() {
        let today = Self.dayKey(.now)
        guard lastActiveDay != today else { return }
        for index in schedule.indices { schedule[index].isDone = false }
        minutesStudiedToday = 0
        lastActiveDay = today
        save()
    }

    func refresh() { refreshForNewDay() }

    // MARK: - Persistence

    private struct PersistedState: Codable {
        var profile: ExamProfile?
        var schedule: [StudyTask]
        var studyDates: [String]
        var lastProblemDate: String?
        var lastActiveDay: String?
        var problemsSolvedCount: Int?
        var minutesStudiedToday: Int?
    }

    private func save() {
        let state = PersistedState(
            profile: profile,
            schedule: schedule,
            studyDates: Array(studyDates),
            lastProblemDate: lastProblemDate,
            lastActiveDay: lastActiveDay,
            problemsSolvedCount: problemsSolvedCount,
            minutesStudiedToday: minutesStudiedToday
        )
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: defaultsKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey),
              let state = try? JSONDecoder().decode(PersistedState.self, from: data) else { return }
        profile = state.profile
        schedule = state.schedule
        studyDates = Set(state.studyDates)
        lastProblemDate = state.lastProblemDate
        lastActiveDay = state.lastActiveDay
        problemsSolvedCount = state.problemsSolvedCount ?? 0
        minutesStudiedToday = state.minutesStudiedToday ?? 0
    }

    // MARK: - Helpers

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static func dayKey(_ date: Date) -> String { dayFormatter.string(from: date) }
}

#if DEBUG
extension StudyPlanStore {
    static var preview: StudyPlanStore {
        let store = StudyPlanStore()
        store.setupProfile(
            exam: "GATE",
            targetDate: Calendar.current.date(byAdding: .day, value: 120, to: .now) ?? .now,
            dailyGoalMinutes: 120,
            starterTopics: ExamPreset.all[0].starterTopics
        )
        // Seed a short streak.
        let calendar = Calendar.current
        for offset in 0..<3 {
            if let date = calendar.date(byAdding: .day, value: -offset, to: .now) {
                store.studyDates.insert(StudyPlanStore.dayKey(date))
            }
        }
        return store
    }
}
#endif

//
//  FocusTimerView.swift
//  pdfconvo
//
//  A focus-session timer for the user's daily study goal. Pick a session
//  length, start the timer, and the minutes studied are logged toward today's
//  goal (and keep the streak alive).
//

import SwiftUI
import Combine

struct FocusTimerView: View {
    /// Optional scheduled task this session is for (shown as the title).
    var taskTitle: String?

    @Environment(StudyPlanStore.self) private var plan
    @Environment(\.dismiss) private var dismiss

    @State private var targetMinutes = 25
    @State private var elapsed = 0          // seconds
    @State private var isRunning = false
    @State private var logged = false

    private let presets = [15, 25, 45, 60]
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var totalSeconds: Int { targetMinutes * 60 }
    private var progress: Double { totalSeconds == 0 ? 0 : min(1, Double(elapsed) / Double(totalSeconds)) }
    private var elapsedMinutes: Int { elapsed / 60 }
    private var isComplete: Bool { elapsed >= totalSeconds }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Text(taskTitle ?? "Focus Session")
                    .font(.headline)
                    .multilineTextAlignment(.center)

                // Session length picker (locked once a session is underway).
                Picker("Length", selection: $targetMinutes) {
                    ForEach(presets, id: \.self) { Text("\($0)m").tag($0) }
                }
                .pickerStyle(.segmented)
                .disabled(isRunning || elapsed > 0)
                .padding(.horizontal)

                timerRing

                if plan.dailyGoalMinutes > 0 {
                    Text("Today: \(plan.minutesStudiedToday) / \(plan.dailyGoalMinutes) min")
                        .font(.subheadline)
                        .foregroundStyle(plan.dailyGoalReached ? .green : .secondary)
                }

                controls

                Spacer()
            }
            .padding()
            .navigationTitle("Study Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        logSession()
                        dismiss()
                    }
                }
            }
            .onReceive(ticker) { _ in tick() }
        }
    }

    // MARK: - Ring

    private var timerRing: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.15), lineWidth: 14)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Theme.brandGradient, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.25), value: progress)
            VStack(spacing: 4) {
                Text(timeString)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .monospacedDigit()
                Text(isComplete ? "Session complete 🎉" : (isRunning ? "Focusing…" : "Ready"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 240, height: 240)
        .padding(.vertical, 8)
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: 16) {
            if elapsed > 0 {
                Button {
                    withAnimation { elapsed = 0; isRunning = false; logged = false }
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }

            Button {
                if isComplete {
                    logSession(); dismiss()
                } else {
                    isRunning.toggle()
                }
            } label: {
                Label(primaryLabel, systemImage: primaryIcon)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
        }

        .overlay(alignment: .bottom) {
            if elapsed > 0 && !isComplete {
                Button("End & Log \(elapsedMinutes) min") {
                    logSession(); dismiss()
                }
                .font(.subheadline.weight(.medium))
                .padding(.top, 60)
            }
        }
    }

    private var primaryLabel: String {
        if isComplete { return "Done" }
        if isRunning { return "Pause" }
        return elapsed > 0 ? "Resume" : "Start"
    }

    private var primaryIcon: String {
        if isComplete { return "checkmark" }
        return isRunning ? "pause.fill" : "play.fill"
    }

    // MARK: - Logic

    private func tick() {
        guard isRunning, elapsed < totalSeconds else { return }
        elapsed += 1
        if elapsed >= totalSeconds {
            isRunning = false
            logSession()   // auto-log on completion
        }
    }

    private func logSession() {
        guard !logged, elapsedMinutes > 0 else { return }
        plan.logStudyMinutes(elapsedMinutes)
        logged = true
    }

    private var timeString: String {
        let remaining = max(0, totalSeconds - elapsed)
        return String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }
}

#Preview {
    FocusTimerView(taskTitle: "Core subject revision")
        .environment(StudyPlanStore.preview)
}

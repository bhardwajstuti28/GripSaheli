//
//  OnboardingView.swift
//  pdfconvo
//
//  First-launch onboarding: a short paged walkthrough of what VisualMind AI
//  does, ending in a "Get Started" call to action.
//

import SwiftUI

/// One slide of the onboarding flow.
struct OnboardingPage: Identifiable {
    let id = UUID()
    let systemImage: String
    let title: String
    let subtitle: String
    let colors: [Color]

    static let all: [OnboardingPage] = [
        OnboardingPage(
            systemImage: "brain.head.profile",
            title: "Welcome to VisualMind AI",
            subtitle: "Turn any study material into an interactive learning experience — understand faster and remember longer.",
            colors: [Theme.primary, Theme.secondary]
        ),
        OnboardingPage(
            systemImage: "doc.badge.arrow.up.fill",
            title: "Upload Anything",
            subtitle: "PDFs, textbook photos, lecture slides, or your own notes. Just add your material and let the AI read it.",
            colors: [.blue, .cyan]
        ),
        OnboardingPage(
            systemImage: "sparkles",
            title: "Instant Study Tools",
            subtitle: "Get summaries, simple explanations, flashcards, and quizzes generated automatically from your content.",
            colors: [.purple, .indigo]
        ),
        OnboardingPage(
            systemImage: "point.3.connected.trianglepath.dotted",
            title: "Learn Visually",
            subtitle: "See concepts as mind maps and chat with your AI tutor whenever you're stuck. Studying made simple.",
            colors: [.teal, .green]
        )
    ]
}

struct OnboardingView: View {
    /// Called when the user finishes or skips onboarding.
    var onFinish: () -> Void

    @State private var selection = 0
    @State private var showingPreferences = false

    private let pages = OnboardingPage.all

    private var isLastPage: Bool { selection == pages.count - 1 }

    var body: some View {
        Group {
            if showingPreferences {
                OnboardingPreferences(onFinish: onFinish)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                slides
                    .transition(.opacity)
            }
        }
        .background(Theme.background)
    }

    private var slides: some View {
        VStack(spacing: 0) {
            // Skip
            HStack {
                Spacer()
                Button("Skip", action: onFinish)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .opacity(isLastPage ? 0 : 1)
            }
            .padding(.horizontal)
            .padding(.top, 8)

            // Paged slides
            TabView(selection: $selection) {
                ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                    OnboardingSlide(page: page)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: selection)

            // Page indicator
            HStack(spacing: 8) {
                ForEach(pages.indices, id: \.self) { index in
                    Capsule()
                        .fill(index == selection ? Theme.primary : Color.secondary.opacity(0.3))
                        .frame(width: index == selection ? 22 : 8, height: 8)
                        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: selection)
                }
            }
            .padding(.bottom, 24)

            // Primary action
            Button(action: advance) {
                Text(isLastPage ? "Get Started" : "Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal)
            .padding(.bottom, 16)
        }
    }

    private func advance() {
        if isLastPage {
            withAnimation { showingPreferences = true }
        } else {
            withAnimation { selection += 1 }
        }
    }
}

// MARK: - Preferences step

/// Final onboarding step: pick the exam goal and daily study target so the app
/// is personalized from first launch. Writes straight into `StudyPlanStore`.
private struct OnboardingPreferences: View {
    var onFinish: () -> Void

    @Environment(StudyPlanStore.self) private var plan

    @State private var selectedPreset: ExamPreset?
    @State private var dailyGoal = 60

    private let goalOptions = [30, 60, 120, 180]
    private var examChoices: [ExamPreset] { ExamPreset.all.filter { $0.name != "Custom" } }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Personalize your plan")
                            .font(.title.bold())
                        Text("Tell us what you're preparing for. You can change this anytime.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("I'm preparing for")
                            .font(.headline)
                        let columns = [GridItem(.adaptive(minimum: 100), spacing: 10)]
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(examChoices) { preset in
                                ExamChoiceChip(preset: preset, isSelected: preset.id == selectedPreset?.id) {
                                    withAnimation { selectedPreset = (selectedPreset?.id == preset.id) ? nil : preset }
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Daily study goal")
                            .font(.headline)
                        HStack(spacing: 10) {
                            ForEach(goalOptions, id: \.self) { minutes in
                                GoalChip(minutes: minutes, isSelected: dailyGoal == minutes) {
                                    withAnimation { dailyGoal = minutes }
                                }
                            }
                        }
                        .opacity(selectedPreset == nil ? 0.45 : 1)
                        .disabled(selectedPreset == nil)
                    }
                }
                .padding(.horizontal)
            }

            VStack(spacing: 10) {
                Button(action: finish) {
                    Text(selectedPreset == nil ? "Skip for now" : "Start Learning")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .foregroundStyle(.white)
                }
                if selectedPreset != nil {
                    Button("Skip for now", action: onFinish)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 16)
        }
    }

    private func finish() {
        if let preset = selectedPreset {
            let target = Calendar.current.date(byAdding: .month, value: 3, to: .now) ?? .now
            plan.setupProfile(
                exam: preset.name,
                targetDate: target,
                dailyGoalMinutes: dailyGoal,
                starterTopics: preset.starterTopics
            )
        }
        onFinish()
    }
}

private struct ExamChoiceChip: View {
    let preset: ExamPreset
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: preset.systemImage)
                    .font(.title3)
                Text(preset.name)
                    .font(.caption.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(isSelected ? AnyShapeStyle(Theme.brandGradient) : AnyShapeStyle(Color(.secondarySystemGroupedBackground)),
                        in: RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

private struct GoalChip: View {
    let minutes: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("\(minutes)m")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isSelected ? AnyShapeStyle(Theme.brandGradient) : AnyShapeStyle(Color(.secondarySystemGroupedBackground)),
                            in: Capsule())
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

private struct OnboardingSlide: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Theme.gradient(page.colors).opacity(0.15))
                    .frame(width: 200, height: 200)
                Image(systemName: page.systemImage)
                    .font(.system(size: 84, weight: .semibold))
                    .foregroundStyle(Theme.gradient(page.colors))
            }

            VStack(spacing: 14) {
                Text(page.title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                Text(page.subtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()
        }
        .padding()
    }
}

#Preview {
    OnboardingView(onFinish: {})
        .environment(StudyPlanStore())
}

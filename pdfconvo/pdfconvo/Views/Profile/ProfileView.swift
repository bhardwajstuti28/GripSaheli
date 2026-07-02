//
//  ProfileView.swift
//  pdfconvo
//
//  Profile + progress: study streak, the daily problem, the exam goal/plan,
//  and account stats. The engagement features live here so the Home and
//  document screens stay focused on studying.
//

import SwiftUI

struct ProfileView: View {
    @Environment(LibraryStore.self) private var library

    private var docCount: Int { library.documents.count }
    private var flashcardCount: Int { library.documents.reduce(0) { $0 + $1.flashcards.count } }
    private var avgProgress: Int {
        guard !library.documents.isEmpty else { return 0 }
        let total = library.documents.reduce(0.0) { $0 + $1.progress }
        return Int(total / Double(library.documents.count) * 100)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    profileHeader

                    statsRow
                    settingsList
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Profile")
        }
    }

    private var profileHeader: some View {
        VStack(spacing: 10) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.brandGradient)
            Text("Student")
                .font(.title2.bold())
            Text("Learning with VisualMind AI")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 4)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(value: "\(docCount)", label: "Documents", systemImage: "doc.fill", color: .blue)
            StatCard(value: "\(flashcardCount)", label: "Flashcards", systemImage: "rectangle.on.rectangle.angled", color: .purple)
            StatCard(value: "\(avgProgress)%", label: "Progress", systemImage: "chart.line.uptrend.xyaxis", color: .green)
        }
    }

    private var settingsList: some View {
        VStack(spacing: 0) {
            NavigationLink {
                PlanView()
            } label: {
                SettingsRow(title: "Study Plan", systemImage: "calendar")
            }
            .buttonStyle(.plain)
            Divider().padding(.leading, 52)
            SettingsRow(title: "Account", systemImage: "person.fill")
            Divider().padding(.leading, 52)
            SettingsRow(title: "Notifications", systemImage: "bell.fill")
            Divider().padding(.leading, 52)
            SettingsRow(title: "Help & Feedback", systemImage: "questionmark.circle.fill")
        }
        .card(padding: 0)
    }
}

private struct StatCard: View {
    let value: String
    let label: String
    let systemImage: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.title3.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .card()
    }
}

private struct SettingsRow: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .foregroundStyle(Theme.primary)
                .frame(width: 24)
            Text(title)
                .font(.subheadline)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding()
    }
}

#Preview {
    ProfileView()
        .environment(LibraryStore.preview)
        .environment(StudyPlanStore.preview)
}

//
//  HomeView.swift
//  pdfconvo
//
//  A deliberately simple, upload-first home. The flow is: upload a document,
//  then open it to study. Engagement features (streak, problem of the day,
//  exam plan) live on the Profile tab to keep this screen focused.
//

import SwiftUI

struct HomeView: View {
    @Environment(LibraryStore.self) private var library
    @Environment(StudyPlanStore.self) private var plan
    @State private var showingUpload = false
    @State private var showingTutor = false
    @State private var showingProblem = false

    private var dailyProblem: DailyProblem? {
        DailyProblemProvider.problem(for: .now, from: library.documents)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    UploadHero { showingUpload = true }

                    if let recent = library.documents.first {
                        ContinueLearningCard(document: recent)
                    }

                    if library.documents.count > 1 {
                        recentSection
                    } else if library.documents.isEmpty {
                        emptyHint
                    }
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("VisualMind AI")
            .task { plan.refresh() }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingProblem = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                            Text("\(plan.currentStreak)")
                        }
                        .font(.subheadline.weight(.bold))
                    }
                    .tint(.orange)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingTutor = true
                    } label: {
                        Label("AI Tutor", systemImage: "bubble.left.and.text.bubble.right.fill")
                    }
                }
            }
            .sheet(isPresented: $showingUpload) {
                UploadSheet()
            }
            .sheet(isPresented: $showingTutor) {
                TutorTabView()
            }
            .sheet(isPresented: $showingProblem) {
                ProblemOfDaySheet(problem: dailyProblem)
            }
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent")
                .font(.headline)
            ForEach(library.documents.dropFirst().prefix(3)) { doc in
                NavigationLink {
                    DocumentDetailView(document: doc)
                } label: {
                    DocumentCard(document: doc)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var emptyHint: some View {
        Text("Upload a PDF, image, or your notes to start learning. We'll turn it into summaries, flashcards, quizzes, and more.")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding(.top, 4)
    }
}

/// Big primary upload action — the first thing the user sees.
private struct UploadHero: View {
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 14) {
                Image(systemName: "arrow.up.doc.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.white)
                Text("Upload a document")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Text("PDF · Image · Notes")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                Text("Tap to get started")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.white, in: Capsule())
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 36)
            .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

/// Quick resume of the most recently added document.
private struct ContinueLearningCard: View {
    let document: StudyDocument

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Continue learning")
                .font(.headline)
            NavigationLink {
                DocumentDetailView(document: document)
            } label: {
                DocumentCard(document: document)
            }
            .buttonStyle(.plain)
        }
    }
}

/// The daily MCQ challenge, presented from the Home streak button.
private struct ProblemOfDaySheet: View {
    let problem: DailyProblem?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                ProblemOfDayCard(problem: problem)
                    .padding()
            }
            .background(Theme.background)
            .navigationTitle("Problem of the Day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    HomeView()
        .environment(LibraryStore.preview)
        .environment(StudyPlanStore.preview)
}

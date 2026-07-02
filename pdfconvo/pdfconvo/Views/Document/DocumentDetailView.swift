//
//  DocumentDetailView.swift
//  pdfconvo
//
//  A document's study workspace. Once a PDF is opened, all of its features live
//  here as swipeable tabs (Summary, Explanation, Flashcards, Quiz, Revision,
//  Mind Map). The AI Tutor and the original source are reachable from the
//  toolbar so the main view stays focused on one feature at a time.
//

import SwiftUI

struct DocumentDetailView: View {
    let document: StudyDocument

    @State private var selection: StudyFeature = .summary
    @State private var showingVideo = false

    private let tabs = StudyFeature.workspaceTabs

    var body: some View {
        VStack(spacing: 0) {
            tabBar
            Divider()
            TabView(selection: $selection) {
                ForEach(tabs) { feature in
                    content(for: feature)
                        .tag(feature)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .background(Theme.background)
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingVideo = true
                } label: {
                    Label("Explanation Video", systemImage: "play.rectangle.fill")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    TutorChatView(document: document)
                } label: {
                    Label("AI Tutor", systemImage: "bubble.left.and.text.bubble.right.fill")
                }
            }
            if document.hasSource {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SourceView(document: document)
                    } label: {
                        Label("View Original", systemImage: "doc.text.magnifyingglass")
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showingVideo) {
            ExplanationVideoView(document: document)
        }
    }

    // MARK: - Tab bar

    private var tabBar: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(tabs) { feature in
                        tabChip(feature)
                            .id(feature)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }
            .onChange(of: selection) { _, newValue in
                withAnimation { proxy.scrollTo(newValue, anchor: .center) }
            }
        }
        .background(Theme.background)
    }

    private func tabChip(_ feature: StudyFeature) -> some View {
        let isSelected = feature == selection
        return Button {
            withAnimation { selection = feature }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: feature.systemImage)
                Text(feature.rawValue)
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                isSelected ? AnyShapeStyle(Theme.brandGradient)
                           : AnyShapeStyle(Color(.secondarySystemGroupedBackground)),
                in: Capsule()
            )
            .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Content

    @ViewBuilder
    private func content(for feature: StudyFeature) -> some View {
        switch feature {
        case .summary: SummaryView(document: document)
        case .explanation: ExplanationView(document: document)
        case .flashcards: FlashcardsView(document: document)
        case .quiz: QuizView(document: document)
        case .revision: RevisionNotesView(document: document)
        case .mindMap: MindMapView(document: document)
        case .tutor: TutorChatView(document: document)
        }
    }
}

/// The learning tools available for each document.
enum StudyFeature: String, CaseIterable, Identifiable, Hashable {
    case summary = "Summary"
    case explanation = "Explanation"
    case flashcards = "Flashcards"
    case quiz = "Quiz"
    case revision = "Revision"
    case mindMap = "Mind Map"
    case tutor = "AI Tutor"

    var id: String { rawValue }

    /// Features shown as swipeable tabs inside the document workspace
    /// (the tutor is reached from the toolbar instead).
    static var workspaceTabs: [StudyFeature] {
        [.summary, .explanation, .flashcards, .quiz, .revision, .mindMap]
    }

    var systemImage: String {
        switch self {
        case .summary: "doc.text.magnifyingglass"
        case .explanation: "lightbulb.fill"
        case .flashcards: "rectangle.on.rectangle.angled"
        case .quiz: "checklist"
        case .revision: "list.bullet.rectangle.portrait"
        case .mindMap: "point.3.connected.trianglepath.dotted"
        case .tutor: "bubble.left.and.text.bubble.right.fill"
        }
    }

    var colors: [Color] {
        switch self {
        case .summary: [.blue, .cyan]
        case .explanation: [.orange, .yellow]
        case .flashcards: [.purple, .indigo]
        case .quiz: [.green, .mint]
        case .revision: [.pink, .red]
        case .mindMap: [.teal, .blue]
        case .tutor: [Theme.primary, Theme.secondary]
        }
    }
}

#Preview {
    NavigationStack {
        DocumentDetailView(document: MockData.photosynthesis)
    }
}

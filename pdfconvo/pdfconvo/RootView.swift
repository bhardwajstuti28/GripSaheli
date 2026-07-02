//
//  RootView.swift
//  pdfconvo
//
//  Top-level tab navigation for VisualMind AI.
//

import SwiftUI

struct RootView: View {
    // Provided by ContentView so onboarding and the main app share state.
    @Environment(LibraryStore.self) private var store

    var body: some View {
        TabView {
            Tab("Home", systemImage: "house.fill") {
                HomeView()
            }
            Tab("Library", systemImage: "books.vertical.fill") {
                LibraryView()
            }
            Tab("Profile", systemImage: "person.crop.circle.fill") {
                ProfileView()
            }
        }
        .tint(Theme.primary)
        .task {
            if store.state == .idle { await store.load() }
        }
    }
}

#Preview {
    RootView()
        .environment(LibraryStore.preview)
        .environment(StudyPlanStore.preview)
}

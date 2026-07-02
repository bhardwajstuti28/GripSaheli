//
//  ContentView.swift
//  pdfconvo
//
//  Created by Stuti Bhardwaj on 15/06/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    // Owned here so onboarding can set up the user's study plan before the
    // main app appears, and both flows share the same store instances.
    @State private var library = LibraryStore()
    @State private var plan = StudyPlanStore()

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                RootView()
                    .transition(.opacity)
            } else {
                OnboardingView {
                    withAnimation { hasCompletedOnboarding = true }
                }
                .transition(.opacity)
            }
        }
        .environment(library)
        .environment(plan)
    }
}

#Preview {
    ContentView()
}

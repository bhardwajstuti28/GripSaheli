//
//  LibraryView.swift
//  pdfconvo
//
//  Home screen: the student's library of uploaded study material, plus the
//  entry point for uploading new documents.
//

import SwiftUI

struct LibraryView: View {
    @Environment(LibraryStore.self) private var store
    @State private var showingUpload = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HeaderBanner()

                    Text("Your Library")
                        .font(.title2.bold())
                        .padding(.horizontal)

                    switch store.state {
                    case .idle, .loading:
                        LoadingView()
                            .padding(.top, 40)
                    case .failed(let message):
                        ErrorView(message: message) {
                            Task { await store.load() }
                        }
                        .padding(.top, 40)
                    case .loaded where store.documents.isEmpty:
                        EmptyLibraryView { showingUpload = true }
                            .padding(.top, 40)
                    case .loaded:
                        LazyVStack(spacing: 14) {
                            ForEach(store.documents) { doc in
                                NavigationLink {
                                    DocumentDetailView(document: doc)
                                } label: {
                                    DocumentCard(document: doc)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        Task { await store.delete(doc) }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(Theme.background)
            .navigationTitle("VisualMind AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingUpload = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.headline)
                    }
                }
            }
            .sheet(isPresented: $showingUpload) {
                UploadSheet()
            }
        }
    }
}

/// Gradient hero banner at the top of the library.
private struct HeaderBanner: View {
    @Environment(LibraryStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title)
                Spacer()
                Text("\(store.documents.count) docs")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.white.opacity(0.2), in: Capsule())
            }
            Text("Turn any document into\na visual learning experience")
                .font(.title3.bold())
                .fixedSize(horizontal: false, vertical: true)
            Text("Summaries · Flashcards · Quizzes · Mind maps")
                .font(.caption)
                .opacity(0.9)
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal)
    }
}

private struct LoadingView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
                .controlSize(.large)
                .tint(Theme.primary)
            Text("Loading your library…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}

private struct ErrorView: View {
    let message: String
    var onRetry: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundStyle(.orange)
            Text("Couldn't load your library")
                .font(.headline)
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Try Again", action: onRetry)
                .buttonStyle(.borderedProminent)
                .tint(Theme.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 40)
    }
}

private struct EmptyLibraryView: View {
    var onUpload: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray.and.arrow.up")
                .font(.system(size: 48))
                .foregroundStyle(Theme.primary)
            Text("No documents yet")
                .font(.headline)
            Text("Upload a PDF, image, or your notes to get started.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(action: onUpload) {
                Label("Upload material", systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Theme.brandGradient, in: Capsule())
                    .foregroundStyle(.white)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 40)
    }
}

#Preview {
    LibraryView()
        .environment(LibraryStore.preview)
}

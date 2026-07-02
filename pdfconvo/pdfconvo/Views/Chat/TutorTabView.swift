//
//  TutorTabView.swift
//  pdfconvo
//
//  Entry point for the AI Tutor tab: pick a document to start a tutoring chat.
//

import SwiftUI

struct TutorTabView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                        Text("Your AI Tutor")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        Text("Pick a document and ask anything — explanations, examples, or a quick quiz.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .padding(.horizontal)

                    Text("Tutor me on…")
                        .font(.headline)
                        .padding(.horizontal)

                    if store.documents.isEmpty {
                        ContentUnavailableView("No documents yet",
                                               systemImage: "tray",
                                               description: Text("Upload material from the Library tab first."))
                            .padding(.top, 40)
                    } else {
                        ForEach(store.documents) { doc in
                            NavigationLink {
                                TutorChatView(document: doc)
                            } label: {
                                HStack(spacing: 14) {
                                    IconBadge(systemName: doc.kind.systemImage,
                                              colors: [doc.kind.tint, doc.kind.tint.opacity(0.6)],
                                              size: 44)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(doc.title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                        Text(doc.subject).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "bubble.left.fill").foregroundStyle(Theme.primary)
                                }
                                .card()
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Theme.background)
            .navigationTitle("AI Tutor")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    TutorTabView().environment(LibraryStore.preview)
}

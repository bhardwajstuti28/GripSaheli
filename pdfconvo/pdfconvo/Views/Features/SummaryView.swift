//
//  SummaryView.swift
//  pdfconvo
//
//  AI summarization: overview, chapter-by-chapter summaries, and key points.
//

import SwiftUI

struct SummaryView: View {
    let document: StudyDocument

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionCard(title: "Overview", systemImage: "text.alignleft") {
                    Text(document.summary.overview)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                Text("Chapter Summaries")
                    .font(.headline)
                    .padding(.horizontal)

                ForEach(Array(document.summary.chapters.enumerated()), id: \.element.id) { index, chapter in
                    SectionCard(title: chapter.title, systemImage: "\(index + 1).circle.fill") {
                        Text(chapter.text)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                SectionCard(title: "Key Points", systemImage: "key.fill") {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(document.summary.keyPoints, id: \.self) { point in
                            Label {
                                Text(point).font(.subheadline)
                            } icon: {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(Theme.primary)
                            }
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Theme.background)
    }
}

#Preview {
    NavigationStack { SummaryView(document: MockData.photosynthesis) }
}

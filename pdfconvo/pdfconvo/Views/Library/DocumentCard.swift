//
//  DocumentCard.swift
//  pdfconvo
//
//  Row used in the library list to represent one uploaded document.
//

import SwiftUI
import UIKit

/// Shows a document's real thumbnail (PDF page / scanned image) when available,
/// otherwise falls back to a gradient icon badge for its kind.
struct DocumentThumbnail: View {
    let document: StudyDocument
    var size: CGFloat = 52

    var body: some View {
        if let data = document.thumbnailData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
        } else {
            IconBadge(
                systemName: document.kind.systemImage,
                colors: [document.kind.tint, document.kind.tint.opacity(0.6)],
                size: size
            )
        }
    }
}

struct DocumentCard: View {
    let document: StudyDocument

    var body: some View {
        HStack(spacing: 14) {
            DocumentThumbnail(document: document, size: 52)

            VStack(alignment: .leading, spacing: 6) {
                Text(document.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    TagLabel(text: document.subject, color: Theme.primary)
                    Text("\(document.pageCount) pages")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                ProgressView(value: document.progress)
                    .tint(Theme.primary)
                Text(progressLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .card()
    }

    private var progressLabel: String {
        if document.progress <= 0 { return "Not started" }
        if document.progress >= 1 { return "Mastered" }
        return "\(Int(document.progress * 100))% studied"
    }
}

#Preview {
    DocumentCard(document: MockData.photosynthesis)
        .padding()
        .background(Theme.background)
}

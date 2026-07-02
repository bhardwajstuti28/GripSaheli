//
//  SourceView.swift
//  pdfconvo
//
//  Shows the original uploaded material: the rendered PDF, the scanned image,
//  and/or the extracted text.
//

import SwiftUI
import PDFKit

struct SourceView: View {
    let document: StudyDocument

    var body: some View {
        Group {
            if let url = document.sourceURL {
                PDFKitView(url: url)
                    .ignoresSafeArea(edges: .bottom)
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        if let data = document.thumbnailData, let image = UIImage(data: data) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .padding(.horizontal)
                        }
                        if !document.extractedText.isEmpty {
                            SectionCard(title: "Extracted Text", systemImage: "text.alignleft") {
                                Text(document.extractedText)
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                                    .textSelection(.enabled)
                            }
                        } else {
                            ContentUnavailableView(
                                "No text found",
                                systemImage: "text.badge.xmark",
                                description: Text("This source didn't contain readable text.")
                            )
                            .padding(.top, 40)
                        }
                    }
                    .padding(.vertical)
                }
                .background(Theme.background)
            }
        }
        .navigationTitle("Original")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// SwiftUI wrapper around PDFKit's `PDFView`.
struct PDFKitView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.document = PDFDocument(url: url)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {
        if view.document == nil {
            view.document = PDFDocument(url: url)
        }
    }
}

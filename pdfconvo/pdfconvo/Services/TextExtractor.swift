//
//  TextExtractor.swift
//  pdfconvo
//
//  Pulls real text out of uploaded material:
//   • PDFs  → PDFKit (selectable text + first-page thumbnail)
//   • Images → Vision OCR (VNRecognizeTextRequest)
//

import PDFKit
import Vision
import UIKit

/// The raw result of reading a source document.
struct ExtractedDocument: Sendable {
    var text: String
    var pageCount: Int
    var thumbnailData: Data?
}

enum ExtractionError: LocalizedError {
    case unreadablePDF
    case unreadableImage

    var errorDescription: String? {
        switch self {
        case .unreadablePDF: "This PDF couldn't be opened."
        case .unreadableImage: "This image couldn't be read."
        }
    }
}

enum TextExtractor {

    /// Extract text + a thumbnail from a PDF. Fast enough to run on the main actor.
    @MainActor
    static func extractPDF(from url: URL) throws -> ExtractedDocument {
        guard let pdf = PDFDocument(url: url) else { throw ExtractionError.unreadablePDF }

        var text = ""
        for index in 0..<pdf.pageCount {
            if let page = pdf.page(at: index), let pageText = page.string {
                text += pageText + "\n"
            }
        }

        let thumbnail = pdf.page(at: 0)?
            .thumbnail(of: CGSize(width: 300, height: 400), for: .mediaBox)
        return ExtractedDocument(
            text: text,
            pageCount: max(pdf.pageCount, 1),
            thumbnailData: thumbnail?.jpegData(compressionQuality: 0.7)
        )
    }

    /// Run OCR on image data off the main thread. `Data` is `Sendable`, so the
    /// detached work stays free of concurrency warnings.
    nonisolated static func extractImage(data: Data) async throws -> ExtractedDocument {
        try await Task.detached(priority: .userInitiated) {
            guard let image = UIImage(data: data), let cgImage = image.cgImage else {
                throw ExtractionError.unreadableImage
            }

            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try handler.perform([request])

            let text = (request.results ?? [])
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: "\n")

            let thumbnail = image.preparingThumbnail(of: CGSize(width: 400, height: 520)) ?? image
            return ExtractedDocument(
                text: text,
                pageCount: 1,
                thumbnailData: thumbnail.jpegData(compressionQuality: 0.7)
            )
        }.value
    }
}

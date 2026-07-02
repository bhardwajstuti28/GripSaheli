//
//  DocumentImportService.swift
//  pdfconvo
//
//  Orchestrates a real import: take a picked PDF / image / notes, extract its
//  text, and produce a ready-to-study `StudyDocument`.
//
//      UploadSheet → DocumentImportService → TextExtractor + StudyContentGenerator
//

import Foundation

@MainActor
enum DocumentImportService {

    /// Import a PDF the user picked with the file importer.
    static func importPDF(from pickedURL: URL) async throws -> StudyDocument {
        // Picked files come security-scoped; we must open access to read them.
        let scoped = pickedURL.startAccessingSecurityScopedResource()
        defer { if scoped { pickedURL.stopAccessingSecurityScopedResource() } }

        let localURL = try copyIntoDocuments(pickedURL)
        let extracted = try TextExtractor.extractPDF(from: localURL)
        return StudyContentGenerator.generate(
            title: pickedURL.deletingPathExtension().lastPathComponent,
            subject: "Imported PDF",
            kind: .pdf,
            extracted: extracted,
            sourceURL: localURL
        )
    }

    /// Import an image (photo) the user picked from their library.
    static func importImage(data: Data, title: String = "Scanned Notes") async throws -> StudyDocument {
        let extracted = try await TextExtractor.extractImage(data: data)
        return StudyContentGenerator.generate(
            title: title,
            subject: "Imported Image",
            kind: .image,
            extracted: extracted,
            sourceURL: nil
        )
    }

    /// Import typed or pasted notes.
    static func importNotes(_ text: String, title: String) -> StudyDocument {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let extracted = ExtractedDocument(
            text: trimmed,
            pageCount: max(1, trimmed.count / 1500),
            thumbnailData: nil
        )
        return StudyContentGenerator.generate(
            title: title.isEmpty ? "My Notes" : title,
            subject: "Notes",
            kind: .notes,
            extracted: extracted,
            sourceURL: nil
        )
    }

    // MARK: - Helpers

    /// Copy a picked file into the app's Documents directory so it stays
    /// readable after the security-scoped URL is released (needed for viewing).
    private static func copyIntoDocuments(_ source: URL) throws -> URL {
        let docs = try FileManager.default.url(
            for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        )
        let destination = docs.appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(source.pathExtension.isEmpty ? "pdf" : source.pathExtension)

        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: source, to: destination)
        return destination
    }
}

//
//  UploadSheet.swift
//  pdfconvo
//
//  Real upload flow: pick a PDF (file importer), an image (Photos), or type
//  notes. The chosen source is read, its text extracted, and study material is
//  generated before the document is added to the library.
//

import SwiftUI
import PhotosUI

struct UploadSheet: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var stage: Stage = .choose
    @State private var showFileImporter = false
    @State private var showNotesEntry = false
    @State private var photoItem: PhotosPickerItem?

    enum Stage: Equatable {
        case choose
        case processing(DocumentKind)
        case done
        case failed(String)
    }

    var body: some View {
        NavigationStack {
            Group {
                switch stage {
                case .choose:
                    chooser
                case .processing(let kind):
                    ProcessingView(kind: kind)
                case .done:
                    DoneView { dismiss() }
                case .failed(let message):
                    FailureView(message: message) { stage = .choose }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Add Material")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if stage == .choose {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Cancel") { dismiss() }
                    }
                }
            }
            .navigationDestination(isPresented: $showNotesEntry) {
                NotesEntryView { text, title in
                    showNotesEntry = false
                    runImport(kind: .notes) {
                        DocumentImportService.importNotes(text, title: title)
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
        // PDF picker
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.pdf]) { result in
            switch result {
            case .success(let url):
                runImport(kind: .pdf) { try await DocumentImportService.importPDF(from: url) }
            case .failure(let error):
                stage = .failed(error.localizedDescription)
            }
        }
        // Image picker result
        .onChange(of: photoItem) { _, item in
            guard let item else { return }
            runImport(kind: .image) {
                guard let data = try await item.loadTransferable(type: Data.self) else {
                    throw ExtractionError.unreadableImage
                }
                return try await DocumentImportService.importImage(data: data)
            }
        }
    }

    // MARK: - Chooser

    private var chooser: some View {
        VStack(spacing: 16) {
            Text("How would you like to add your study material?")
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding(.bottom, 8)

            // PDF — file importer
            Button {
                showFileImporter = true
            } label: {
                UploadOptionRow(kind: .pdf)
            }
            .buttonStyle(.plain)

            // Image — Photos picker
            PhotosPicker(selection: $photoItem, matching: .images, photoLibrary: .shared()) {
                UploadOptionRow(kind: .image)
            }
            .buttonStyle(.plain)

            // Notes — text entry
            Button {
                showNotesEntry = true
            } label: {
                UploadOptionRow(kind: .notes)
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }

    // MARK: - Import driver

    private func runImport(kind: DocumentKind, _ make: @escaping () async throws -> StudyDocument) {
        withAnimation { stage = .processing(kind) }
        Task {
            do {
                let document = try await make()
                await store.add(document)
                withAnimation { stage = .done }
            } catch {
                withAnimation { stage = .failed(error.localizedDescription) }
            }
        }
    }
}

// MARK: - Option row

private struct UploadOptionRow: View {
    let kind: DocumentKind

    private var subtitle: String {
        switch kind {
        case .pdf: "Textbooks, papers, lecture slides"
        case .image: "Photos of pages or handwritten notes"
        case .notes: "Paste or type your own notes"
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            IconBadge(systemName: kind.systemImage, colors: [kind.tint, kind.tint.opacity(0.6)], size: 48)
            VStack(alignment: .leading, spacing: 3) {
                Text(kind.rawValue)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .card()
    }
}

// MARK: - Notes entry

private struct NotesEntryView: View {
    var onSubmit: (_ text: String, _ title: String) -> Void

    @State private var title = ""
    @State private var text = ""

    var body: some View {
        Form {
            Section("Title") {
                TextField("e.g. Chapter 5 — Thermodynamics", text: $title)
            }
            Section("Your notes") {
                TextEditor(text: $text)
                    .frame(minHeight: 200)
            }
        }
        .navigationTitle("Add Notes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Generate") {
                    onSubmit(text, title)
                }
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}

// MARK: - Status views

private struct ProcessingView: View {
    let kind: DocumentKind
    @State private var animate = false

    private var steps: [String] {
        switch kind {
        case .image: ["Scanning image…", "Recognizing text (OCR)…", "Generating study material…"]
        default: ["Reading document…", "Extracting key concepts…", "Generating study material…"]
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle()
                    .stroke(Theme.primary.opacity(0.2), lineWidth: 6)
                    .frame(width: 90, height: 90)
                Circle()
                    .trim(from: 0, to: 0.3)
                    .stroke(Theme.brandGradient, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 90, height: 90)
                    .rotationEffect(.degrees(animate ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: animate)
                Image(systemName: "sparkles")
                    .font(.title)
                    .foregroundStyle(Theme.primary)
            }
            Text("Analyzing your \(kind.rawValue.lowercased())")
                .font(.headline)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(steps, id: \.self) { step in
                    Label(step, systemImage: "circle.dashed")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .onAppear { animate = true }
    }
}

private struct DoneView: View {
    var onClose: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)
            Text("All set!")
                .font(.title2.bold())
            Text("Your material is ready. Open it from your library to start learning.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            Button(action: onClose) {
                Text("Go to Library")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)
            }
        }
    }
}

private struct FailureView: View {
    let message: String
    var onRetry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.orange)
            Text("Import failed")
                .font(.title3.bold())
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            Button(action: onRetry) {
                Text("Try Again")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Theme.brandGradient, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)
            }
        }
    }
}

#Preview {
    UploadSheet()
        .environment(LibraryStore.preview)
}

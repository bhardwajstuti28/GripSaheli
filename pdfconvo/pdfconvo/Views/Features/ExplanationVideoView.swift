//
//  ExplanationVideoView.swift
//  pdfconvo
//
//  A video-style explainer for a document: the whole explanation is presented
//  as auto-advancing slides with spoken English narration (text-to-speech).
//  Runs fully on-device — no server or video file needed.
//

import SwiftUI
import AVFoundation

// MARK: - Slide model

struct VideoSlide: Identifiable {
    let id = UUID()
    let heading: String
    let body: String
    let systemImage: String
    let colors: [Color]

    var narration: String { "\(heading). \(body)" }

    /// Build the full explainer script from a document's generated content.
    static func slides(for document: StudyDocument) -> [VideoSlide] {
        var slides: [VideoSlide] = []

        slides.append(VideoSlide(
            heading: document.title,
            body: "Let's understand this topic step by step.",
            systemImage: "play.rectangle.fill",
            colors: [Theme.primary, Theme.secondary]
        ))

        if !document.summary.overview.isEmpty {
            slides.append(VideoSlide(heading: "Overview", body: document.summary.overview,
                                     systemImage: "text.alignleft", colors: [.blue, .cyan]))
        }
        if !document.explanation.simple.isEmpty {
            slides.append(VideoSlide(heading: "In simple terms", body: document.explanation.simple,
                                     systemImage: "lightbulb.fill", colors: [.orange, .yellow]))
        }
        if !document.explanation.realWorldExample.isEmpty {
            slides.append(VideoSlide(heading: "Real-world example", body: document.explanation.realWorldExample,
                                     systemImage: "globe", colors: [.green, .mint]))
        }
        for (index, step) in document.explanation.steps.enumerated() {
            slides.append(VideoSlide(heading: "Step \(index + 1)", body: step,
                                     systemImage: "\(min(index + 1, 50)).circle.fill", colors: [.purple, .indigo]))
        }
        for point in document.summary.keyPoints.prefix(5) {
            slides.append(VideoSlide(heading: "Key point", body: point,
                                     systemImage: "key.fill", colors: [.pink, .red]))
        }
        slides.append(VideoSlide(
            heading: "That's a wrap!",
            body: "You've reviewed \(document.title). Try the flashcards and quiz to test yourself.",
            systemImage: "checkmark.seal.fill",
            colors: [Theme.primary, Theme.secondary]
        ))
        return slides
    }
}

// MARK: - Narrator engine

@MainActor
@Observable
final class ExplanationNarrator {
    private(set) var slides: [VideoSlide] = []
    private(set) var index = 0
    private(set) var isPlaying = false
    private(set) var didFinishAll = false

    private let synthesizer = AVSpeechSynthesizer()
    private let coordinator = SpeechCoordinator()

    init() {
        synthesizer.delegate = coordinator
        coordinator.onFinish = { [weak self] in self?.handleFinished() }
    }

    func configure(_ slides: [VideoSlide]) {
        self.slides = slides
    }

    var current: VideoSlide? { slides.indices.contains(index) ? slides[index] : nil }

    func togglePlay() {
        if isPlaying { pause() } else { play() }
    }

    func play() {
        guard !slides.isEmpty else { return }
        configureAudioSession()
        isPlaying = true
        didFinishAll = false
        if synthesizer.isPaused {
            synthesizer.continueSpeaking()
        } else {
            speakCurrent()
        }
    }

    func pause() {
        isPlaying = false
        if synthesizer.isSpeaking { synthesizer.pauseSpeaking(at: .word) }
    }

    func next() { go(to: index + 1) }
    func previous() { go(to: index - 1) }

    func go(to newIndex: Int) {
        guard slides.indices.contains(newIndex) else { return }
        synthesizer.stopSpeaking(at: .immediate)
        index = newIndex
        didFinishAll = false
        if isPlaying { speakCurrent() }
    }

    func restart() {
        synthesizer.stopSpeaking(at: .immediate)
        index = 0
        didFinishAll = false
        play()
    }

    func stop() {
        isPlaying = false
        synthesizer.stopSpeaking(at: .immediate)
    }

    private func speakCurrent() {
        guard let slide = current else { return }
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: slide.narration)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
        utterance.postUtteranceDelay = 0.2
        synthesizer.speak(utterance)
    }

    /// Called when an utterance finishes naturally (not when stopped/paused).
    private func handleFinished() {
        guard isPlaying else { return }
        if index < slides.count - 1 {
            index += 1
            speakCurrent()
        } else {
            isPlaying = false
            didFinishAll = true
        }
    }

    private func configureAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
    }
}

/// Bridges AVSpeechSynthesizer's delegate callback back to the main-actor engine.
private final class SpeechCoordinator: NSObject, AVSpeechSynthesizerDelegate, @unchecked Sendable {
    nonisolated(unsafe) var onFinish: (() -> Void)?

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in onFinish?() }
    }
}

// MARK: - View

struct ExplanationVideoView: View {
    let document: StudyDocument

    @Environment(\.dismiss) private var dismiss
    @State private var narrator = ExplanationNarrator()

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                slideStage
                progressDots
                transport
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("Explanation Video")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear { narrator.configure(VideoSlide.slides(for: document)) }
        .onDisappear { narrator.stop() }
    }

    // MARK: Stage

    private var slideStage: some View {
        ZStack {
            if let slide = narrator.current {
                VStack(spacing: 20) {
                    Image(systemName: slide.systemImage)
                        .font(.system(size: 56))
                        .foregroundStyle(.white)
                    Text(slide.heading)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    Text(slide.body)
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.95))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(28)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.gradient(slide.colors), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .id(slide.id)
                .transition(.opacity.combined(with: .scale(scale: 0.97)))
            }
        }
        .animation(.easeInOut(duration: 0.35), value: narrator.index)
        .overlay(alignment: .topTrailing) {
            if narrator.isPlaying {
                Label("Narrating", systemImage: "speaker.wave.2.fill")
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(12)
            }
        }
    }

    private var progressDots: some View {
        HStack(spacing: 6) {
            ForEach(narrator.slides.indices, id: \.self) { i in
                Capsule()
                    .fill(i == narrator.index ? Theme.primary : Color.secondary.opacity(0.3))
                    .frame(width: i == narrator.index ? 20 : 7, height: 7)
            }
        }
        .animation(.spring(response: 0.3), value: narrator.index)
    }

    // MARK: Transport controls

    private var transport: some View {
        HStack(spacing: 36) {
            Button { narrator.previous() } label: {
                Image(systemName: "backward.fill").font(.title2)
            }
            .disabled(narrator.index == 0)

            Button { primaryAction() } label: {
                Image(systemName: primaryIcon)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 72, height: 72)
                    .background(Theme.brandGradient, in: Circle())
            }

            Button { narrator.next() } label: {
                Image(systemName: "forward.fill").font(.title2)
            }
            .disabled(narrator.index >= narrator.slides.count - 1)
        }
        .foregroundStyle(Theme.primary)
        .padding(.bottom, 8)
    }

    private var primaryIcon: String {
        if narrator.didFinishAll { return "arrow.counterclockwise" }
        return narrator.isPlaying ? "pause.fill" : "play.fill"
    }

    private func primaryAction() {
        if narrator.didFinishAll {
            narrator.restart()
        } else {
            narrator.togglePlay()
        }
    }
}

#Preview {
    ExplanationVideoView(document: MockData.photosynthesis)
}

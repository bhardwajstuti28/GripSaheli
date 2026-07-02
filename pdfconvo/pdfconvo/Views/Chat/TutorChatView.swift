//
//  TutorChatView.swift
//  pdfconvo
//
//  AI Tutor chat scoped to a document. Responses are mocked with a typing
//  indicator so the conversation flow can be designed before wiring up a model.
//

import SwiftUI

struct TutorChatView: View {
    let document: StudyDocument

    @State private var messages: [ChatMessage]
    @State private var draft = ""
    @State private var isTyping = false

    init(document: StudyDocument) {
        self.document = document
        _messages = State(initialValue: MockData.sampleConversation(for: document))
    }

    private let suggestions = [
        "Explain this simply",
        "Give me an example",
        "Quiz me on this",
        "What should I revise?"
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages) { message in
                            ChatBubble(message: message)
                                .id(message.id)
                        }
                        if isTyping {
                            TypingIndicator()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                                .id("typing")
                        }
                    }
                    .padding(.vertical)
                }
                .onChange(of: messages.count) { _, _ in scrollToBottom(proxy) }
                .onChange(of: isTyping) { _, _ in scrollToBottom(proxy) }
            }

            suggestionBar
            inputBar
        }
        .background(Theme.background)
        .navigationTitle("AI Tutor")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var suggestionBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(suggestions, id: \.self) { suggestion in
                    Button {
                        send(suggestion)
                    } label: {
                        Text(suggestion)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Theme.primary.opacity(0.12), in: Capsule())
                            .foregroundStyle(Theme.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }

    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("Ask about \(document.subject)…", text: $draft, axis: .vertical)
                .lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemGroupedBackground), in: Capsule())

            Button {
                send(draft)
            } label: {
                Image(systemName: "arrow.up")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Theme.brandGradient, in: Circle())
            }
            .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            .opacity(draft.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func send(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        messages.append(ChatMessage(isUser: true, text: trimmed))
        draft = ""
        respond(to: trimmed)
    }

    /// Mock tutor reply derived from the document's existing study material.
    private func respond(to question: String) {
        isTyping = true
        Task {
            try? await Task.sleep(for: .seconds(1.1))
            isTyping = false
            messages.append(ChatMessage(isUser: false, text: mockAnswer(for: question)))
        }
    }

    private func mockAnswer(for question: String) -> String {
        let q = question.lowercased()
        if q.contains("example") {
            return document.explanation.realWorldExample
        } else if q.contains("simpl") || q.contains("explain") {
            return document.explanation.simple
        } else if q.contains("quiz") {
            return "Here's one to try: \(document.quiz.first?.prompt ?? "What is the main idea of this topic?")"
        } else if q.contains("revis") {
            return "Focus on this: \(document.revision.headline)"
        } else if let point = document.summary.keyPoints.randomElement() {
            return "Good question! A key idea from \"\(document.title)\" is: \(point)"
        }
        return document.summary.overview
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        withAnimation {
            if isTyping {
                proxy.scrollTo("typing", anchor: .bottom)
            } else if let last = messages.last {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
}

private struct ChatBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.isUser { Spacer(minLength: 40) }
            Text(message.text)
                .font(.subheadline)
                .foregroundStyle(message.isUser ? .white : .primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(bubbleBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            if !message.isUser { Spacer(minLength: 40) }
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private var bubbleBackground: some View {
        if message.isUser {
            Theme.brandGradient
        } else {
            Color(.secondarySystemGroupedBackground)
        }
    }
}

private struct TypingIndicator: View {
    @State private var phase = 0.0

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<3) { i in
                Circle()
                    .fill(Theme.primary.opacity(0.6))
                    .frame(width: 7, height: 7)
                    .scaleEffect(scale(for: i))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemGroupedBackground), in: Capsule())
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever()) { phase = 1 }
        }
    }

    private func scale(for index: Int) -> CGFloat {
        let offset = Double(index) * 0.2
        return 0.6 + 0.4 * abs(sin((phase + offset) * .pi))
    }
}

#Preview {
    NavigationStack { TutorChatView(document: MockData.photosynthesis) }
}

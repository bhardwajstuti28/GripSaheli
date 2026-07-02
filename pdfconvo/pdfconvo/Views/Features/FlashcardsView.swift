//
//  FlashcardsView.swift
//  pdfconvo
//
//  Flashcard deck with tap-to-flip cards and swipe-through navigation.
//

import SwiftUI

struct FlashcardsView: View {
    let document: StudyDocument

    @State private var index = 0
    @State private var flipped = false

    private var cards: [Flashcard] { document.flashcards }

    var body: some View {
        VStack(spacing: 24) {
            Text("Card \(index + 1) of \(cards.count)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            if cards.isEmpty {
                ContentUnavailableView("No flashcards", systemImage: "rectangle.on.rectangle.angled")
            } else {
                FlashcardCard(card: cards[index], flipped: flipped)
                    .id(index)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { flipped.toggle() }
                    }
                    .padding(.horizontal)

                Text(flipped ? "Tap to see question" : "Tap to reveal answer")
                    .font(.caption)
                    .foregroundStyle(.tertiary)

                Spacer()

                HStack(spacing: 16) {
                    navButton(systemName: "chevron.left", disabled: index == 0) { go(-1) }
                    navButton(systemName: "chevron.right", disabled: index == cards.count - 1) { go(1) }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .padding(.top)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
    }

    private func go(_ delta: Int) {
        let next = index + delta
        guard next >= 0, next < cards.count else { return }
        flipped = false
        withAnimation(.spring) { index = next }
    }

    private func navButton(systemName: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.title2.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(disabled ? AnyShapeStyle(Color.gray.opacity(0.2)) : AnyShapeStyle(Theme.brandGradient),
                            in: RoundedRectangle(cornerRadius: 16))
                .foregroundStyle(disabled ? Color.secondary : .white)
        }
        .disabled(disabled)
    }
}

private struct FlashcardCard: View {
    let card: Flashcard
    let flipped: Bool

    var body: some View {
        ZStack {
            face(text: card.front, label: "QUESTION", colors: [Theme.primary, Theme.secondary])
                .opacity(flipped ? 0 : 1)
            face(text: card.back, label: "ANSWER", colors: [Theme.accent, .pink])
                .opacity(flipped ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 260)
        .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
    }

    private func face(text: String, label: String, colors: [Color]) -> some View {
        VStack(spacing: 16) {
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.8))
                .tracking(2)
            Text(text)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.gradient(colors), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

#Preview {
    NavigationStack { FlashcardsView(document: MockData.photosynthesis) }
}

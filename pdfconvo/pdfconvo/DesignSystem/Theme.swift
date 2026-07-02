//
//  Theme.swift
//  pdfconvo
//
//  Visual identity for VisualMind AI — colors, gradients, and reusable
//  styling used across every screen.
//

import SwiftUI

/// Central palette so colors stay consistent across the app.
enum Theme {
    static let primary = Color(red: 0.45, green: 0.34, blue: 0.93)   // indigo/violet
    static let secondary = Color(red: 0.36, green: 0.66, blue: 0.98) // sky blue
    static let accent = Color(red: 0.99, green: 0.55, blue: 0.38)    // warm coral

    static let background = Color(.systemGroupedBackground)
    static let card = Color(.secondarySystemGroupedBackground)

    static let brandGradient = LinearGradient(
        colors: [primary, secondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func gradient(_ colors: [Color]) -> LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Soft, rounded card container used throughout the app.
struct CardModifier: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

/// Pill-shaped tag/label.
struct TagLabel: View {
    let text: String
    var systemImage: String? = nil
    var color: Color = Theme.primary

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage { Image(systemName: systemImage) }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .foregroundStyle(color)
        .background(color.opacity(0.15), in: Capsule())
    }
}

/// Large gradient circle holding an SF Symbol — used for feature icons.
struct IconBadge: View {
    let systemName: String
    var colors: [Color]
    var size: CGFloat = 44

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Theme.gradient(colors), in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
    }
}

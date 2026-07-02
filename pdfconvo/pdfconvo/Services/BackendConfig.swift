//
//  BackendConfig.swift
//  pdfconvo
//
//  Single place for all backend credentials and model settings.
//  ⚠️  Replace `apiKey` with your real OpenAI key before running.
//       For production, load it from Info.plist / Keychain instead of
//       hardcoding so it never ships in the binary.
//

import Foundation

enum BackendConfig {
    // MARK: - OpenAI

    /// Your OpenAI API key. Replace before running.
    static let apiKey = "YOUR_OPENAI_API_KEY_HERE"

    static let baseURL = URL(string: "https://api.openai.com/v1")!

    /// Fast, cheap, and supports JSON mode — perfect for structured study content.
    static let model = "gpt-4o-mini"

    /// Max tokens for a mind-map response (branches + children fit easily in 800).
    static let mindMapMaxTokens = 800

    /// Max tokens for a panic-mode emergency plan.
    static let panicPlanMaxTokens = 600
}

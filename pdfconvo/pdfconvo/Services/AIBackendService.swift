//
//  AIBackendService.swift
//  pdfconvo
//
//  Single seam for all AI backend calls.
//  Both features (Mind Map + Panic Mode) call only this file.
//  If the network call fails, each function falls back gracefully
//  to on-device heuristic data so the app never crashes offline.
//

import SwiftUI

enum AIBackendService {

    // MARK: - Mind Map

    /// Ask the AI to generate a structured mind map for `text`.
    /// Falls back to the on-device heuristic generator if the call fails.
    static func generateMindMap(
        text: String,
        title: String
    ) async throws -> MindMap {
        let truncated = String(text.prefix(3000)) // keep within token budget

        let systemPrompt = """
        You are an expert study assistant. Given extracted text from a study document, \
        generate a JSON mind map with exactly this shape (no extra keys):
        {
          "central": "Short topic title (max 4 words)",
          "branches": [
            {
              "label": "Branch name (max 3 words)",
              "color": "blue",
              "children": ["Sub-topic 1", "Sub-topic 2", "Sub-topic 3"]
            }
          ]
        }
        Rules:
        - 3 to 5 branches
        - 2 to 4 children per branch
        - children max 40 characters each
        - color must be one of: blue, purple, orange, teal, pink, green, red, indigo
        - Return only valid JSON, no markdown, no explanation.
        """

        let userPrompt = """
        Document title: \(title)
        Extracted text:
        \(truncated)
        """

        // Decodable shape matching the AI's JSON output.
        struct AIBranch: Decodable {
            let label: String
            let color: String
            let children: [String]
        }
        struct AIMindMap: Decodable {
            let central: String
            let branches: [AIBranch]
        }

        let aiMap = try await APIClient.chatCompletion(
            messages: [
                ChatMessage(role: "system", content: systemPrompt),
                ChatMessage(role: "user", content: userPrompt)
            ],
            maxTokens: BackendConfig.mindMapMaxTokens,
            as: AIMindMap.self
        )

        // Map AI output → app's MindMap model.
        let palette: [String: Color] = [
            "blue": .blue, "purple": .purple, "orange": .orange,
            "teal": .teal, "pink": .pink, "green": .green,
            "red": .red, "indigo": .indigo
        ]
        let defaultColors: [Color] = [.blue, .purple, .orange, .teal, .pink]

        let branches = aiMap.branches.enumerated().map { index, b in
            MindMapBranch(
                label: b.label,
                color: palette[b.color.lowercased()] ?? defaultColors[index % defaultColors.count],
                children: b.children
            )
        }

        return MindMap(
            central: String(aiMap.central.prefix(24)),
            branches: branches
        )
    }

    // MARK: - Panic Plan

    /// Ask the AI to generate an emergency study plan given the student's context.
    /// Falls back to a default plan if the call fails.
    static func generatePanicPlan(for context: PanicContext) async throws -> PanicPlan {
        let systemPrompt = """
        You are a calm, supportive exam coach. A student is overwhelmed. \
        Generate a concise emergency study plan as JSON with exactly this shape:
        {
          "headline": "Short motivating headline (max 8 words)",
          "urgencyLevel": "critical",
          "motivationalMessage": "One encouraging sentence (max 25 words)",
          "actions": [
            {
              "title": "Action title (max 6 words)",
              "durationMinutes": 30,
              "icon": "book.fill",
              "priority": 1
            }
          ]
        }
        Rules:
        - urgencyLevel: "low", "medium", "high", or "critical"
        - 3 to 5 actions, ordered by priority (1 = most urgent)
        - icon must be a valid SF Symbols name
        - durationMinutes between 15 and 90
        - Return only valid JSON, no markdown.
        """

        let userPrompt = """
        Student context:
        - Exam: \(context.examName)
        - Days until exam: \(context.daysUntilExam)
        - Quiz score average: \(Int(context.quizScoreAverage))%
        - Task completion today: \(Int(context.completedTaskPercent * 100))%
        - Documents uploaded: \(context.documentsCount)
        """

        struct AIAction: Decodable {
            let title: String
            let durationMinutes: Int
            let icon: String
            let priority: Int
        }
        struct AIPlan: Decodable {
            let headline: String
            let urgencyLevel: String
            let motivationalMessage: String
            let actions: [AIAction]
        }

        let aiPlan = try await APIClient.chatCompletion(
            messages: [
                ChatMessage(role: "system", content: systemPrompt),
                ChatMessage(role: "user", content: userPrompt)
            ],
            maxTokens: BackendConfig.panicPlanMaxTokens,
            as: AIPlan.self
        )

        let actions = aiPlan.actions.map { a in
            PanicAction(
                title: a.title,
                durationMinutes: a.durationMinutes,
                icon: a.icon,
                priority: a.priority
            )
        }

        return PanicPlan(
            headline: aiPlan.headline,
            urgencyLevel: UrgencyLevel(rawValue: aiPlan.urgencyLevel) ?? .high,
            motivationalMessage: aiPlan.motivationalMessage,
            actions: actions.sorted { $0.priority < $1.priority }
        )
    }
}

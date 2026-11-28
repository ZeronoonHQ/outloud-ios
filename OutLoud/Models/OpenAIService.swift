//
//  OpenAIService.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import Foundation

class OpenAIService {
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    /// Generate a summary and bullet points from a transcript
    func generateSummary(from transcript: String) async throws -> (summary: String, bulletPoints: [String], actionItems: [String]) {
        let systemMessage = """
        You are an AI assistant specialized in summarizing voice transcripts. Given a transcript:
        
        1. Create a concise summary (2-3 sentences)
        2. Extract 3-5 key bullet points
        3. Identify 1-3 action items (if any)
        
        Respond with JSON in this format:
        {
            "summary": "Concise summary here...",
            "bulletPoints": ["Point 1", "Point 2", "Point 3"],
            "actionItems": ["Action 1", "Action 2"]
        }
        """

        let requestBody: [String: Any] = [
            "model": "gpt-4", // Or "gpt-4-turbo" if available
            "messages": [
                ["role": "system", "content": systemMessage],
                ["role": "user", "content": transcript]
            ],
            "temperature": 0.5
            // ❌ Remove response_format
        ]

        guard let requestData = try? JSONSerialization.data(withJSONObject: requestBody) else {
            throw NSError(domain: "OpenAIService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to serialize request"])
        }

        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.httpBody = requestData
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            if let errorString = String(data: data, encoding: .utf8) {
                print("OpenAI Error: \(errorString)")
            }
            throw NSError(domain: "OpenAIService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid response from OpenAI API"])
        }

        guard let jsonResponse = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = jsonResponse["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let contentString = message["content"] as? String else {
            throw NSError(domain: "OpenAIService", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to parse response"])
        }

        // Debug the model's response
        print("🔁 Model raw response string: \(contentString)")

        // Try parsing contentString as JSON
        guard let contentData = contentString.data(using: .utf8),
              let content = try? JSONSerialization.jsonObject(with: contentData) as? [String: Any] else {
            throw NSError(domain: "OpenAIService", code: 4, userInfo: [NSLocalizedDescriptionKey: "Failed to parse JSON from model response"])
        }

        guard let summary = content["summary"] as? String,
              let bulletPoints = content["bulletPoints"] as? [String] else {
            throw NSError(domain: "OpenAIService", code: 5, userInfo: [NSLocalizedDescriptionKey: "Missing required fields in parsed response"])
        }

        let actionItems = content["actionItems"] as? [String] ?? []

        return (summary, bulletPoints, actionItems)
    }

}

// Extension to SupabaseManager to use OpenAI service
extension SupabaseManager {
    
    
    private var openAIService: OpenAIService {
        // Read from Secrets.xcconfig via Info.plist. Shipping a provider key in an app is a prototype shortcut:
        // in production, proxy this call through your own server.
        return OpenAIService(apiKey: AppConfig.openAIAPIKey)
    }
    
    func generateAndSaveSummary(sessionId: UUID, outloudId: UUID, transcriptText: String) async throws {
        // Skip if transcript is too short
        guard transcriptText.count > 20 else {
            print("Transcript too short for summary generation")
            return
        }
        
        do {
            // Generate summary using OpenAI
            let (summaryText, bulletPoints, actionItems) = try await openAIService.generateSummary(from: transcriptText)
            
            // Create and save the summary
            let summary = Summary(
                id: UUID(),
                sessionId: sessionId,
                summaryText: summaryText,
                bulletPoints: bulletPoints,
                actionItems: actionItems,
                createdAt: Date()
            )
            
            let outloudSummary = Outloud(sessionId: sessionId, userId: profileStore.profile?.id, updatedAt: Date(), summary: summaryText, bulletPoints: bulletPoints, actionItems: actionItems)
            
            try await supabase.database
                .from("summaries")
                .insert(summary)
                .execute()
            
            try await supabase.database
                .from("outlouds")
                .update(outloudSummary)
                .eq("id", value: outloudId)
                .execute()
            
            print("Successfully generated and saved summary")
        } catch {
            print("Error generating summary: \(error)")
            throw error
        }
    }
}

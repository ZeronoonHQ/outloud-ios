//
//  SupabaseManager.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import Foundation
import Supabase
import Combine
import SwiftUICore

class SupabaseManager {
    static let shared = SupabaseManager()
    
    let profileStore: ProfileStore

    
    private let supabase: SupabaseClient
    
    private init(profileStore: ProfileStore = .shared) {
        self.profileStore = profileStore
        
        // Initialize Supabase client
        supabase = SupabaseClient(
            supabaseURL: AppConfig.supabaseURL,
            supabaseKey: AppConfig.supabaseAnonKey
        )
    }
    
    // MARK: - Session Management
    
    func createSession(userId: UUID, title: String?) async throws -> Session {
        let now = Date()
        
        let newSession = Session(
            id: UUID(),
            userId: userId,
            title: title,
            startedAt: now,
            endedAt: nil,
            durationSeconds: nil,
            createdAt: now
        )
        
        let response = try await supabase.database
            .from("sessions")
            .insert(newSession)
            .execute()
        
        // Return the created session
        return newSession
    }
    
    func finalizeSession(sessionId: UUID, endTime: Date) async throws {
        let startTime = try await getSessionStartTime(sessionId: sessionId)
        let durationSeconds = Int(endTime.timeIntervalSince(startTime))
        
        let updateData: [String: AnyEncodable] = [
            "ended_at": AnyEncodable(endTime.iso8601String()),
            "duration_seconds": AnyEncodable(durationSeconds)
        ]


        try await supabase.database
            .from("sessions")
            .update(updateData)
            .eq("id", value: sessionId.uuidString)
            .execute()

    }
    
    private func getSessionStartTime(sessionId: UUID) async throws -> Date {
        struct SessionStart: Decodable {
            let started_at: String
        }

        print("➡️ Fetching session start time for ID: \(sessionId)")

        let response: PostgrestResponse<[SessionStart]> = try await supabase.database
            .from("sessions")
            .select("started_at")
            .eq("id", value: sessionId.uuidString)
            .limit(1)
            .execute()

        print("📦 Supabase response: \(String(describing: response))")
        print("📦 Response status: \(response.status)")
        print("📦 Response count: \(response.count ?? -1)")
        
        print("📦 Response value: \(String(describing: response.value))")

        guard let startedAtString = response.value.first?.started_at else {
            print("❌ Could not extract `started_at` string from response")
            throw NSError(domain: "SupabaseManager", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing `started_at`"])
        }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        guard let startedAt = formatter.date(from: startedAtString) else {
            print("❌ Could not parse ISO8601 date from: \(startedAtString)")
            throw NSError(domain: "SupabaseManager", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid date format"])
        }

        print("✅ Parsed session start time: \(startedAt)")
        return startedAt
    }



    
    // MARK: - Transcript Management
    
    func saveTranscriptChunk(sessionId: UUID, content: String) async throws {
        let transcript = Transcript(
            id: UUID(),
            sessionId: sessionId,
            content: content,
            createdAt: Date()
        )
        
        try await supabase.database
            .from("transcripts")
            .insert(transcript)
            .execute()
    }
    
    func getFullTranscript(sessionId: UUID) async throws -> String {
        let response = try await supabase.database
            .from("transcripts")
            .select("content, created_at")
            .eq("session_id", value: sessionId.uuidString)
            .order("created_at", ascending: true)
            .execute()
        
              let data = response.data
                
              guard let jsonObjects = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return ""
        }
        
        // Combine all transcript chunks into a single string
        let transcriptChunks = jsonObjects.compactMap { $0["content"] as? String }
        return transcriptChunks.joined(separator: " ")
    }
    
    
    // MARK: - Outloud Notes Management
    
    func findActiveOutloud(userId: UUID, timeWindow: TimeInterval = 6 * 3600) async throws -> Outloud? {
        let cutoffTime = Date().addingTimeInterval(-timeWindow)
        
        let response = try await supabase.database
            .from("outlouds")
            .select("*")
            .eq("user_id", value: userId.uuidString)
            .gt("created_at", value: cutoffTime.iso8601String())
            .order("created_at", ascending: false)
            .limit(1)
            .execute()
        
              let data = response.data
                
              guard let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              let outloudData = jsonArray.first else {
            return nil
        }
        
        return try decodeOutloud(from: outloudData)
    }
    
    func createOutloud(userId: UUID, sessionId: UUID, title: String, initialContent: String = "") async throws -> Outloud {
        let now = Date()
        
        let outloud = Outloud(
            id: UUID(),
            sessionId: sessionId,
            userId: userId,
            title: title,
            content: initialContent,
            createdAt: now,
            updatedAt: now
        )
        
        try await supabase.database
            .from("outlouds")
            .insert(outloud)
            .execute()
        
        return outloud
    }
    
    func updateOutloud(id: UUID, title: String? = nil, content: String? = nil) async throws {
        var updateData: [String: AnyEncodable] = [
            "updated_at": AnyEncodable(Date().iso8601String())
        ]

        if let title = title {
            updateData["title"] = AnyEncodable(title)
        }

        if let content = content {
            updateData["content"] = AnyEncodable(content)
        }

        try await supabase.database
            .from("outlouds")
            .update(updateData)
            .eq("id", value: id.uuidString)
            .execute()
    }

    
    func getOutloud(id: UUID) async throws -> Outloud {
        let response = try await supabase.database
            .from("outlouds")
            .select("*")
            .eq("id", value: id.uuidString)
            .limit(1)
            .execute()
        
              let data = response.data
              
              guard let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              let outloudData = jsonArray.first else {
            throw NSError(domain: "SupabaseManager", code: 2, userInfo: [NSLocalizedDescriptionKey: "Outloud not found"])
        }
        
        return try decodeOutloud(from: outloudData)
    }
    
    func getAllOutlouds(userId: UUID) async throws -> [Outloud] {
        let response = try await supabase.database
            .from("outlouds")
            .select("*")
            .eq("user_id", value: userId.uuidString)
            .order("updated_at", ascending: false)
            .execute()
        
              let data = response.data
                
              guard let jsonArray = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return []
        }
        
        return try jsonArray.map { try decodeOutloud(from: $0) }
    }
    
    // MARK: - Helper Methods
    
    private let iso8601WithFractionalAndZone: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds, .withTimeZone]
        return formatter
    }()

    
    private func decodeOutloud(from json: [String: Any]) throws -> Outloud {
        print("Raw Outloud JSON: \(json)")

        guard let idString = json["id"] as? String, let id = UUID(uuidString: idString) else {
            print("❌ Failed to parse 'id'")
            throw NSError(domain: "SupabaseManager", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to decode Outloud: id"])
        }

        guard let sessionIdString = json["session_id"] as? String, let sessionId = UUID(uuidString: sessionIdString) else {
            print("❌ Failed to parse 'session_id'")
            throw NSError(domain: "SupabaseManager", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to decode Outloud: session_id"])
        }

        guard let userIdString = json["user_id"] as? String, let userId = UUID(uuidString: userIdString) else {
            print("❌ Failed to parse 'user_id'")
            throw NSError(domain: "SupabaseManager", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to decode Outloud: user_id"])
        }

        guard let title = json["title"] as? String else {
            print("❌ Failed to parse 'title'")
            throw NSError(domain: "SupabaseManager", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to decode Outloud: title"])
        }

        guard let content = json["content"] as? String else {
            print("❌ Failed to parse 'content'")
            throw NSError(domain: "SupabaseManager", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to decode Outloud: content"])
        }

        guard let createdAtString = json["created_at"] as? String,
              let createdAt = iso8601WithFractionalAndZone.date(from: createdAtString) else {
            print("❌ Failed to parse 'created_at': \(String(describing: json["created_at"]))")
            throw NSError(domain: "SupabaseManager", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to decode Outloud: created_at"])
        }

        guard let updatedAtString = json["updated_at"] as? String,
              let updatedAt = iso8601WithFractionalAndZone.date(from: updatedAtString) else {
            print("❌ Failed to parse 'updated_at': \(String(describing: json["updated_at"]))")
            throw NSError(domain: "SupabaseManager", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to decode Outloud: updated_at"])
        }
        
        // Handle summary - it might be null or an empty string, so we don't force unwrap
        let summary = json["summary"] as? String
        
        // Parse bullet points
        var bulletPoints: [String]? = nil
        if let bulletPointsArray = json["bullet_points"] as? [String] {
            bulletPoints = bulletPointsArray
        } else if let bulletPointsObj = json["bullet_points"], !(bulletPointsObj is NSNull) {
            // Try to handle case where bullet_points might be in a different format
            // This is a fallback for potential unexpected formats in the JSON
            print("⚠️ bullet_points found in unexpected format: \(bulletPointsObj)")
            
            // For example, if it's a single string, we could split it
            if let bulletPointsString = bulletPointsObj as? String {
                bulletPoints = bulletPointsString.split(separator: ",").map { String($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
            }
        }
        
        // Parse action items
        var actionItems: [String]? = nil
        if let actionItemsArray = json["action_items"] as? [String] {
            actionItems = actionItemsArray
        } else if let actionItemsObj = json["action_items"], !(actionItemsObj is NSNull) {
            // Try to handle case where action_items might be in a different format
            print("⚠️ action_items found in unexpected format: \(actionItemsObj)")
            
            // Similar fallback approach as with bullet points
            if let actionItemsString = actionItemsObj as? String {
                actionItems = actionItemsString.split(separator: ",").map { String($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
            }
        }

        return Outloud(
            id: id,
            sessionId: sessionId,
            userId: userId,
            title: title,
            content: content,
            createdAt: createdAt,
            updatedAt: updatedAt,
            summary: summary,
            bulletPoints: bulletPoints,
            actionItems: actionItems
        )
    }

}

extension Date {
    func iso8601String() -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: self)
    }
}


extension Dictionary where Key == String, Value: Encodable {
    var asAnyEncodable: [String: AnyEncodable] {
        mapValues { AnyEncodable($0) }
    }
}


struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init<T: Encodable>(_ value: T) {
        self._encode = value.encode
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}

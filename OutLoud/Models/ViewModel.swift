//
//  ViewModel.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import Foundation


// 1. User Profile
struct Profile: Codable, Identifiable {
    let id: UUID
    var fullName: String?
    var avatarUrl: String?
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case fullName = "full_name"
        case avatarUrl = "avatar_url"
        case createdAt = "created_at"
    }
}

// 2. Voice Sessions
struct Session: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let title: String?
    let startedAt: Date?
    let endedAt: Date?
    let durationSeconds: Int?
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case title
        case startedAt = "started_at"
        case endedAt = "ended_at"
        case durationSeconds = "duration_seconds"
        case createdAt = "created_at"
    }
}

// 3. Transcript
struct Transcript: Codable, Identifiable {
    let id: UUID
    let sessionId: UUID
    let content: String
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case sessionId = "session_id"
        case content
        case createdAt = "created_at"
    }
}

// 4. Summary
struct Summary: Codable, Identifiable {
    let id: UUID
    let sessionId: UUID
    let summaryText: String
    let bulletPoints: [String]
    let actionItems: [String]?
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case sessionId = "session_id"
        case summaryText = "summary_text"
        case bulletPoints = "bullet_points"
        case actionItems = "action_items"
        case createdAt = "created_at"
    }
}

// 5. Tag
struct Tag: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let name: String
    let color: String?
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case color
        case createdAt = "created_at"
    }
}

// 6. SessionTag (join table)
struct SessionTag: Codable {
    let sessionId: UUID
    let tagId: UUID
    
    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case tagId = "tag_id"
    }
}

// 7. Export
struct ExportLog: Codable, Identifiable {
    let id: UUID
    let sessionId: UUID
    let method: String
    let exportedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case sessionId = "session_id"
        case method
        case exportedAt = "exported_at"
    }
}



struct Outloud: Codable, Identifiable {
    
    // Custom initializer with default values
    init(
        id: UUID? = nil,
        sessionId: UUID?,
        userId: UUID?,
        title: String? = nil,
        content: String? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil,
        summary: String? = nil,
        bulletPoints: [String]? = nil,
        actionItems: [String]? = nil
    ) {
        self.id = id
        self.sessionId = sessionId
        self.userId = userId
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.summary = summary
        self.bulletPoints = bulletPoints
        self.actionItems = actionItems
    }

    // Properties — no default values here
    let id: UUID?
    let sessionId: UUID?
    let userId: UUID?
    var title: String?
    var content: String?
    let createdAt: Date?
    var updatedAt: Date?
    let summary: String?
    let bulletPoints: [String]?
    let actionItems: [String]?

    enum CodingKeys: String, CodingKey {
        case id
        case sessionId = "session_id"
        case userId = "user_id"
        case title
        case content
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case summary = "summary"
        case bulletPoints = "bullet_points"
        case actionItems = "action_items"
    }
}


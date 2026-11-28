//
//  OutloudsViewModel.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import Foundation
import Combine
import SwiftUI

// Alert item model for error handling
//struct OutloudAlert: Identifiable {
//    let id = UUID()
//    let message: String
//}

class OutloudsViewModel: ObservableObject {
    @Published var outlouds: [Outloud] = []
    @Published var selectedOutloud: Outloud?
    @Published var isLoading: Bool = false
    @Published var alertItem: OutloudAlert?
    
    private var saveTask: DispatchWorkItem?
    private var cancellables = Set<AnyCancellable>()
    private var userId: UUID?
    
    // Default initializer without requiring userId
    init() {}
    
    // Initializer with userId parameter
    init(userId: UUID) {
        self.userId = userId
        loadOutlouds()
    }
    
    // Set user ID and optionally load outlouds
    func setUserId(_ id: UUID) {
        userId = id
    }
    
    func loadOutlouds() {
        guard let userId = userId else {
            self.alertItem = OutloudAlert(message: "User ID not available")
            return
        }
        
        isLoading = true
        
        Task {
            do {
                let loadedOutlouds = try await SupabaseManager.shared.getAllOutlouds(userId: userId)
                
                DispatchQueue.main.async {
                    self.outlouds = loadedOutlouds
                    self.isLoading = false
                    
                    // Select the most recent Outloud by default if none selected
                    if self.selectedOutloud == nil, let first = loadedOutlouds.first {
                        self.selectedOutloud = first
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.alertItem = OutloudAlert(message: "Failed to load Outlouds: \(error.localizedDescription)")
                    self.isLoading = false
                }
            }
        }
    }
    
    func selectOutloud(_ outloud: Outloud) {
        selectedOutloud = outloud
    }
    
    func saveContentDelayed(id: UUID, newContent: String, originalContent: String) {
        saveTask?.cancel()

        let task = DispatchWorkItem {
            guard newContent != originalContent else { return }
            self.updateOutloudContent(id: id, newContent: newContent)
        }

        saveTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: task)
    }
    
    func updateOutloudTitle(id: UUID, newTitle: String) {
        Task {
            do {
                try await SupabaseManager.shared.updateOutloud(id: id, title: newTitle)
                
                // Update the local copy
                DispatchQueue.main.async {
                    if let index = self.outlouds.firstIndex(where: { $0.id == id }) {
                        var updatedOutloud = self.outlouds[index]
                        updatedOutloud.title = newTitle
                        self.outlouds[index] = updatedOutloud
                        
                        // Update selected outloud if it's the one being edited
                        if self.selectedOutloud?.id == id {
                            self.selectedOutloud = updatedOutloud
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.alertItem = OutloudAlert(message: "Failed to update title: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func updateOutloudContent(id: UUID, newContent: String) {
        Task {
            do {
                try await SupabaseManager.shared.updateOutloud(id: id, content: newContent)
                
                // Update the local copy
                DispatchQueue.main.async {
                    if let index = self.outlouds.firstIndex(where: { $0.id == id }) {
                        var updatedOutloud = self.outlouds[index]
                        updatedOutloud.content = newContent
                        
                        
                        self.outlouds[index] = updatedOutloud
                        
                        // Update selected outloud if it's the one being edited
                        if self.selectedOutloud?.id == id {
                            self.selectedOutloud = updatedOutloud
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.alertItem = OutloudAlert(message: "Failed to update content: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func createNewOutloud(title: String = "New Outloud", content: String = "") {
        guard let userId = userId else {
            self.alertItem = OutloudAlert(message: "User ID not available")
            return
        }
        
        Task {
            do {
                // Create a dummy session for a manually created Outloud
                let newSession = try await SupabaseManager.shared.createSession(
                    userId: userId,
                    title: title
                )
                
                let newOutloud = try await SupabaseManager.shared.createOutloud(
                    userId: userId,
                    sessionId: newSession.id,
                    title: title,
                    initialContent: content
                )
                
                DispatchQueue.main.async {
                    self.outlouds.insert(newOutloud, at: 0)
                    self.selectedOutloud = newOutloud
                }
            } catch {
                DispatchQueue.main.async {
                    self.alertItem = OutloudAlert(message: "Failed to create new Outloud: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func deleteOutloud(id: UUID) {
        Task {
            do {
                try await SupabaseManager.shared.deleteOutloud(id: id)
                
                DispatchQueue.main.async {
                    self.outlouds.removeAll { $0.id == id }
                    
                    if self.selectedOutloud?.id == id {
                        self.selectedOutloud = self.outlouds.first
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.alertItem = OutloudAlert(message: "Failed to delete Outloud: \(error.localizedDescription)")
                }
            }
        }
    }
}

// Extension to add a method that's referenced but not defined
extension SupabaseManager {
    func deleteOutloud(id: UUID) async throws {
        try await supabase.database
            .from("outlouds")
            .delete()
            .eq("id", value: id.uuidString)
            .execute()
    }
}

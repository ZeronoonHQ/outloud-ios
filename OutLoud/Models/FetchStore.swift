//
//  FetchStore.swift
//  OutLoud
//
//  Created by Fort on 17/05/2025.
//

import Foundation
import Supabase
import Combine

final class ProfileStore: ObservableObject {
@Published var profile: Profile? = nil
@Published var isLoading = false
@Published var error: String? = nil

    

static let shared = ProfileStore() // Singleton instance if needed globally
private init() {}

func fetchCurrentUserProfile() async {
    
    isLoading = true
    error = nil

    do {
        let user = try await supabase.auth.session.user

        let profiles: [Profile] = try await supabase
            .from("profiles")
            .select()
            .eq("id", value: user.id)
            .limit(1)
            .execute()
            .value
        
        print(profiles)

        self.profile = profiles.first
    } catch {
        print("Failed to fetch profile:", error)
        self.error = error.localizedDescription
    }

    isLoading = false
}
}

//
//  AuthManager.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import Supabase
//import Mixpanel
import SwiftUI
import Combine
import GoogleSignIn
import GoogleSignInSwift


class AuthManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding = false
    @Published var isNewUser: Bool = true
    @Published var isGuest: Bool = false // Track guest login status
    
    init() {
        Task {
                await updateAuthStatus()
                if !isAuthenticated {
                    await restoreGuestSession()
                }
            }
        }
    
    func signInWithGoogle() async {
            guard let rootViewController = UIApplication.shared.windows.first?.rootViewController else {
                print("❌ No root view controller found")
                return
            }

            do {
                let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)
                
                guard let idToken = result.user.idToken?.tokenString else {
                    print("❌ No idToken found")
                    return
                }
                
                let accessToken = result.user.accessToken.tokenString
                
                // Authenticate with Supabase
                try await supabase.auth.signInWithIdToken(
                    credentials: OpenIDConnectCredentials(
                        provider: .google,
                        idToken: idToken,
                        accessToken: accessToken
                    )
                )
                
                await updateAuthStatus()
                
                await MainActor.run {
                    
                    if let userId = supabase.auth.currentUser?.id.uuidString {
//                        Mixpanel.mainInstance().identify(distinctId: userId)
//                        
//                        Mixpanel.mainInstance().people.set(properties: [
//                            "$email": supabase.auth.currentUser?.email
//                        ])
//                        
//                        Mixpanel.mainInstance().track(event: "Signup Completed", properties: ["Method": "Email"])
                        
                        if let userId = supabase.auth.currentUser?.id.uuidString{
                            UserDefaults.standard.set(userId, forKey: userId)
                        }
                        

                    } else {
                        print("Error: No user ID found")
                    }
                }
            } catch {
                print("❌ Google Sign-In failed: \(error.localizedDescription)")
            }
        }
    
    func updateAuthStatus() async {
            do {
                let session = try await supabase.auth.session
                await MainActor.run {
                    isAuthenticated = (session.user != nil)
                }
                
                let userId = session.user.id.uuidString
                let profile = try await supabase.from("profiles").select().eq("id", value: userId).single().execute()

                                if profile.data == nil {
                                    isNewUser = true
                                } else {
                                    isNewUser = false
                                }
                            
                
            } catch {
                await MainActor.run {
                    isAuthenticated = false
                }
            }
        }
    
    
    func checkAuthStatus(completion: @escaping (Bool) -> Void) {
        Task {
            do {
                let session = try await supabase.auth.session
                await MainActor.run {
                    isAuthenticated = (session.user != nil)
                    completion(isAuthenticated && hasCompletedOnboarding)
                }
            } catch {
                await MainActor.run {
                    isAuthenticated = false
                    completion(false)
                }
            }
        }
    }
    
    func restoreGuestSession() async {
        guard !isAuthenticated else { return }
        
        if let guestID = UserDefaults.standard.string(forKey: "guestUserID") {
            print("✅ Restoring guest session for: \(guestID)")
            isGuest = true
            isAuthenticated = true
        } else {
            print("ℹ️ No guest session found, but not creating a new one automatically.")
        }
    }
    
    func startGuestSession() async {
        if isAuthenticated { return } // Prevent signing in again if already logged in

        await signInAsGuest()
    }



        /// 🔹 **Sign in as Guest**
        func signInAsGuest() async {
            do {
                let session = try await supabase.auth.signInAnonymously()
                let guestID = session.user.id.uuidString
                print("✅ Guest signed in: \(guestID)")

                UserDefaults.standard.set(guestID, forKey: "guestUserID") // Store guest ID
                isGuest = true
                isAuthenticated = true
            } catch {
                print("❌ Error signing in as guest: \(error)")
            }
        }

        /// 🔹 **Sign out (Handles Guest Logout Too)**
        func signOut() async {
            do {
                try await supabase.auth.signOut()
                await MainActor.run {
                    isAuthenticated = false
                    isNewUser = false
                    isGuest = false
                }
                
                // Remove guest session properly
                        if UserDefaults.standard.string(forKey: "guestUserID") != nil {
                            UserDefaults.standard.removeObject(forKey: "guestUserID")
                            UserDefaults.standard.synchronize()
                            print("✅ Guest session cleared")
                        }
                
                
            } catch {
                print("❌ Sign out error: \(error.localizedDescription)")
            }
        }
        
        /// 🔹 **Upgrade Guest to a Full User**
        func upgradeGuestToUser(email: String, password: String) async {
            do {
                let session = try await supabase.auth.signUp(email: email, password: password)
                let newUserID = session.user.id.uuidString

                if let oldGuestID = UserDefaults.standard.string(forKey: "guestUserID") {
                    // Move data from guest to real user
                    try await supabase
                        .from("plans")
                        .update(["profiles_id": newUserID])
                        .eq("profiles_id", value: oldGuestID)
                        .execute()

                    // Clear guest ID
                    UserDefaults.standard.removeObject(forKey: "guestUserID")
                    isGuest = false
                }

                print("✅ Guest upgraded to full user: \(newUserID)")
            } catch {
                print("❌ Error upgrading guest: \(error)")
            }
        }
        
    

    func completeOnboarding() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.hasCompletedOnboarding = true
        }
    }
    
    func discompleteOnboarding() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.hasCompletedOnboarding = false
        }
    }


}

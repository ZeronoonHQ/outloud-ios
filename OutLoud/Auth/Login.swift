//
//  Login.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import SwiftUI
import RevenueCat
import Supabase
//import Mixpanel
import AuthenticationServices
import GoogleSignIn
import GoogleSignInSwift

@available(iOS 16.0, *)
struct Login: View {
    @State private var loginEmail = ""
    @State private var loginPassword = ""
    @State private var errorMessage: String = ""
    @State private var showAlert: Bool = false
    @State private var showSuccessAlert: Bool = false
    @State private var isSecure: Bool = true
    @State private var isLoading: Bool = false
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var nav: AppNavigationManager
    @State private var navigateToHome = false
    @State private var navigateToHomeScreen = false
    @State private var navActive = false
    @EnvironmentObject var authManager: AuthManager
    @State private var navigateToRegister = false
    @EnvironmentObject var profileStore: ProfileStore
    
    var body: some View {
        ZStack {
            Color("primaryColor")
                .ignoresSafeArea()

            VStack {
                Text("Welcome Back")
                    .font(.custom("BreeSerif-Regular", size: 29))
                    .foregroundStyle(.white)
                    .padding(.bottom, 8)

                Text("Continue where you left off and stay on track.")
                    .font(.custom("BreeSerif-Regular", size: 14))
                    .foregroundStyle(.white)
                    .padding(.bottom, 50)

                // **Email Input**
                TextField("Enter Email", text: $loginEmail)
                    .disableAutocorrection(true)
                    .keyboardType(.emailAddress)
                    .foregroundStyle(Color("primaryColor"))
                    .padding(20)
                    .frame(height: 55)
                    .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 10)

                // **Password Input with Toggle**
                ZStack(alignment: .trailing) {
                    if isSecure {
                        SecureField("Password", text: $loginPassword)
                    } else {
                        TextField("Password", text: $loginPassword)
                    }

                    Button(action: {
                        isSecure.toggle()
                    }) {
                        Image(systemName: isSecure ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                            .padding()
                    }
                }
                .disableAutocorrection(true)
                .foregroundStyle(Color("primaryColor"))
                .padding(20)
                .frame(height: 55)
                .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .animation(.easeInOut(duration: 0.3), value: isSecure)

                // **Login Button**
                Button(action: {
                    if loginEmail.isEmpty || loginPassword.isEmpty {
                        errorMessage = "Both email and password are required."
                        showAlert = true
                    } else {
                        loginUser()
                    }
                }) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                            .padding()
                    } else {
                        Text("Login")
                            .font(.custom("BreeSerif-Regular", size: 20))
                            .padding(.horizontal, 110)
                            .padding(.vertical, 15)
                            .background(Color(.darkGray))
                            .foregroundStyle(.white)
                            .cornerRadius(100)
                    }
                }
                .background(
                    NavigationLink("", destination: RootContainerView(), isActive: $navActive)
                        .opacity(0)
                )
                .disabled(isLoading) // Disable while loading
                .padding(.bottom, 20)
                .alert(isPresented: $showAlert) {
                    Alert(title: Text("Login Error"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
                }
                
                Button("Continue as Guest") {
                    Task {
                        await authManager.startGuestSession()
                        loginAsGuest()
                    }
                }
                .font(.custom("BreeSerif-Regular", size: 18))
                .foregroundStyle(.white)
                .padding(.bottom, 25)
                
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.email, .fullName]
                } onCompletion: { result in
                    Task {
//                        Mixpanel.mainInstance().track(event: "Onboarding", properties: ["Step": "Initiated"])
                        await signInWithApple(result)
                    }
                }
                .signInWithAppleButtonStyle(.black)
                .frame(width: 280, height: 50)
                .cornerRadius(10)
                
                GoogleSignInButton(action: {
//                    Mixpanel.mainInstance().track(event: "Onboarding", properties: ["Step": "Initiated"])
                    Task {
                        isLoading = true
                        await authManager.signInWithGoogle()
                        isLoading = false
                        checkAndNavigate()
                    }
                })
                .background(
                    NavigationLink(destination: RootContainerView(), isActive: $navigateToHomeScreen) {
                        EmptyView()
                    })
                .frame(width: 280, height: 50)
                .cornerRadius(10)
                
                
                // **Sign Up Navigation**
                Button("Don't have an account? Sign Up here.") {
//                    navigationManager.push("Register")
                    navigateToRegister = true
                }
                .background(
                    NavigationLink(destination: Register(), isActive: $navigateToRegister){
                    EmptyView()
                }
            )
                .font(.custom("BreeSerif-Regular", size: 14))
                .foregroundStyle(.white)
            }
            .navigationBarBackButtonHidden(true)
            .background(
                NavigationLink(destination: Personalization(), isActive: $navigateToHome) {
                    EmptyView()
                })
        }
    }
    
    private func loginAsGuest() {
        isLoading = true // Start loading

        Task {
            do {
                await MainActor.run {
                    navActive = true
                    navigationManager.path.removeLast(navigationManager.path.count)
                    authManager.completeOnboarding()
                    
                    isLoading = false
                            
//                            Mixpanel.mainInstance().track(event: "Signin Completed", properties: ["Method": "Email Anonymous"])
                    
                            if let userId = supabase.auth.currentUser?.id.uuidString{
                                UserDefaults.standard.set(userId, forKey: userId)
                            }
                }

            } catch {
                let errorMessageString = (error as? LocalizedError)?.errorDescription ?? "Invalid email or password."

                print("Login error: \(errorMessageString)")

                await MainActor.run {
                    errorMessage = errorMessageString
                    showAlert = true
                    isLoading = false // Stop loading
                }
            }
        }
    }
    
    private func signInWithApple(_ result: Result<ASAuthorization, Error>) async {
        isLoading = true
        do {
            guard let credential = try result.get().credential as? ASAuthorizationAppleIDCredential else {
                print("❌ No Apple ID Credential")
                isLoading = false
                return
            }

            guard let idToken = credential.identityToken.flatMap({ String(data: $0, encoding: .utf8) }) else {
                print("❌ Invalid ID Token")
                isLoading = false
                return
            }

            let session = try await supabase.auth.signInWithIdToken(
                credentials: .init(provider: .apple, idToken: idToken)
            )
            
            let user = session.user
                        let userId = user.id
            let profile = try await supabase.from("profiles").select().eq("id", value: userId).single().execute()

            authManager.isNewUser = (profile.data == nil)
                    

            // ✅ Update authentication status, triggering view change
            await authManager.updateAuthStatus()
            
            await MainActor.run {
                            checkAndNavigate() // Navigate after successful login
                        }

            print("✅ Signed in successfully: \(session)")
            
            await MainActor.run {
                
                if let userId = supabase.auth.currentUser?.id.uuidString {
//                    Mixpanel.mainInstance().identify(distinctId: userId)
//                    
//                    Mixpanel.mainInstance().people.set(properties: [
//                        "$email": supabase.auth.currentUser?.email
//                    ])
//                    
//                    Mixpanel.mainInstance().track(event: "Signup Completed", properties: ["Method": "Email"])
                    
                    if let userId = supabase.auth.currentUser?.id.uuidString{
                        UserDefaults.standard.set(userId, forKey: userId)
                    }
                    
                } else {
                    print("Error: No user ID found")
                }
            }


        } catch {
            print("❌ Sign in error: \(error.localizedDescription)")
        }
        isLoading = false
    }
    
    private func checkAndNavigate() {
        DispatchQueue.main.async {
            if authManager.isAuthenticated {
                navigateToHomeScreen = true
            }
        }
    }

    // **User Login Function**
    private func loginUser() {
        isLoading = true // Start loading

        Task {
            do {
                let authResult = try await supabase.auth.signIn(email: loginEmail, password: loginPassword)
                let userID = authResult.user.id.uuidString
                try await Purchases.shared.logIn(userID)
                print("Login successful! User ID: \(authResult.user.id)")

                await MainActor.run {
                    navActive = true
//                    navigationManager.path.removeLast(navigationManager.path.count)
                    authManager.completeOnboarding()
                    
                    isLoading = false
                    
                    Task {
                    await profileStore.fetchCurrentUserProfile()
                    }
                    
                    nav.push(.home)
                    
                    
                    
//                            Mixpanel.mainInstance().identify(distinctId: userID)
//                            
//                            Mixpanel.mainInstance().people.set(properties: [
//                                "$email": loginEmail
//                            ])
//                            
//                            Mixpanel.mainInstance().track(event: "Signin Completed", properties: ["Method": "Email"])
                    
                            if let userId = supabase.auth.currentUser?.id.uuidString{
                                UserDefaults.standard.set(userId, forKey: userId)
                            }
                }

            } catch {
                let errorMessageString = (error as? LocalizedError)?.errorDescription ?? "Invalid email or password."

                print("Login error: \(errorMessageString)")

                await MainActor.run {
                    errorMessage = errorMessageString
                    showAlert = true
                    isLoading = false // Stop loading
                }
            }
        }
    }
}

#Preview {
    if #available(iOS 16.0, *) {
        Login()
    }
}

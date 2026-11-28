//
//  Register.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import SwiftUI
import Supabase

struct Register: View {
//    @State private var username = ""
    @State private var password = ""
    @State private var email = ""
    @State private var errorMessage: String = ""
    @State private var showAlert: Bool = false
    @State private var showSuccessAlert: Bool = false
    @State private var navigateToPersonalization = false
    @State private var navigateToLogin = false
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var authManager: AuthManager
    @State private var isLoading: Bool = false

    var body: some View {
        ZStack {
            Color("primaryColor")
                .ignoresSafeArea()

            VStack {
                Text("Create Account")
                    .font(.custom("BreeSerif-Regular", size: 29))
                    .foregroundStyle(.white)
                    .padding(.bottom, 8)

                Text("Create a clear and structured path towards your goal with OutLoud. Let’s begin")
                    .font(.custom("BreeSerif-Regular", size: 14))
                    .foregroundStyle(.white)
                    .padding(.bottom, 50)
                    .padding(.horizontal, 20)
                    .multilineTextAlignment(.center)

                // **Username Field**
//                TextField("Username", text: $username)
//                    .disableAutocorrection(true)
//                    .foregroundStyle(Color("primaryColor"))
//                    .padding(20)
//                    .frame(height: 55)
//                    .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
//                    .padding(.horizontal, 20)
//                    .padding(.bottom, 10)

                // **Email Field**
                TextField("Enter Email", text: $email)
                    .disableAutocorrection(true)
                    .keyboardType(.emailAddress)
                    .foregroundStyle(Color("primaryColor"))
                    .padding(20)
                    .frame(height: 55)
                    .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 10)

                // **Password Field**
                SecureField("Password", text: $password)
                    .disableAutocorrection(true)
                    .foregroundStyle(Color("primaryColor"))
                    .padding(20)
                    .frame(height: 55)
                    .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)

                // **Register Button**
                Button(action: {
                    registerUser()
                }) {
                    
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                            .padding()
                    } else {
                    
                    Text("Get Started")
                        .font(.custom("BreeSerif-Regular", size: 20))
                        .padding(.horizontal, 110)
                        .padding(.vertical, 15)
                        .background(Color(.darkGray))
                        .foregroundStyle(.white)
                        .cornerRadius(100)
                        .padding(.bottom, 20)
                    
                }
                }
                .disabled(isLoading)
                .alert(isPresented: $showAlert) {
                    Alert(
                        title: Text("Sign Up Error"),
                        message: Text(errorMessage),
                        dismissButton: .default(Text("TRY AGAIN!")) {
                            
                        }
                    )
                }
                
                Button("Continue as Guest") {
                    Task {
                        await authManager.startGuestSession()
                        await RegisterAsGuest()
                    }
                }
                .font(.custom("BreeSerif-Regular", size: 18))
                .foregroundStyle(.white)
                .padding(.bottom, 25)


                // **Already Have an Account?**
                Button("Already have an account? Sign In here.") {
                    // Navigate to the Login screen directly
//                    navigateToPersonalization = false
                    navigateToLogin = true
                }
                .background(
                    NavigationLink(destination: Login(), isActive: $navigateToLogin){
                    EmptyView()
                }
            )
                .font(.custom("BreeSerif-Regular", size: 14))
                .foregroundStyle(.white)
            }
            .navigationBarBackButtonHidden(true)
            .background(
                NavigationLink(destination: OnboardingView(), isActive: $navigateToPersonalization) {
                    EmptyView()
                }
            )
        }
    }

private func RegisterAsGuest() async {
    isLoading = true
    authManager.discompleteOnboarding()
//    Mixpanel.mainInstance().track(event: "Onboarding", properties: ["Step": "RegisterButtonInitiated"])
    Task {
        do {
            await MainActor.run {
                navigateToPersonalization = true
                navigationManager.path.removeLast(navigationManager.path.count)
                
                isLoading = false
                
                if let userId = supabase.auth.currentUser?.id.uuidString {
//                    Mixpanel.mainInstance().identify(distinctId: userId)
                    
//                    Mixpanel.mainInstance().people.set(properties: [
//                        "$email": email
//                    ])
                    
//                    Mixpanel.mainInstance().track(event: "Guest Signup Completed", properties: ["Method": "Email"])
                    
                    if let userId = supabase.auth.currentUser?.id.uuidString{
                        UserDefaults.standard.set(userId, forKey: userId)
                    }
                    
                } else {
                    print("Error: No user ID found")
                }
            }
        } catch {
            let errorMessageString = (error as? LocalizedError)?.errorDescription ?? "An unknown error occurred."
            print("Sign up error: \(errorMessageString)")

            await MainActor.run {
                errorMessage = errorMessageString
                showAlert = true
                isLoading = false
            }
        }
    }
}


    // **User Registration Logic**
    private func registerUser() {
        
        isLoading = true
        
        authManager.discompleteOnboarding()
        
//        Mixpanel.mainInstance().track(event: "Onboarding", properties: ["Step": "RegisterButtonInitiated"])
        
        Task {
            do {
//                let userData: [String: AnyJSON] = ["username": .string(username)]
                let authResult = try await supabase.auth.signUp(
                    email: email,
                    password: password
//                    data: userData
                )
                
                print("Sign up successful! User ID: \(authResult.user.id)")
                
                

                // Navigate directly to Personalization view after successful registration
                await MainActor.run {
                    navigateToPersonalization = true
                    navigationManager.path.removeLast(navigationManager.path.count)
                    
                    isLoading = false
                    
                    if let userId = supabase.auth.currentUser?.id.uuidString {  // Convert UUID to String
//                        Mixpanel.mainInstance().identify(distinctId: userId)
//                        
//                        Mixpanel.mainInstance().people.set(properties: [
////                            "$name": username,
//                            "$email": email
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
                let errorMessageString = (error as? LocalizedError)?.errorDescription ?? "An unknown error occurred."
                print("Sign up error: \(errorMessageString)")

                await MainActor.run {
                    errorMessage = errorMessageString
                    showAlert = true
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    Register()
}

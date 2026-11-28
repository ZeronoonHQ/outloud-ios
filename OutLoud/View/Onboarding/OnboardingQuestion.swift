import Supabase
import SwiftUI
//import Mixpanel

struct OnboardingQuestion: View {
    @State private var userName = ""
    @State private var showWelcome = false
    @State private var isUsernameAvailable: Bool? = nil
    @State private var isChecking = false
    @State private var navigateToPersonalization = false
    @State private var isUpdating = false
    

    var body: some View {
        ZStack {
            Color("primaryColor").ignoresSafeArea()

            if navigateToPersonalization {
                Personalization()
            } else {
                VStack(spacing: 20) {
                    if !showWelcome {
                        OnboardingTitle(text: "Create your personal username")

                        VStack(spacing: 5) {
                            TextField("Pick a unique nickname", text: $userName)
                                .disableAutocorrection(true)
                                .keyboardType(.default)
                                .foregroundStyle(Color("primaryColor"))
                                .padding()
                                .frame(height: 55)
                                .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
                                .padding(.horizontal, 30)
                                .onChange(of: userName) { _ in
                                    isUsernameAvailable = nil
                                }

                            if let available = isUsernameAvailable {
                                Text(available ? "✅ Username is available" : "❌ Username is already taken")
                                    .font(.custom("BreeSerif-Regular", size: 15))
                                    .foregroundColor(available ? .green : .red)
                                    .padding(.horizontal)
                                    .padding(.top, 15)
                            }
                        }

                        Spacer()

                        Button(action: {
                            Task {
                                await checkUsernameAndProceed()
                            }
                        }) {
                            if isChecking || isUpdating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .frame(maxWidth: .infinity, minHeight: 60)
                                    .background(Color.gray)
                                    .clipShape(RoundedRectangle(cornerRadius: 15))
                                    .padding(.horizontal, 20)
                            } else {
                                Text("Continue")
                                    .frame(maxWidth: .infinity, minHeight: 60)
                                    .background(canContinue ? Color("LightPrimary") : Color.gray)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 15))
                                    .padding(.horizontal, 20)
                            }
                        }
                        .disabled(!canContinue)
                    } else {
                        OnboardingTitle(text: "Nice to meet you, \(userName)!")
                            .multilineTextAlignment(.center)
                            .opacity(showWelcome ? 1 : 0)
                            .scaleEffect(showWelcome ? 1 : 0.95)
                            .transition(.opacity.combined(with: .scale))
                    }
                }
                .padding(.top, 50)
                .navigationBarBackButtonHidden(true) // Hides the back button
            }
        }
    }

    /// Determine if the user can proceed
    private var canContinue: Bool {
        return !userName.isEmpty && !isChecking
    }

    /// Check if the username is available and update it if so
    private func checkUsernameAndProceed() async {
        guard !userName.isEmpty else { return }

        isChecking = true
        isUsernameAvailable = nil

        do {
            let result = try await supabase
                .from("profiles")
                .select("username")
                .eq("username", value: userName)
                .execute()

            DispatchQueue.main.async {
                do {
                    // Decode JSON data into an array
                    let decodedData = try JSONSerialization.jsonObject(with: result.data, options: []) as? [[String: Any]]
                    
                    print("Username checked:", userName)
                    print("Decoded Data:", decodedData ?? [])

                    if let decodedData = decodedData, !decodedData.isEmpty {
                        isUsernameAvailable = false // Username exists, so it's taken
                    } else {
                        isUsernameAvailable = true // No results, so it's available
                        Task {
                            await updateUsernameAndNavigate()
                        }
                    }
                } catch {
                    print("Error decoding JSON:", error)
                    isUsernameAvailable = nil
                }
                
                isChecking = false
            }


        } catch {
            print("Error checking username:", error)
            DispatchQueue.main.async {
                isUsernameAvailable = nil
                isChecking = false
            }
        }
    }

    /// Update username in Supabase and navigate to `Personalization()`
    private func updateUsernameAndNavigate() async {
        guard isUsernameAvailable == true else { return }

        isUpdating = true
        do {
            let userId = try supabase.auth.session.user.id

            try await supabase
                .from("profiles")
                .update(["username": userName])
                .eq("id", value: userId)
                .execute()

            DispatchQueue.main.async {
                showWelcome = true
//                Mixpanel.mainInstance().track(event: "Onboarding", properties: ["Step": "OnboardingNameComplete"])

                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    navigateToPersonalization = true
                }
            }
        } catch {
            print("Error updating username:", error)
            DispatchQueue.main.async {
                isUsernameAvailable = false
            }
        }
        isUpdating = false
    }
}

struct OnboardingTitle: View {
    var text: String

    var body: some View {
        Text(text)
            .font(.custom("BreeSerif-Regular", size: 29))
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .multilineTextAlignment(.center)
    }
}

#Preview {
    OnboardingQuestion()
}

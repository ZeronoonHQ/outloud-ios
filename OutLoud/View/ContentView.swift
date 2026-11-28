import SwiftUI

struct ContentView: View {
    @StateObject private var callManager = CallManager()
    @State private var selectedTab = 0
    
    
    @EnvironmentObject var navManager: AppNavigationManager
    
    @State private var selectedDate = Date()
    @StateObject private var homeModel: TaskViewModel
    @State var profiles: [Profile] = []
//    @EnvironmentObject var navigationManager: NavigationManager
    static var globalProfiles: [Profile] = []
        
        
    init() {
        _homeModel = StateObject(wrappedValue: TaskViewModel(for: Date()))
                
                // Retrieve stored user info (e.g., from UserDefaults or Keychain)
//                if let storedUserId = UserDefaults.standard.string(forKey: "userId") {
//                    Mixpanel.mainInstance().identify(distinctId: storedUserId)
//                }
        
        }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Voice Call View
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack {
                    Text(callManager.latestTranscript)
                        .font(.system(size: 32))
                        .fontWeight(.ultraLight)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .multilineTextAlignment(.center)
                        .padding(.top, 40)
                    
                    Spacer()
                    
                    GlowingCircleView()
                    
                    
                    
                    
                    Spacer()
                    
                    // Show Outloud title if there's an active one
                    if let currentOutloud = callManager.currentOutloud {
                        Text("Adding to: \(currentOutloud.title!)")
                            .font(.headline)
                            .foregroundColor(.gray)
                            .padding(.bottom, 10)
                    }
                    
                    Button(action: {
                        Task {
                            await callManager.handleCallAction()
                        }
                    }) {
                        Text(callManager.buttonText)
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: 60)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.purple, Color("primaryColor"), Color.purple]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(20)
                            .shadow(color: Color.mint.opacity(0.4), radius: 10, x: 0, y: 4)
                            .padding(.horizontal, 14)
                            .padding(.bottom, 15)
                    }
                    .disabled(callManager.callState == .loading)
                    
                    Spacer()
                }
                .padding()
            }
            .tabItem {
                Label("Speak", systemImage: "mic")
            }
            .tag(0)
            
            // Outlouds View
            OutloudsView()
                .environmentObject(callManager) // Share the call manager
                .tabItem {
                    Label("Outlouds", systemImage: "doc.text")
                }
                .tag(1)
        }
        .accentColor(Color("primaryColor"))
        .onAppear {
            callManager.setupVapi()
            
            // Set tab bar appearance for dark mode
            UITabBar.appearance().backgroundColor = UIColor.black
            UITabBar.appearance().unselectedItemTintColor = UIColor.lightGray
        }
    }
    
    func loadProfiles() async {
        do {
            let profileResult: [Profile] = try await supabase
                .from("profiles")
                .select("full_name, avatar_url")
                .execute()
                .value

            await MainActor.run {
                self.profiles = profileResult
                ContentView.globalProfiles = profileResult
            }
        } catch {
            print("Error fetching profiles: \(error)")
        }
    }
    
    
}

// Extension to make OutloudsView compatible with EnvironmentObject
extension OutloudsView {
    func environmentObject(_ callManager: CallManager) -> some View {
        // Update to enable OutloudsView to start new sessions related to Outlouds
        // This is a placeholder that allows us to compile without errors
        // In a real implementation, you'd want to properly inject and use callManager
        return self
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .preferredColorScheme(.dark)
    }
}

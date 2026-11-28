//
//  Settings.swift
//  OutLoud
//
//  Created by Fort on 19/05/2025.
//

import SwiftUI
import RevenueCat
import Supabase
import RevenueCatUI
import SuperwallKit

@available(iOS 16.0, *)
struct SettingsView: View {
    @State private var isAuthenticated = false
    @EnvironmentObject var navigationManager: NavigationManager
    @State private var notUsed = false
    

    var body: some View {
        NavigationStack {
            if isAuthenticated {
                SettingsContent(showSettingsModal: $notUsed)
            } else {
                UnauthenticatedView()
                    .onAppear {
//                        navigationManager.resetToLogin()
                    }
            }
        }
        .task {
            await checkAuthenticationStatus()
        }
    }

    private func checkAuthenticationStatus() async {
        do {
            let session = try await supabase.auth.session
            await MainActor.run {
                isAuthenticated = (session.user != nil)
            }
        } catch {
            print("Error checking authentication: \(error.localizedDescription)")
            isAuthenticated = false
        }
    }
}

@available(iOS 16.0, *)
struct SettingsContent: View {
    @State private var isPro = false
    @State private var showPaywall = false
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var authManager: AuthManager
    @State private var navOut = false
    @Binding var showSettingsModal: Bool
    
    var body: some View {
        
        ZStack{
            
            Color.black
            
            VStack(spacing: 20) {
                //            UserProfileSection()
                
                if !isPro {
                    ProUpgradeSection(showPaywall: $showPaywall)
                }
                
                if isPro {
                    ProUserSection()
                }
                
                MenuLinks(showSettingsModal: $showSettingsModal)
                
                
                Button(action: {
                    
                    showSettingsModal.toggle()
                    
                    Task {
                        await authManager.signOut()
                                           ContentView.globalProfiles = []
                        
                        await MainActor.run {
                            //                        navigationManager.push("Login")
                            //                                navOut = true
                        }
                    }
                    
                }) {
                    Text("Log Out")
                        .foregroundColor(.red)
                        .fontWeight(.medium)
                }
                .background(NavigationLink("", destination: Login(), isActive: $navOut))
                
                HStack(spacing: 15){
                    
                    Link("Privacy Policy", destination: AppConfig.privacyPolicyURL)
                        .settingsLinkStyle()
                    
                    Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula")!)
                        .settingsLinkStyle()
                    
                }.padding(.top, 20)
                
                
                
                
            }
            .padding()
            .frame(maxWidth: .infinity)
            .task {
                isPro = await isProUser()
            }
            .fullScreenCover(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private func isProUser() async -> Bool {
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            return customerInfo.entitlements.all["pro"]?.isActive ?? false
        } catch {
            print("Error fetching subscription status: \(error.localizedDescription)")
            return false
        }
    }
}

//struct UserProfileSection: View {
//    var body: some View {
//        ForEach(Home.globalProfiles) { profile in
//            VStack {
//                if let url = URL(string: profile.display_image) {
//                    AsyncImage(url: url) { image in
//                        image.resizable()
//                    } placeholder: {
//                        Image(systemName: "person.fill")
//                            .resizable()
//                            .foregroundStyle(.gray)
//                    }
//                    .frame(width: 60, height: 60)
//                    .clipShape(Circle())
//                } else {
//                    Image(systemName: "person.fill")
//                        .resizable()
//                        .frame(width: 60, height: 60)
//                        .clipShape(Circle())
//                }
//                Text(profile.username)
//                    .font(.custom("BreeSerif-Regular", size: 20))
//                    .foregroundColor(Color("primaryColor"))
//                
//                Text(profile.email ?? "Guest User")
//                    .font(.custom("BreeSerif-Regular", size: 13))
//                    .foregroundColor(Color("primaryColor").opacity(0.7))
//                
//
//            }.padding(.top, 15)
//        }
//    }
//}

struct ProUpgradeSection: View {
    @Binding var showPaywall: Bool

    var body: some View {
        ZStack {
                RoundedRectangle(cornerRadius: 21)
                    .frame(height: 125.35)
                    .padding()
                    .foregroundStyle(.lightPrimary.opacity(0.1))
                HStack {
                    VStack(alignment: .leading) {
                        Text("Go Pro")
                            .font(.custom("BreeSerif-Regular", size: 20))
                            .foregroundStyle(.white)
                            .padding(.bottom, 2)
                        Text("Get access to exclusive features by going pro today!")
                            .font(.custom("BreeSerif-Regular", size: 15))
                            .foregroundStyle(.white)
                    }
                    Button("Go Pro") {
                        Superwall.shared.register(placement: "campaign_trigger")
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(50)
                        }
    }
}


struct ProUserSection: View {

    var body: some View {
        ZStack {
                RoundedRectangle(cornerRadius: 21)
                    .frame(height: 125.35)
                    .padding()
                    .foregroundStyle(.lightPrimary.opacity(0.1))
                HStack {
                    
                    Image(systemName: "crown")
                        .resizable()
                        .frame(width: 50, height: 40, alignment: .leading)
                        .foregroundStyle(Color("First"))
                        .padding(.trailing, 15)
                    
                    VStack(alignment: .leading) {
                        Text("You Are a Pro User")
                            .font(.custom("BreeSerif-Regular", size: 20))
                            .foregroundStyle(Color("First"))
                            .padding(.bottom, 2)
                        Text("Thank You For Supporting OutLoud")
                            .font(.custom("BreeSerif-Regular", size: 15))
                            .foregroundStyle(Color("First"))
                    }
                }
                .padding(50)
                        }
    }
}


struct MenuLinks: View {
    @EnvironmentObject var navigationManager: NavigationManager
    @Binding var showSettingsModal: Bool
    @EnvironmentObject var nav: AppNavigationManager
    
    private let menuItems: [(title: String, icon: String, destination: String)] = [
        ("Support & Feedback", "envelope", "SupportView"),
        ("Settings", "gearshape", ".settingsPage"),
        ("Account Details", "person", ".editProfile")
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: 25)
                    .frame(width: geometry.size.width * 0.9, height: 235)
                    .foregroundStyle(.lightPrimary.opacity(0.1))
                
                VStack(spacing: 10) {
                    ForEach(menuItems, id: \.title) { item in
                        Button(action: {
                            
                            
                            
                            if item.title == "Support & Feedback" {
                                sendEmail(to: "Info@Zeronoon.com")
                            } else if item.title == "Account Details" {
                                nav.push(.editProfile)
                                
                            } else {
                                nav.push(.settingsPage)
                            }
                            
                            showSettingsModal.toggle()
                        }) {
                            menuRow(item: item, width: geometry.size.width)
                        }
                    }
                }
                .padding(.horizontal, 50)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func menuRow(item: (title: String, icon: String, destination: String), width: CGFloat) -> some View {
        VStack {
            HStack {
                Image(systemName: item.icon)
                    .foregroundStyle(Color.black)
                    .frame(width: 35, height: 35)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 25))
                    .padding(.trailing, 8)
                
                Text(item.title)
                    .foregroundStyle(Color.white)
                    .font(.custom("BreeSerif-Regular", size: 15))
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .foregroundStyle(Color.white)
                    
            }
            .padding(.vertical, 8)
            .padding(.bottom, 0)

            Divider().overlay(Color.lightPrimary)
                .padding(.top, 0)
                .frame(width: width * 0.7, height: 1)
        }
    }

    
    private func sendEmail(to email: String) {
        let subject = "Support Request"
        let body = "Hello, I need support with..."
        let emailString = "mailto:\(email)?subject=\(subject)&body=\(body)"
        
        if let url = URL(string: emailString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            // Show an alert if mail app is not set up
            print("Mail app is not available.")
        }
    }

}





struct SupportView: View {
    var body: some View {
        Text("Support Page")
            .navigationTitle("Support & Feedback")
    }
}


extension View {
    func settingsLinkStyle() -> some View {
        self.font(.system(size: 10))
            .foregroundColor(.gray)
            .fontWeight(.medium)
    }
}

struct CustomButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(Color.red)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .padding(.horizontal)
        }
    }
}

struct UnauthenticatedView: View {
    var body: some View {
        VStack {
            Text("Please log in to access the settings.")
                .font(.headline)
                .foregroundColor(.red)
        }
    }
}

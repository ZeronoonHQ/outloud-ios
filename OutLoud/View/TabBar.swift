//
//  TabBar.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import SwiftUI

struct DarkModeTabBar: View {
//    @State private var selectedTab = 0
    @EnvironmentObject var navManager: AppNavigationManager
    
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.ignoresSafeArea()

            TabContent(selectedTab: navManager.selectedTab)

            VStack(spacing: 0) {
                Spacer()

                HStack(spacing: 0) {
                    TabBarButton(iconName: "circle", title: "Home",
                                 isSelected: navManager.selectedTab == 0,
                                 action: { navManager.goToHome() })

                    TabBarButton(iconName: "list.bullet.indent", title: "Outlouds",
                                 isSelected: navManager.selectedTab == 1,
                                 action: { navManager.goToOutlouds() })

//                    TabBarButton(iconName: "trophy", title: "Leaderboard",
//                                 isSelected: navManager.selectedTab == 2,
//                                 action: { navManager.goToLeaderboard() })

                    TabBarButton(iconName: "person", title: "Profile",
                                 isSelected: navManager.selectedTab == 3,
                                 specialColor: Color.purple.opacity(0.6),
                                 action: { navManager.goToProfile() })
                }
                .padding(.top, 8)
                .background(Color.black)
            }
        }
    }

}

// Content view that changes based on selected tab
struct TabContent: View {
    let selectedTab: Int
    
    var body: some View {
        ZStack {
            // Background for all views
            Color.black.ignoresSafeArea()
//            Color.black.edgesIgnoringSafeArea(.all)
            
            // Display content based on selected tab
            switch selectedTab {
            case 0:
                ContentView()
            case 1:
                OutloudsView()
            case 2:
                LeaderboardView()
            case 3:
                ProfileView()
            default:
                HomeView()
            }
        }
    }
}

// Tab button component
struct TabBarButton: View {
    let iconName: String
    let title: String
    let isSelected: Bool
    var specialColor: Color? = nil
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected && specialColor != nil {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [Color.purple, Color("primaryColor"), Color.purple]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 36, height: 36)
                    }
                    
                    Image(systemName: iconName)
                        .font(.system(size: 22))
                        .foregroundColor(isSelected ? .white : .gray)
                }
                
                Text(title)
                    .font(.system(size: 12))
                    .foregroundColor(isSelected ? .white : .gray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }
}

// Example content views for each tab
struct HomeView: View {
    var body: some View {
        VStack {
            Text("Home")
                .font(.largeTitle)
                .foregroundColor(.white)
                .padding()
            
            Text("Welcome to OutLoud")
                .foregroundColor(.gray)
        }
    }
}

struct BlocksView: View {
    var body: some View {
        VStack {
            Text("Blocks")
                .font(.largeTitle)
                .foregroundColor(.white)
                .padding()
            
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 16) {
                    ForEach(1...10, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 150)
                            .overlay(
                                Text("Block \(index)")
                                    .foregroundColor(.white)
                            )
                    }
                }
                .padding()
            }
        }
    }
}

struct LeaderboardView: View {
    var body: some View {
        VStack {
            Text("Leaderboard")
                .font(.largeTitle)
                .foregroundColor(.white)
                .padding()
            
            List(1...15, id: \.self) { index in
                HStack {
                    Text("#\(index)")
                        .foregroundColor(.gray)
                        .frame(width: 40)
                    
                    Circle()
                        .fill(Color.gray.opacity(0.5))
                        .frame(width: 40, height: 40)
                    
                    Text("User \(index)")
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("\(1000 - (index * 50)) pts")
                        .foregroundColor(.green)
                }
                .listRowBackground(Color.black)
            }
            .listStyle(PlainListStyle())
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject var profileStore: ProfileStore
    @State var showSettingsModal = false
    @State private var newDisplayName = ""
    @Environment(\.presentationMode) var presentationMode
    
    
    var body: some View {
        VStack(spacing: 20) {
            
            let avatarUrl = profileStore.profile?.avatarUrl

                return VStack(spacing: 20) {
                    
                    Spacer()
                    
                    if let avatarUrl, let url = URL(string: avatarUrl) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 120, height: 120)
                                .clipShape(Circle())
                        } placeholder: {
                            ProgressView()
                                .frame(width: 120, height: 120)
                        }
                        .padding(.top, 40)
                    } else {
                        Circle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 120, height: 120)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.white)
                            )
                            .padding(.top, 40)
                    }

                    Text(profileStore.profile?.fullName ?? "User")
                        .font(.title)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    settingsButton
                    
                    Spacer()
                    
                }
            
            
        }
    }
    
    
    
    private var settingsButton: some View {
            
        
        Button(action: {
            showSettingsModal.toggle()
        }) {
            Text("View Settings")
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
                .sheet(isPresented: $showSettingsModal) {
                    SettingsContent(showSettingsModal: $showSettingsModal)
                        .presentationDragIndicator(.visible)
                        .presentationDetents([.fraction(0.9), .large])
                        .presentationCornerRadius(50)
                }
        }
        

        
        }
    
}

#Preview {
    DarkModeTabBar()
}


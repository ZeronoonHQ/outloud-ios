//
//  SplashScreen.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import SwiftUI

struct SplashScreen: View {
    @State private var isActive = false
    @EnvironmentObject var nav: AppNavigationManager
    @EnvironmentObject var authManager: AuthManager
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 20) {
                Image("logo")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.green)

                Text("OutLoud")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text("Speak Freely. Think Clearly.")
                    .foregroundColor(.gray)
                    .font(.subheadline)
            }
            .opacity(isActive ? 0 : 1)
            .animation(.easeOut(duration: 0.8), value: isActive)
        }
        .onAppear {
            // Delay before transitioning (e.g., to RootContainerView)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    isActive = true
                }
                // TODO: Navigate to the main app view here
                // e.g., update a navigation state or root view
            }
        } .onAppear {
            isActive = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                authManager.checkAuthStatus { isAuthenticated in
                    if isAuthenticated {
                        nav.goToHome()
                    } else {
                        nav.push(.login)
                    }
                }
            }
        }
    }

}

#Preview {
    SplashScreen()
}

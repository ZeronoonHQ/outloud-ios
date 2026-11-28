//
//  NavigationManager.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import Foundation
import SwiftUI

class NavigationManager: ObservableObject {
@Published var path = NavigationPath()

    
    
func navigate(to route: AppRoute) {
    path.append(route)
}

func goBack() {
    path.removeLast()
}

func popToRoot() {
    
    path.removeLast(path.count)
}
    
    
    
}

class AppNavigationManager: ObservableObject {
@Published var selectedTab: Int = 0
@Published var path = NavigationPath()


    func goToHome() { selectedTab = 0 }
    func goToOutlouds() { selectedTab = 1 }
    func goToLeaderboard() { selectedTab = 2 }
    func goToProfile() { selectedTab = 3 }
    
    
    func goToTab(index: Int) { selectedTab = index }


    func push(_ route: AppRoute) {
        path.append(route)
    }

    func goBack() {
        if !path.isEmpty {
            path.removeLast()
        }
    }

    func popToRoot() {
        path.removeLast(path.count)
    }
    
    func smartNavigate(to route: AppRoute) {
    switch route {
    case .settings:
    if selectedTab != 3 {
    goToTab(index: 3)
    }
    default:
    push(route)
    }
    } 
    
}


enum AppRoute: Hashable {
case home
case settings
case settingsPage
case login
case editProfile
}



struct CircularProgressViewStyle: ProgressViewStyle {
func makeBody(configuration: Configuration) -> some View {
ZStack {
Circle()
.stroke(Color.gray.opacity(0.2), lineWidth: 6)
.frame(width: 40, height: 40)

        Circle()
            .trim(from: 0.0, to: 0.7)
            .stroke(
                AngularGradient(gradient: Gradient(colors: [.green, .white]), center: .center),
                style: StrokeStyle(lineWidth: 6, lineCap: .round)
            )
            .rotationEffect(.degrees(configuration.fractionCompleted ?? 0))
            .frame(width: 40, height: 40)
            .rotationEffect(.degrees(360))
            .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: UUID())
    }
}
}


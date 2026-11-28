//
//  OutLoudApp.swift
//  OutLoud
//
//  Created by Fort on 15/05/2025.
//

import SwiftUI
import Supabase
import SuperwallKit
import RevenueCat


@main
struct OutLoudApp: App {
    // MARK: - App Delegates & Managers
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    @StateObject private var nav = AppNavigationManager()
    @StateObject private var navigationManager = NavigationManager()
    @StateObject private var authManager = AuthManager()
    
    @StateObject private var profileStore = ProfileStore.shared
    
    let purchaseController = RCPurchaseController()

    // MARK: - Init
    init() {
        configureRevenueCat()
        configureSuperwall()
    }

    // MARK: - Body
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $nav.path) {
                if authManager.hasCompletedOnboarding == true {
                    RootContainerView()
                        .environmentObject(nav)
                        .navigationDestination(for: AppRoute.self) { route in
                            switch route {
                            case .home, .settings:
                                RootContainerView()
                            case .login:
                                Login()
                            case .settingsPage:
                                SettingsPage()
                            case .editProfile:
                                EditProfile()
                            }
                        }
                } else {
                    RootContainerView()
                }
            }.navigationBarBackButtonHidden()
            .environmentObject(nav)
            .environmentObject(authManager)
            .environmentObject(profileStore)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EmptyView()
                }
            }
            .onAppear {
//                AppsFlyerLib.shared().start()
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    purchaseController.syncSubscriptionStatus()
                }
            }
        }
    }

    // MARK: - Configurations
    private func configureSuperwall() {
        Superwall.configure(
            
            apiKey: AppConfig.superwallAPIKey,
            purchaseController: purchaseController
        )
    }

    
}

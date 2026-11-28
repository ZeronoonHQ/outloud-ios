//
//  RootContainerView.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import SwiftUI

struct RootContainerView: View {
    @EnvironmentObject var nav: AppNavigationManager
    @EnvironmentObject var profileStore: ProfileStore
    
    var body: some View {
        ZStack {
            TabContent(selectedTab: nav.selectedTab)

            VStack {
                Spacer()
                DarkModeTabBar()

            }
        }.onAppear{
            Task {
              await profileStore.fetchCurrentUserProfile()
            }
        }
    }

}

#Preview {
    RootContainerView()
}

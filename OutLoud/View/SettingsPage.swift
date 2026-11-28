//
//  SettingsPage.swift
//  OutLoud
//
//  Created by Fort on 19/05/2025.
//

import SwiftUI
import RevenueCatUI

struct SettingsPage: View {
    @EnvironmentObject var navigationManager: NavigationManager
    @Environment(\.presentationMode) var presentationMode
    @State private var notificationsEnabled = false
    @State private var isCustomerCenterPresented = false
    
    
    private let menuItems: [(title: String, icon: String, destination: String)] = [
        ("Manage Subscription", "calendar", ""),
        ("Report an Issue", "ladybug", "Plans")
    ]
    
    var body: some View {
        
        GeometryReader { geometry in

                
            VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        backButton
                        Spacer()
                    }
                    .padding(.horizontal, 0)
                    .padding(.top, 10)
                    .padding(.bottom, 50)
                    
                    Text("SETTINGS")
                        .font(.custom("BreeSerif-Regular", size: 17))
                        .foregroundStyle(Color.black.opacity(0.7))
                        .padding(.top, 20)
                        .padding(.bottom, 10)
                
            
            
                    ForEach(menuItems, id: \.title) { item in
                        Button(action: {
                            if item.title == "Report an Issue" {
                                sendEmail(to: "Info@Zeronoon.com")
                            } else if item.title == "Manage Subscription" {
                                self.isCustomerCenterPresented = true
                            } else {
//                                navigationManager.path = NavigationPath(["Profile"])
//                                navigationManager.push(item.destination)
                            }
                        }) {
                            menuRow(item: item, width: geometry.size.width)
                        }
                    }.padding(.bottom)
                HStack{
                    
                    Text("Enable Push Notifications")
                        .font(.headline)
                        .foregroundStyle(.white).padding(.leading, 25)
                    
                    Toggle(isOn: $notificationsEnabled) {
                        Text("")
                        
                    }.padding()
                        .padding(5)
                    //                    .toggleStyle(SymbolToggleStyle(systemImage: "bell.badge", activeColor: Color("primaryColor")))
                    //                    .onChange(of: notificationsEnabled) { newValue in
                    //                        if newValue {
                    //                            OneSignal.Notifications.requestPermission({ accepted in
                    //                                print("User accepted notifications: \(accepted)")
                    //                            }, fallbackToSettings: true)
                    //                        }
                    //                    }}
                }.background(RoundedRectangle(cornerRadius: 10).fill(Color.black.opacity(0.9)))
//
                
            }.navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        EmptyView()
                    }
                }
                .padding(.horizontal, 30)
                .sheet(isPresented: $isCustomerCenterPresented) {
                        CustomerCenterView()
                    }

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
    
    private var backButton: some View {
        VStack(alignment: .leading) {
            Button(action: { presentationMode.wrappedValue.dismiss() }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.white)
                    .padding()
                    .background(Circle().fill(Color("primaryColor").opacity(0.3)))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private func menuRow(item: (title: String, icon: String, destination: String), width: CGFloat) -> some View {
        VStack {
            HStack {
                Image(systemName: item.icon)
                    .foregroundStyle(Color.black)
                    .frame(width: 35, height: 35)
                    .background(Color("primaryColor").opacity(0.3))
                    .clipShape(RoundedRectangle(cornerRadius: 25))
                    .padding(.trailing, 8)
                
                Text(item.title)
                    .foregroundStyle(Color.black)
                    .font(.custom("BreeSerif-Regular", size: 15))
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .foregroundStyle(Color.black)
                    
            }
            .padding(.vertical, 8)
            .padding(.bottom, 0)

            Divider().overlay(Color.lightPrimary)
                .padding(.top, 0)
                .frame(width: width * 0.7, height: 1)
        }
    }
}

#Preview {
    SettingsPage()
}

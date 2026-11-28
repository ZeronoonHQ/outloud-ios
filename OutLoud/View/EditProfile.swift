//
//  EditProfile.swift
//  OutLoud
//
//  Created by Fort on 19/05/2025.
//

import Foundation
import SwiftUI
import Supabase
import PhotosUI

struct EditProfile: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var nav: AppNavigationManager
    @State private var showEditSheet = false
    @State private var selectedField: String = ""
    @State private var selectedValue: String = ""
    @State private var isSaving = false
    @State private var profile: Profile? = ContentView.globalProfiles[0]
    @State private var showDeleteConfirmation = false
    @State private var deleteConfirmationText = ""
    @State private var selectedItem: PhotosPickerItem? // Image Picker
    @State private var selectedImage: UIImage?
    @State private var isUploading = false
    @EnvironmentObject var navigationManager: NavigationManager
    let placeholderImage = "https://img.freepik.com/free-vector/user-circles-set_78370-4704.jpg?t=st=1741084577~exp=1741088177~hmac=90ed573824b32da7f803e5f8fabf1055d3432006f574f0943852f87102eef354&w=1480"
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                backButton
                Spacer()
            }
            .padding(.horizontal, 0)
            .padding(.top, 2)
            .padding(.bottom, 50)
            
            if let profile = profile {
                // Profile Image & Actions
                HStack {
                    AsyncImage(url: URL(string: profile.avatarUrl ?? "")) { image in
                        image.resizable()
                    } placeholder: {
                        Image(systemName: "person.fill")
                            .resizable()
                            .foregroundStyle(.gray)
                    }
                    .frame(width: 60, height: 60)
                    .clipShape(Circle())
                    
                    Spacer()
                    
                
                        
                        HStack(spacing: 10) {
                                                PhotosPicker(selection: $selectedItem, matching: .images, photoLibrary: .shared()) {
                                                    ProfileActionButton(title: "Edit Photo", color: .black.opacity(0.1))
                                                }
                                                .onChange(of: selectedItem) { _ in
                                                    loadImage()
                                                }
                                                
                                                Button(action: removeDisplayImage) {
                                                    ProfileActionButton(title: "Remove", color: .red.opacity(0.2), textColor: .red)
                                                }
                                            }
                                        }
                                        .padding(.top, 20)

                    
                
                
                Divider().overlay(Color.lightPrimary)
                
                // Personal Details Section
                SectionHeader(title: "PERSONAL DETAILS")
                
                ProfileDetailRow(title: "Display Name", value: profile.fullName ?? "", onEdit: {
                    showEditSheet = true
                    selectedField = "username"
                    selectedValue = profile.fullName ?? ""
                })
                
                ProfileDetailRow(title: "Password", value: "********", onEdit: {
                    showEditSheet = true
                    selectedField = "password"
                    selectedValue = ""
                })
                
                
//                ProfileDetailRow(title: "Email Address", value: profile.email ?? "Guest User", onEdit: {
//                    showEditSheet = true
//                    selectedField = "email"
//                    selectedValue = profile.email ?? "Guest User"
//                })
                
                // Other Section
                SectionHeader(title: "OTHER")
                
                Button(action: {showDeleteConfirmation = true}){
                    HStack {
                        Text("Delete Account")
                            .font(.custom("BreeSerif-Regular", size: 15))
                            .foregroundStyle(Color.black)
                        
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Color.black)
                    }
                    .padding(.vertical, 8)
                }
            } else {
                ProgressView("Loading Profile...")
//                    .onAppear { fetchProfile() }
            }
        }
        .padding(.horizontal, 30)
        .sheet(isPresented: $showEditSheet) {
            EditSheet(field: selectedField, value: $selectedValue, isSaving: $isSaving) { newValue in
                updateProfile(field: selectedField, value: newValue)
            }
            .presentationDragIndicator(.visible)
            .presentationDetents([.fraction(0.5), .fraction(0.7)])
            .presentationCornerRadius(50)
        }
        .navigationBarBackButtonHidden(true)
        
        if showDeleteConfirmation {
                        Color.black.opacity(0.3)
                            .edgesIgnoringSafeArea(.all)
                            .onTapGesture { showDeleteConfirmation = false } // Dismiss when tapping outside
                        
                        deleteConfirmationModal
                            .transition(.opacity)
                            .animation(.easeInOut)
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
    
    // MARK: - Update Profile Functions
        
        /// Changes the display image (this function should present an image picker)
        private func changeDisplayImage() {
            let newImageUrl = "https://example.com/new-profile-image.jpg" // Replace with real upload logic
            
            updateProfile(field: "display_image", value: newImageUrl)
        }
        
        /// Removes the display image (replaces it with a placeholder)
        private func removeDisplayImage() {
            updateProfile(field: "display_image", value: placeholderImage)
        }
        
        /// Deletes the user account
        private func deleteAccount() {
            guard let userID = supabase.auth.currentUser?.id else { return }
            
            Task {
                do {
                    
                    
                    // Delete from Supabase profiles table
                    try await supabase
                        .from("profiles")
                        .delete()
                        .eq("id", value: userID)
                        .execute()
                    
                    try await deleteUserFromBackend(userID: userID.uuidString)
                    
                    // Delete from Supabase Auth
                    try await supabase.auth.signOut()
                    
                    await MainActor.run {
                        nav.push(.login)
                            }
                    
                    DispatchQueue.main.async {
                        ContentView.globalProfiles = [] // Reset profile data
                        presentationMode.wrappedValue.dismiss()
                    }
                    
                } catch {
                    print("Error deleting account: \(error)")
                }
            }
        }
        
        // MARK: - Delete Confirmation Modal
        private var deleteConfirmationModal: some View {
            VStack {
                Text("Are you sure you want to delete this account?")
                    .font(.custom("BreeSerif-Regular", size: 15))
                    .foregroundColor(.white)
                    .padding()
                    .multilineTextAlignment(.leading)
                
                TextField("Type DELETE to Confirm", text: $deleteConfirmationText)
                    .disableAutocorrection(true)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 10)
                
                HStack(spacing: 15) {
                    Button("Cancel") { showDeleteConfirmation = false }
                        .foregroundStyle(Color.white)
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.gray))
                    
                    Button("Delete") {
                        if deleteConfirmationText == "DELETE" {
                            deleteAccount()
                        }
                    }
                    .foregroundStyle(Color.white)
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.red))
                }
                .padding(.bottom, 10)
            }
            .frame(width: 320, height: 220)
            .padding(.bottom, 20)
            .background(Color("primaryColor").opacity(0.95))
            .cornerRadius(20)
            .shadow(radius: 10)
        }
    
                 
        private func updateProfile(field: String, value: String) {
            guard let userID = supabase.auth.currentUser?.id else { return }
            isSaving = true
            
            Task {
                do {
                    
                    if field == "password" { updatePassword(newPassword: value) }
                    if field == "email" { updateEmail(newEmail: value) }
                    if field == "username" || field == "display_image" {
                        
                        var updates: [String: AnyEncodable] = [
                            field: AnyEncodable(value),
                            "updated_at": AnyEncodable(Date())
                        ]
                        
                        print(value)
                        print(field)
                        print(Date())
                        print(userID)
                        
                        
                        try await supabase
                            .from("profiles")
                            .update([field: value])
                            .eq("id", value: userID)
                            .single()
                            .execute()
                        
                        try await supabase
                            .from("profiles")
                            .update(["updated_at": Date()])
                            .eq("id", value: userID)
                            .single()
                            .execute()
                        
                    }
                    
                    DispatchQueue.main.async {
                        if field == "fullname" { profile?.fullName = value }
//                        if field == "email" { profile?.email = value }
                        if field == "display_image" { profile?.avatarUrl = value }
                        isSaving = false
                        showEditSheet = false
                    }
                } catch {
                    print("Update failed:", error)
                    isSaving = false
                }
            }
        }
    
    
    private func updatePassword(newPassword: String) {
        guard let userID = profile?.id else { return }
        isSaving = true
        
        Task {
            do {
                try await supabase.auth.update(user: UserAttributes(password: newPassword))
                
                // Update local profile data
                DispatchQueue.main.async {
                    isSaving = false
                    showEditSheet = false
                }
            } catch {
                print("Update failed:", error)
                isSaving = false
            }
        }
    }
    
    private func loadImage() {
            Task {
                if let data = try? await selectedItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    selectedImage = uiImage
                    uploadImageToSupabase(image: uiImage)
                }
            }
        }
    
    func deleteUserFromBackend(userID: String) async {
        // Your server deletes the user's rows and the auth user (it holds the service key, the app never does).
        guard let url = AppConfig.deleteAccountURL,
              let accessToken = try? await supabase.auth.session.accessToken else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")

        let requestBody: [String: Any] = ["userID": userID]
        request.httpBody = try? JSONSerialization.data(withJSONObject: requestBody)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                print("✅ User deleted successfully")
            } else {
                print("❌ Failed to delete user: \(String(data: data, encoding: .utf8) ?? "Unknown error")")
            }
        } catch {
            print("❌ Network error: \(error)")
        }
    }

    
    private func uploadImageToSupabase(image: UIImage) {
            guard let imageData = image.jpegData(compressionQuality: 0.8) else { return }
            
            let fileName = "profile_images/\(UUID().uuidString).jpg"
            isUploading = true
            
            Task {
                do {
                    let bucket = "profile-images" // Ensure you have this bucket in Supabase
                    let response = try await supabase.storage.from(bucket).upload(
                        path: fileName,
                        file: imageData,
                        options: FileOptions(contentType: "image/jpeg")
                    )
                    
                    let publicURL = try supabase.storage.from(bucket).getPublicURL(path: fileName)
                    
                    updateProfile(field: "display_image", value: publicURL.absoluteString)


                } catch {
                    print("Upload failed:", error)
                }
                
                isUploading = false
            }
        }
    
    private func updateEmail(newEmail: String) {
        guard let userID = supabase.auth.currentUser?.id else { return }
        isSaving = true
        
        print(newEmail)
        
        Task {
            do {
                try await supabase.auth.update(user: UserAttributes(email: newEmail))
                
                // Update local profile data
                DispatchQueue.main.async {
                    isSaving = false
                    showEditSheet = false
                }
            } catch {
                print("Update failed:", error)
                isSaving = false
            }
        }
    }
    
    private func deletePlan() {
        print(deleteConfirmationText)
        if deleteConfirmationText == "DELETE"{
            print("Matches!")
        }

    }
    


}



// MARK: - Edit Sheet for Inline Editing

struct SectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.custom("BreeSerif-Regular", size: 17))
            .foregroundStyle(Color.black.opacity(0.7))
            .padding(.top, 20)
    }
}

struct EditSheet: View {
    let field: String
    @Binding var value: String
    @Binding var isSaving: Bool
    var onSave: (String) -> Void
    
    var body: some View {
        NavigationView {
            VStack {
                
                TextField("Enter new \(field)", text: $value)
                    .disableAutocorrection(true)
                    .padding(20)
                    .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
                    .padding(.horizontal, 20)
                
                
                if isSaving {
                    ProgressView().progressViewStyle(CircularProgressViewStyle())
                } else {
                    
                    Button("Save Changes") {
                        print(print)
                        onSave(value)
                    }
                    .frame(maxWidth: .infinity, minHeight: 60)
                    .background(Color("primaryColor"))
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    .padding(20)
                }
            }
            .navigationTitle("Edit \(field.capitalized)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ProfileActionButton: View {
    let title: String
    let color: Color
    var textColor: Color = .black
    
    var body: some View {
        
            Text(title)
                .font(.custom("BreeSerif-Regular", size: 12))
                .foregroundStyle(textColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        
    }
}

// MARK: - Profile Detail Row (Updated for Editing)
struct ProfileDetailRow: View {
    let title: String
    let value: String
    var onEdit: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(title)
                    .foregroundStyle(Color.black)
                    .font(.custom("BreeSerif-Regular", size: 15))
                
                Text(value)
                    .foregroundStyle(Color.black.opacity(0.7))
                    .font(.custom("BreeSerif-Regular", size: 15))
                
                Divider().overlay(Color.lightPrimary)
            }
            
            Spacer()
            
            Button(action: onEdit) {
                Text("Edit").underline()
                    .font(.custom("BreeSerif-Regular", size: 15))
                    .foregroundStyle(Color.black)
            }
        }
        .padding(.vertical, 8)
    }
}

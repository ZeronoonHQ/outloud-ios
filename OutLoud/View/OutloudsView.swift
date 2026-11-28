//
//  OutloudsView.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//

import SwiftUI

struct OutloudsView: View {
    
    @EnvironmentObject var profileStore: ProfileStore
    @StateObject private var viewModel = OutloudsViewModel()
    
    @State private var showingNewOutloudSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                
                content
            }
            .sheet(isPresented: $showingNewOutloudSheet) {
                NewOutloudSheet(
                    isPresented: $showingNewOutloudSheet,
                    createOutloud: { title in
                        viewModel.createNewOutloud(title: title)
                    }
                )
                .preferredColorScheme(.dark)
            }
            .alert(item: $viewModel.alertItem) { alert in
                Alert(
                    title: Text("Error"),
                    message: Text(alert.message),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .preferredColorScheme(.dark)
        .onAppear {
            
            // On view appear, set the userId from the profile and load outlouds
            if let userId = profileStore.profile?.id {
                viewModel.setUserId(userId)
                viewModel.loadOutlouds()
            }
        }
    }
    
    // Break up the expression into separate views
    private var content: some View {
        VStack(spacing: 0) {
            header
            
            if viewModel.isLoading {
                loadingView
            } else if viewModel.outlouds.isEmpty {
                emptyStateView
            } else {
                outloudListView
            }
        }
        .padding(.bottom)
    }
    
    private var header: some View {
        HStack {
            Text("Outlouds")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Spacer()
            
            Button(action: {
                showingNewOutloudSheet = true
            }) {
                Image(systemName: "plus")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(10)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.purple, Color("primaryColor")]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }
    
    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
                .scaleEffect(1.5)
            Spacer()
        }
    }
    
    private var emptyStateView: some View {
        VStack {
            Spacer()
            VStack(spacing: 20) {
                Image(systemName: "square.and.pencil")
                    .font(.system(size: 60))
                    .foregroundColor(.gray)
                
                Text("No Outlouds yet")
                    .font(.title)
                    .foregroundColor(.gray)
                
                Button("Create Your First Outloud") {
                    showingNewOutloudSheet = true
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.purple, Color("primaryColor")]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(10)
            }
            Spacer()
        }
    }
    
    private var outloudListView: some View {
        VStack(spacing: 0) {
            // Selected Outloud Featured Card
            featuredOutloudSection
            
            // Divider
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal)
            
            // List of all Outlouds
            outloudsScrollView
        }
    }
    
    private var featuredOutloudSection: some View {
        Group {
            if let selected = viewModel.selectedOutloud {
                NavigationLink(destination: OutloudDetailView(outloud: selected, viewModel: viewModel)) {
                    FeaturedOutloudCard(outloud: selected)
                        .padding(.horizontal)
                        .padding(.vertical, 10)
                }
            } else {
                EmptyView()
            }
        }
    }
    
    private var outloudsScrollView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.outlouds) { outloud in
                    OutloudListItem(
                        outloud: outloud,
                        isSelected: viewModel.selectedOutloud?.id == outloud.id
                    )
                    .onTapGesture {
                        viewModel.selectOutloud(outloud)
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 10)
            }
        }
    }
}

// Featured card view for the selected Outloud
struct FeaturedOutloudCard: View {
    let outloud: Outloud
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(outloud.title ?? "")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text((outloud.content?.prefix(100) ?? "") + (outloud.content!.count > 100 ? "..." : ""))
                .font(.body)
                .foregroundColor(.gray)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            
            HStack {
                Text(formattedDate(outloud.updatedAt!))
                    .font(.footnote)
                    .foregroundColor(.gray)
                
                Spacer()
                
                Text("Tap to edit →")
                    .font(.caption)
                    .foregroundColor(Color("primaryColor"))
            }
        }
        .padding()
        .background(Color(UIColor.systemGray6))
        .cornerRadius(15)
        .shadow(color: Color.purple.opacity(0.2), radius: 5, x: 0, y: 2)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// List item for each Outloud in the list
struct OutloudListItem: View {
    let outloud: Outloud
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(outloud.title ?? "")
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(formattedDate(outloud.updatedAt!))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Color("primaryColor"))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemGray6).opacity(isSelected ? 0.8 : 0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Color("primaryColor") : Color.clear, lineWidth: 2)
                )
        )
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

//// List item for individual Outlouds
//struct OutloudListItem: View {
//    let outloud: Outloud
//    let isSelected: Bool
//    
//    var body: some View {
//        HStack(spacing: 15) {
//            VStack(alignment: .leading, spacing: 6) {
//                Text(outloud.title)
//                    .font(.headline)
//                    .fontWeight(isSelected ? .bold : .regular)
//                    .foregroundColor(.white)
//                
//                Text(outloud.content.prefix(50) + (outloud.content.count > 50 ? "..." : ""))
//                    .font(.subheadline)
//                    .foregroundColor(.gray)
//                    .lineLimit(1)
//                
//                Text(formattedDate(outloud.updatedAt))
//                    .font(.caption)
//                    .foregroundColor(.gray)
//            }
//            
//            Spacer()
//            
//            if isSelected {
//                Image(systemName: "checkmark.circle.fill")
//                    .foregroundColor(Color("primaryColor"))
//                    .font(.title3)
//            }
//        }
//        .padding()
//        .background(isSelected ? Color(UIColor.systemGray6) : Color(UIColor.systemGray5).opacity(0.3))
//        .cornerRadius(10)
//    }
//    
//    private func formattedDate(_ date: Date) -> String {
//        let formatter = DateFormatter()
//        formatter.dateStyle = .short
//        formatter.timeStyle = .short
//        return formatter.string(from: date)
//    }
//}

// Sheet to create a new Outloud
struct NewOutloudSheet: View {
    @Binding var isPresented: Bool
    let createOutloud: (String) -> Void
    
    @State private var title = ""
    @FocusState private var isTitleFocused: Bool
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 20) {
                    Text("Create New Outloud")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 20)
                    
                    TextField("Title", text: $title)
                        .font(.title3)
                        .padding()
                        .background(Color(UIColor.systemGray6))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                        .focused($isTitleFocused)
                    
                    Spacer()
                    
                    Button(action: {
                        if !title.isEmpty {
                            createOutloud(title)
                            isPresented = false
                        }
                    }) {
                        Text("Create")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.purple, Color("primaryColor")]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(10)
                    }
                    .disabled(title.isEmpty)
                    .opacity(title.isEmpty ? 0.6 : 1)
                }
                .padding()
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancel") {
                            isPresented = false
                        }
                        .foregroundColor(Color("primaryColor"))
                    }
                }
            }
            .onAppear {
                isTitleFocused = true
            }
        }
    }
}

// Alert model for error handling
struct OutloudAlert: Identifiable {
    let id = UUID()
    let message: String
}

struct OutloudsView_Previews: PreviewProvider {
    static var previews: some View {
        OutloudsView()
            .preferredColorScheme(.dark)
    }
}

#Preview {
    OutloudsView()
}

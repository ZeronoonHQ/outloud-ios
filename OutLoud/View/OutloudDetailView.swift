import SwiftUI

struct OutloudDetailView: View {
    @State var outloud: Outloud
    @ObservedObject var viewModel: OutloudsViewModel
    
    @State private var editedTitle: String
    @State private var editedContent: String
    @State private var editedSummary: String
    @State private var isEditingTitle: Bool = false
    @State private var showDeleteAlert: Bool = false
    @State private var showTranscript: Bool = false
    @FocusState private var isTitleFocused: Bool
    @FocusState private var isContentFocused: Bool
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var nav: AppNavigationManager
    
    init(outloud: Outloud, viewModel: OutloudsViewModel) {
        self.outloud = outloud
        self.viewModel = viewModel
        _editedTitle = State(initialValue: outloud.title ?? "")
        _editedContent = State(initialValue: outloud.content ?? "")
        _editedSummary = State(initialValue: outloud.summary ?? "")
    }
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // Header with title that can be edited
                HStack {
                    if isEditingTitle {
                        TextField("Title", text: $editedTitle)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .focused($isTitleFocused)
                            .onSubmit {
                                saveTitle()
                            }
                    } else {
                        Text(outloud.title ?? "")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        if isEditingTitle {
                            saveTitle()
                        } else {
                            isEditingTitle = true
                        }
                    }) {
                        Image(systemName: isEditingTitle ? "checkmark" : "pencil")
                            .foregroundColor(Color("primaryColor"))
                    }
                }
                .padding()
                .background(Color.black)
                
                // Metadata bar
                HStack {
                    Text("Last updated: \(formattedDate(outloud.updatedAt!))")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Toggle(isOn: $showTranscript) {
                        Text("Show Transcript")
                            .font(.caption)
                            .foregroundColor(Color("primaryColor"))
                    }
                    .toggleStyle(SwitchToggleStyle(tint: Color("primaryColor")))
                    .fixedSize()
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
                
                Divider()
                    .background(Color.gray.opacity(0.3))
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Summary Section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Summary")
                                .font(.headline)
                                .foregroundColor(Color("primaryColor"))
                                .padding(.horizontal)
                            
                            Text(outloud.summary ?? "No summary available")
                                .foregroundColor(.white)
                                .padding(.horizontal)
                        }
                        
                        Divider()
                            .background(Color.gray.opacity(0.3))
                            .padding(.vertical, 8)
                        
                        // Bullet Points Section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Key Points")
                                .font(.headline)
                                .foregroundColor(Color("primaryColor"))
                                .padding(.horizontal)
                            
                            if let bulletPoints = outloud.bulletPoints, !bulletPoints.isEmpty {
                                ForEach(bulletPoints.indices, id: \.self) { index in
                                    HStack(alignment: .top) {
                                        Text("•")
                                            .foregroundColor(Color("primaryColor"))
                                        Text(bulletPoints[index])
                                            .foregroundColor(.white)
                                    }
                                    .padding(.horizontal)
                                }
                            } else {
                                Text("No key points available")
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                            }
                        }
                        
                        Divider()
                            .background(Color.gray.opacity(0.3))
                            .padding(.vertical, 8)
                        
                        // Action Items Section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Action Items")
                                .font(.headline)
                                .foregroundColor(Color("primaryColor"))
                                .padding(.horizontal)
                            
                            if let actionItems = outloud.actionItems, !actionItems.isEmpty {
                                ForEach(actionItems.indices, id: \.self) { index in
                                    HStack(alignment: .top) {
                                        Image(systemName: "checkmark.circle")
                                            .foregroundColor(Color("primaryColor"))
                                        Text(actionItems[index])
                                            .foregroundColor(.white)
                                    }
                                    .padding(.horizontal)
                                }
                            } else {
                                Text("No action items available")
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                            }
                        }
                        
                        // Transcript Section (conditional)
                        if showTranscript {
                            Divider()
                                .background(Color.gray.opacity(0.3))
                                .padding(.vertical, 8)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Full Transcript")
                                        .font(.headline)
                                        .foregroundColor(Color("primaryColor"))
                                    
                                    Spacer()
                                    
                                    Button(action: {
                                        isContentFocused = true
                                    }) {
                                        Image(systemName: "square.and.pencil")
                                            .foregroundColor(Color("primaryColor"))
                                    }
                                }
                                .padding(.horizontal)
                                
                                TextEditor(text: $editedContent)
                                    .scrollContentBackground(.hidden)
                                    .background(Color.black)
                                    .foregroundColor(.white)
                                    .focused($isContentFocused)
                                    .font(.body)
                                    .frame(minHeight: 200)
                                    .padding(.horizontal, 8)
                                    .onChange(of: editedContent) { newValue in
                                        saveContentDelayed()
                                    }
                            }
                        }
                    }
                    .padding(.vertical)
                }
                
                // Footer with action buttons
                HStack {
                    // New Session Button (continues this Outloud)
                    Button(action: {
                        startNewSessionWithOutloud()
                    }) {
                        Label("Speak", systemImage: "mic")
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(Color("primaryColor").opacity(0.2))
                            .cornerRadius(8)
                            .foregroundColor(Color("primaryColor"))
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        showDeleteAlert = true
                    }) {
                        Label("Delete", systemImage: "trash")
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(Color.red.opacity(0.2))
                            .cornerRadius(8)
                            .foregroundColor(.red)
                    }
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Outloud")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
        }
        .onAppear {
            // Ensure we have the latest data
            if let updatedOutloud = viewModel.outlouds.first(where: { $0.id == outloud.id }) {
                outloud = updatedOutloud
                editedTitle = updatedOutloud.title ?? ""
                editedContent = updatedOutloud.content ?? ""
                editedSummary = updatedOutloud.summary ?? ""
            }
        }
        .alert(isPresented: $showDeleteAlert) {
            Alert(
                title: Text("Delete Outloud"),
                message: Text("Are you sure you want to delete this Outloud? This action cannot be undone."),
                primaryButton: .destructive(Text("Delete")) {
                    deleteOutloud()
                },
                secondaryButton: .cancel()
            )
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    // Save title and exit editing mode
    private func saveTitle() {
        if editedTitle.isEmpty {
            editedTitle = outloud.title ?? "" // Revert to original if empty
        } else if editedTitle != outloud.title {
            viewModel.updateOutloudTitle(id: outloud.id!, newTitle: editedTitle)
            outloud.title = editedTitle
        }
        
        isEditingTitle = false
    }
    
    // Debounce the content saving to avoid too many network requests
    private func saveContentDelayed() {
        viewModel.saveContentDelayed(id: outloud.id!,
                                      newContent: editedContent,
                                      originalContent: outloud.content ?? "")
    }
    
    private func deleteOutloud() {
        viewModel.deleteOutloud(id: outloud.id!)
        presentationMode.wrappedValue.dismiss()
    }
    
    private func startNewSessionWithOutloud() {
        nav.goToTab(index: 0)
        nav.push(.home)
    }
}

struct OutloudDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleOutloud = Outloud(
            id: UUID(),
            sessionId: UUID(),
            userId: UUID(),
            title: "Sample Outloud",
            content: "This is a sample Outloud content for preview purposes. It demonstrates how the detail view will look with some content.",
            createdAt: Date(),
            updatedAt: Date(),
            summary: "This is a summary of the Outloud session discussing key concepts and ideas.",
            bulletPoints: ["First important point to remember", "Second key insight from the discussion", "Third major takeaway from the conversation"],
            actionItems: ["Schedule follow-up meeting", "Research topic further", "Share findings with team"]
        )
        
        let viewModel = OutloudsViewModel(userId: UUID())
        
        OutloudDetailView(outloud: sampleOutloud, viewModel: viewModel)
            .preferredColorScheme(.dark)
    }
}

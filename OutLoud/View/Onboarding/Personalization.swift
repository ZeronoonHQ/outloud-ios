import SwiftUI

struct Personalization: View {
    
    @State private var firstPlanName = ""
    @State private var selectedFrequency: TrackingFrequency = .daily
    @State private var selectedDays: Set<Weekday> = []
    @State private var flexibleDates: [Date] = []
    @State private var firstTaskStartDate = Date()
    @State private var firstTaskEndDate = Date()
    @State private var firstTaskStartTime = Date()
    @State private var firstTaskEndTime = Date()
    @State private var selectedDaysArray: [String] = []
    @State private var selectedDatesArray: [String] = []
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var navigationManager: NavigationManager
    @State private var step = 1
    let goalSuggestions: [(icon: String, title: String)] = [
        ("face.dashed.fill", "Become More Disciplined"),
        ("book.fill", "Read 50 Books in a Year"),
        ("lightbulb.fill", "Start a Side Hustle"),
        ("banknote.fill", "Save $5,000 in a Year"),
        ("figure.walk", "Exercise Every Day for 30 Minutes"),
        ("flame.fill", "Burn 400 Calories Daily"),
        ("xmark.circle.fill", "Break Free from Bad Habits"),
        ("music.note", "Become a Better Singer"),
        ("heart.fill", "Daily Gratitude Practice")
    ]


    enum TrackingFrequency: String, CaseIterable, Identifiable {
        case daily = "Daily"
        case weekly = "Weekly"
        case flexible = "Flexible"
        var id: String { self.rawValue }
    }
    
    enum Weekday: String, CaseIterable, Identifiable {
        case sunday = "Su", monday = "Mo", tuesday = "Tu", wednesday = "We",
             thursday = "Th", friday = "Fr", saturday = "Sa"
        
        var id: String { self.rawValue }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("primaryColor").ignoresSafeArea()
                
                GeometryReader { geometry in
                    ScrollView {
                        VStack {
                            headerView()
                            stepIndicator()
                            
                            switch step {
                            case 1: firstGoalView()
                            case 2: trackingFrequencyView()
                            case 3: dailyTimingView()
                            default: EmptyView()
                            }
                            
                            Spacer()
                            
                            if step == 3 {
                                Button("Meh"){
                                    
                                }.background()
                                .padding(.bottom, 30)
                            } else {
                                nextButton().padding(.bottom, 30)
                            }
                        }
                        .frame(minHeight: geometry.size.height)
                        .padding(40)
                    }
                }
            }
            .navigationBarBackButtonHidden()
            .onChange(of: selectedFrequency, perform: handleFrequencyChange)
        }
        .navigationBarBackButtonHidden(true)
    }

}

// MARK: - Views

private extension Personalization {
    
    func headerView() -> some View {
        Text("Let’s create your first plan!")
            .font(.custom("BreeSerif-Regular", size: 29))
            .foregroundStyle(.white)
            .padding(.bottom, 30)
    }
    
    func stepIndicator() -> some View {
        HStack {
            ForEach(1...3, id: \.self) { index in
                Divider()
                    .frame(width: 100, height: 2)
                    .background(step == index ? .white : Color("LightPrimary"))
                    .cornerRadius(2)
            }
        }
    }
    
    func firstGoalView() -> some View {
        VStack(alignment: .leading) {
            Text("What will you accomplish?")
                .font(.custom("BreeSerif-Regular", size: 15))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.top, 50)
            
            TextField("Read 60 Books", text: $firstPlanName)
                .disableAutocorrection(true)
                .foregroundStyle(Color("primaryColor"))
                .padding(20)
                .frame(height: 55)
                .background(RoundedRectangle(cornerRadius: 8).foregroundStyle(Color(.systemGray6)))
                .padding(.horizontal, 20)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                        ForEach(goalSuggestions, id: \.title) { suggestion in
                            FirstPlanButton(
                                buttonIcon: suggestion.icon,
                                buttonTitle: suggestion.title,
                                firstPlanName: $firstPlanName
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 1.0), value: step)
    }

    
    func trackingFrequencyView() -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How often will you track it?")
                .font(.custom("BreeSerif-Regular", size: 15))
                .foregroundStyle(.white)
                .padding(.top, 30)
                .padding(.horizontal)
            
            Picker("Tracking Frequency", selection: $selectedFrequency) {
                ForEach(TrackingFrequency.allCases) { frequency in
                    Text(frequency.rawValue).tag(frequency)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding()
            
            if selectedFrequency == .weekly {
                WeekdaySelectionView(selectedDays: $selectedDays, selectedDaysArray: $selectedDaysArray)
                    .padding(.horizontal)
            }
            
            if selectedFrequency == .flexible {
                FlexibleDateSelectionView(selectedDates: $flexibleDates, newTaskStartDate: firstTaskStartDate, newTaskEndDate: firstTaskEndDate)
                    .padding()
            }
            
            VStack(alignment: .leading) {
                Text("Start & End Date")
                    .font(.custom("BreeSerif-Regular", size: 15))
                    .foregroundStyle(.white)
                    .padding(.vertical, 10)
                    
                
                FirstTimelinePicker()
                
                Text("⏭️ Skip If Not Applicable")
                    .font(.custom("BreeSerif-Regular", size: 15))
                    .foregroundStyle(.white)
                    .padding(.top, 30)
                    .padding(.horizontal)
            }
            .padding(.horizontal, 20)
            .transition(.opacity)
            .animation(.easeInOut(duration: 1.0), value: step)
            .padding(.top, 15)
            
            
            
        }
    }
    
    func dailyTimingView() -> some View {
        VStack {
            Text("Daily Timing")
                .font(.custom("BreeSerif-Regular", size: 15))
                .foregroundStyle(.white)
                .padding(.top, 30)
                .padding(.bottom, 5)
            
            FirstDailyTimingPicker()
            
            Text("⏭️ Skip If Not Applicable")
                .font(.custom("BreeSerif-Regular", size: 15))
                .foregroundStyle(.white)
                .padding(.top, 30)
                .padding(.horizontal)
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 1.0), value: step)
    }
    
    func nextButton() -> some View {
        
        VStack {
            
        Button(action: { step += 1 }) {
            Text("Continue")
                .frame(maxWidth: .infinity, minHeight: 55)
                .background(Color("LightPrimary"))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 15))
        }
        .padding(.bottom, 30)
        .transition(.opacity)
        
        
    }
    }
}

struct FirstPlanButton: View {
    var buttonIcon: String
    var buttonTitle: String
    @Binding var firstPlanName: String
    
    var body: some View {
        Button(action: {
            firstPlanName = buttonTitle
        }) {
            VStack {
                Image(systemName: buttonIcon)
                    .font(.system(size: 20))
                    .foregroundColor(Color("Second"))
                    .font(.caption2)
                Text(buttonTitle)
                    .font(.custom("BreeSerif-Regular", size: 8))
                    .foregroundColor(Color("Second"))
                    .multilineTextAlignment(.center).padding(.top, 2)
            }
            .padding()
            .frame(minWidth: 50, minHeight: 50)
            .background(RoundedRectangle(cornerRadius: 10)
                .stroke(Color("First").opacity(0.7), lineWidth: 1))
        }
    }
}


// MARK: - Functions

private extension Personalization {
    
    func handleFrequencyChange(_ newValue: TrackingFrequency) {
        switch newValue {
        case .daily:
            selectedDays.removeAll()
            flexibleDates.removeAll()
        case .weekly:
            flexibleDates.removeAll()
        case .flexible:
            selectedDays.removeAll()
        }
        selectedDaysArray = []
        selectedDatesArray = []
    }
}


struct WeekdaySelectionView: View {
    @Binding var selectedDays: Set<Personalization.Weekday>
    @Binding var selectedDaysArray: [String]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Select Days")
                .font(.headline)
                .foregroundStyle(.white)

            HStack {
                ForEach(Personalization.Weekday.allCases) { day in
                    Button(action: {
                        if selectedDays.contains(day) {
                            selectedDays.remove(day)
                        } else {
                            selectedDays.insert(day)
                        }
                        selectedDaysArray = selectedDays.map { $0.rawValue }
                    }) {
                        Text(day.rawValue)
                            .frame(width: 40, height: 40)
                            .background(selectedDays.contains(day) ? Color("Second") : Color.gray.opacity(0.3))
                            .foregroundStyle(selectedDays.contains(day) ? Color.black : Color.white)
                            .clipShape(Circle())
                    }
                }
            }
        }
    }
}

struct FlexibleDateSelectionView: View {
    @Binding var selectedDates: [Date]
    @State private var tempDate: Date = Date()
    @State var newTaskStartDate: Date
    @State var newTaskEndDate: Date

    var body: some View {
        VStack {
            Text("Select Dates")
                .font(.headline)
                .foregroundStyle(.white)

            DatePicker("Pick a date", selection: $tempDate, in: newTaskStartDate...newTaskEndDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.gray.opacity(0.3)))

            Button("Add Date") {
                selectedDates.append(tempDate)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 5)

            if !selectedDates.isEmpty {
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(selectedDates, id: \.self) { date in
                            Text("\(date.formatted(date: .abbreviated, time: .omitted))")
                                .padding(5)
                                .background(Color.blue.opacity(0.5))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                    }
                }
            }
        }
    }
}

// MARK: - Timeline Picker
private extension Personalization {
    @ViewBuilder
    func FirstTimelinePicker() -> some View {
        HStack {
            DatePicker("", selection: $firstTaskStartDate, displayedComponents: [.date])
                .labelsHidden()
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
            Image(systemName: "arrowtriangle.right.and.line.vertical.and.arrowtriangle.left").foregroundStyle(.white)
            DatePicker("", selection: $firstTaskEndDate, displayedComponents: [.date])
                .labelsHidden()
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
        }
    }

    @ViewBuilder
    func FirstDailyTimingPicker() -> some View {
        HStack {
            DatePicker("", selection: $firstTaskStartTime, displayedComponents: [.hourAndMinute])
                .labelsHidden()
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
            Image(systemName: "arrowtriangle.right.and.line.vertical.and.arrowtriangle.left").foregroundStyle(Color.white)
            DatePicker("", selection: $firstTaskEndTime, displayedComponents: [.hourAndMinute])
                .labelsHidden()
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.white))
        }
    }
}


